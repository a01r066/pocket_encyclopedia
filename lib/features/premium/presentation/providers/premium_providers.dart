import 'dart:async';
import 'dart:convert';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/clock/clock.dart';
import '../../../../core/storage/prefs_service.dart';
import '../../../../flavors.dart';
import '../../../../shared/providers/firebase_providers.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/fake_billing_service.dart';
import '../../data/functions_entitlement_remote.dart';
import '../../data/functions_paypal_verifier.dart';
import '../../data/no_store_billing_service.dart';
import '../../data/store_billing_service.dart';
import '../../domain/premium_models.dart';
import '../../domain/web_checkout.dart';

/// `--dart-define=BILLING=fake` swaps in a pretend store, in dev builds only.
const _billingMode = String.fromEnvironment('BILLING');
bool get useFakeBilling => _billingMode == 'fake' && F.isDev;

final billingServiceProvider = Provider<BillingService>((ref) {
  final BillingService service = useFakeBilling
      ? FakeBillingService()
      : kIsWeb
      ? NoStoreBillingService()
      : StoreBillingService();
  ref.onDispose(service.dispose);
  return service;
});

final entitlementRemoteProvider = Provider<EntitlementRemote>(
  (ref) => useFakeBilling
      ? FakeEntitlementRemote(ref.watch(clockProvider))
      : FunctionsEntitlementRemote(
          FirebaseFunctions.instance,
          ref.watch(firestoreProvider),
        ),
);

/// Plans with this reader's local prices.
final planOffersProvider = FutureProvider.autoDispose<List<PlanOffer>>(
  (ref) => ref.watch(billingServiceProvider).loadOffers(),
);

/// Premium linked to the signed-in account (bought on another device or
/// store). Guests have none.
final accountEntitlementProvider = StreamProvider<Entitlement>((ref) {
  final uid = ref.watch(currentUserProvider.select((u) => u?.uid));
  if (uid == null) return Stream.value(Entitlement.none);
  return ref.watch(entitlementRemoteProvider).watchAccount(uid);
});

enum PremiumActivity { idle, buying, restoring, verifying }

/// One-off messages for the paywall to show, then clear.
enum PremiumNotice { purchased, restored, nothingToRestore, pending, failed, checkFailed }

@immutable
class PremiumState {
  const PremiumState({
    this.device = Entitlement.none,
    this.receipt,
    this.activity = PremiumActivity.idle,
    this.notice,
  });

  /// Premium bought with this device's store account.
  final Entitlement device;
  final StoreReceipt? receipt;
  final PremiumActivity activity;
  final PremiumNotice? notice;

  bool get busy => activity != PremiumActivity.idle;

  PremiumState copyWith({
    Entitlement? device,
    StoreReceipt? receipt,
    PremiumActivity? activity,
    PremiumNotice? notice,
    bool clearNotice = false,
  }) =>
      PremiumState(
        device: device ?? this.device,
        receipt: receipt ?? this.receipt,
        activity: activity ?? this.activity,
        notice: clearNotice ? null : notice ?? this.notice,
      );

  @override
  bool operator ==(Object other) =>
      other is PremiumState &&
      other.device == device &&
      other.receipt == receipt &&
      other.activity == activity &&
      other.notice == notice;

  @override
  int get hashCode => Object.hash(device, receipt, activity, notice);
}

/// Buys, restores and re-checks Premium. Created at launch (bootstrap) so
/// purchases the store re-delivers are handled.
class PremiumNotifier extends Notifier<PremiumState> {
  /// How long to wait for restored purchases before saying there were none.
  @visibleForTesting
  static Duration restoreSettle = const Duration(seconds: 3);

  /// Re-check a still-valid entitlement this often (cancellations, refunds).
  static const recheckAfter = Duration(days: 3);

  PrefsService get _prefs => ref.read(prefsProvider);
  EntitlementRemote get _remote => ref.read(entitlementRemoteProvider);
  DateTime _now() => ref.read(clockProvider)();

  var _sawPurchase = false;

  @override
  PremiumState build() {
    final billing = ref.watch(billingServiceProvider);
    final sub = billing.updates.listen(_onUpdate);
    ref.onDispose(sub.cancel);

    final receipt = _decodeReceipt(_prefs.receiptJson);
    final device = _decodeEntitlement(_prefs.entitlementJson);

    // Signing in links this device's purchase to the account.
    ref.listen(currentUserProvider.select((u) => u?.uid), (prev, uid) {
      final r = state.receipt;
      if (uid != null && uid != prev && r != null) unawaited(_verify(r, quiet: true));
    });

    if (receipt != null && _needsCheck(device)) {
      Future.microtask(() => _verify(receipt, quiet: true));
    }
    return PremiumState(device: device, receipt: receipt);
  }

  bool _needsCheck(Entitlement e) {
    final now = _now();
    if (e.active && !e.isActiveAt(now)) return true; // period ended: renewed?
    final checked = e.checkedAt;
    return checked == null || now.difference(checked) > recheckAfter;
  }

  Future<void> buy(PlanOffer offer) async {
    if (state.busy) return;
    state = state.copyWith(activity: PremiumActivity.buying, clearNotice: true);
    try {
      await ref.read(billingServiceProvider).buy(offer);
    } catch (_) {
      if (ref.mounted) {
        state = state.copyWith(activity: PremiumActivity.idle, notice: PremiumNotice.failed);
      }
    }
  }

  Future<void> restore() async {
    if (state.busy) return;
    _sawPurchase = false;
    state = state.copyWith(activity: PremiumActivity.restoring, clearNotice: true);
    try {
      await ref.read(billingServiceProvider).restore();
      await Future<void>.delayed(restoreSettle);
    } catch (_) {
      if (ref.mounted) {
        state = state.copyWith(activity: PremiumActivity.idle, notice: PremiumNotice.failed);
      }
      return;
    }
    if (ref.mounted && state.activity == PremiumActivity.restoring && !_sawPurchase) {
      state = state.copyWith(
        activity: PremiumActivity.idle,
        notice: PremiumNotice.nothingToRestore,
      );
    }
  }

  void clearNotice() {
    if (state.notice != null) state = state.copyWith(clearNotice: true);
  }

  Future<void> _onUpdate(BillingUpdate update) async {
    switch (update) {
      case BillingPurchased(:final receipt, :final restored, :final complete):
        _sawPurchase = true;
        final interactive = state.activity != PremiumActivity.idle;
        await _prefs.setReceiptJson(jsonEncode(receipt.toJson()));
        if (!ref.mounted) return;
        state = state.copyWith(receipt: receipt);
        final ok = await _verify(receipt, quiet: !interactive);
        await complete();
        if (!ref.mounted || !interactive || ok == null) return;
        state = state.copyWith(
          notice: !ok
              ? PremiumNotice.nothingToRestore
              : restored
                  ? PremiumNotice.restored
                  : PremiumNotice.purchased,
        );
      case BillingPending():
        state = state.copyWith(activity: PremiumActivity.idle, notice: PremiumNotice.pending);
      case BillingCanceled():
        state = state.copyWith(activity: PremiumActivity.idle);
      case BillingFailed():
        state = state.copyWith(activity: PremiumActivity.idle, notice: PremiumNotice.failed);
    }
  }

  /// Asks the server about [receipt]. Returns whether Premium is on, or null
  /// when the check itself failed (offline, server error).
  Future<bool?> _verify(StoreReceipt receipt, {required bool quiet}) async {
    state = state.copyWith(activity: PremiumActivity.verifying);
    try {
      final result = (await _remote.verify(receipt)).copyWith(checkedAt: _now());
      await _prefs.setEntitlementJson(jsonEncode(result.toJson()));
      if (!ref.mounted) return null;
      state = state.copyWith(device: result, activity: PremiumActivity.idle);
      return result.isActiveAt(_now());
    } catch (_) {
      if (!ref.mounted) return null;
      state = state.copyWith(
        activity: PremiumActivity.idle,
        notice: quiet ? null : PremiumNotice.checkFailed,
      );
      return null;
    }
  }

  static StoreReceipt? _decodeReceipt(String? raw) {
    if (raw == null) return null;
    try {
      return StoreReceipt.fromJson(jsonDecode(raw));
    } on FormatException {
      return null;
    }
  }

  static Entitlement _decodeEntitlement(String? raw) {
    if (raw == null) return Entitlement.none;
    try {
      return Entitlement.fromJson(jsonDecode(raw));
    } on FormatException {
      return Entitlement.none;
    }
  }
}

final premiumProvider =
    NotifierProvider<PremiumNotifier, PremiumState>(PremiumNotifier.new);

/// The entitlement to describe on screen: this device's if it's on, else
/// the account's.
final currentEntitlementProvider = Provider<Entitlement>((ref) {
  final now = ref.watch(clockProvider)();
  final device = ref.watch(premiumProvider.select((s) => s.device));
  if (device.isActiveAt(now)) return device;
  final account = ref.watch(accountEntitlementProvider).value ?? Entitlement.none;
  return account.isActiveAt(now) ? account : Entitlement.none;
});

/// Whether Premium features are unlocked.
final isPremiumProvider = Provider<bool>(
  (ref) => ref.watch(currentEntitlementProvider).active,
);

/// Checks PayPal subscriptions started on the web reader (web only).
final paypalVerifierProvider = Provider<PaypalVerifier>(
  (ref) => FunctionsPaypalVerifier(FirebaseFunctions.instance),
);

/// The PayPal settings for this build's project.
final paypalWebConfigProvider = Provider<PaypalWebConfig>((ref) => paypalWebConfig);

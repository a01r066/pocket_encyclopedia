import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_encyclopedia/core/storage/prefs_service.dart';
import 'package:pocket_encyclopedia/features/auth/domain/entities/app_user.dart';
import 'package:pocket_encyclopedia/features/premium/data/store_billing_service.dart';
import 'package:pocket_encyclopedia/features/premium/domain/premium_models.dart';
import 'package:pocket_encyclopedia/features/premium/presentation/providers/premium_providers.dart';
import 'package:pocket_encyclopedia/shared/providers/firebase_providers.dart';

import '../../helpers/fixtures.dart';
import '../../helpers/premium_fakes.dart';

void main() {
  late PrefsService prefs;
  late ScriptedBilling billing;
  late ScriptedRemote remote;

  setUp(() async {
    prefs = await testPrefs();
    billing = ScriptedBilling();
    remote = ScriptedRemote();
    PremiumNotifier.restoreSettle = Duration.zero;
  });

  ProviderContainer make({AppUser? user}) {
    final c = ProviderContainer.test(overrides: [
      prefsProvider.overrideWithValue(prefs),
      ...premiumOverrides(billing: billing, remote: remote, user: user),
    ]);
    c.listen(premiumProvider, (_, _) {});
    c.listen(isPremiumProvider, (_, _) {});
    return c;
  }

  test('free until a purchase is checked by the server, then Premium', () async {
    final c = make();
    expect(c.read(isPremiumProvider), isFalse);

    await c.read(premiumProvider.notifier).buy(annualOffer);
    expect(billing.bought, [PremiumProducts.annual]);
    expect(c.read(premiumProvider).activity, PremiumActivity.buying);

    billing.controller.add(billing.purchase(PremiumProducts.annual));
    await c.settleAll();

    expect(remote.verified.single.productId, PremiumProducts.annual);
    expect(billing.completed, 1, reason: 'transaction finished after the check');
    expect(c.read(isPremiumProvider), isTrue);
    expect(c.read(premiumProvider).notice, PremiumNotice.purchased);
    expect(c.read(premiumProvider).busy, isFalse);
    // Survives a restart without asking the server again.
    expect(jsonDecode(prefs.receiptJson!)['productId'], PremiumProducts.annual);
    expect(jsonDecode(prefs.entitlementJson!)['active'], isTrue);
  });

  test('a saved, recently checked entitlement is used at launch without a call', () async {
    await prefs.setReceiptJson(jsonEncode(billing.purchase(PremiumProducts.monthly).receipt.toJson()));
    await prefs.setEntitlementJson(jsonEncode(Entitlement(
      active: true,
      productId: PremiumProducts.monthly,
      expiresAt: testNow.add(const Duration(days: 20)),
      checkedAt: testNow.subtract(const Duration(hours: 1)),
    ).toJson()));
    final c = make();
    await c.settleAll();
    expect(c.read(isPremiumProvider), isTrue);
    expect(remote.verified, isEmpty);
  });

  test('an ended period is re-checked at launch (renewed or not)', () async {
    await prefs.setReceiptJson(jsonEncode(billing.purchase(PremiumProducts.monthly).receipt.toJson()));
    await prefs.setEntitlementJson(jsonEncode(Entitlement(
      active: true,
      productId: PremiumProducts.monthly,
      expiresAt: testNow.subtract(const Duration(days: 1)),
      checkedAt: testNow.subtract(const Duration(days: 31)),
    ).toJson()));
    remote.answer = (_) => const Entitlement();
    final c = make();
    expect(c.read(isPremiumProvider), isFalse, reason: 'expired already');
    await c.settleAll();
    expect(remote.verified, hasLength(1));
    expect(c.read(isPremiumProvider), isFalse);
    expect(c.read(premiumProvider).notice, isNull, reason: 'background checks stay quiet');
  });

  test('restore with nothing to restore says so', () async {
    final c = make();
    await c.read(premiumProvider.notifier).restore();
    expect(billing.restores, 1);
    expect(c.read(premiumProvider).notice, PremiumNotice.nothingToRestore);
    expect(c.read(isPremiumProvider), isFalse);
  });

  test('restore that finds a subscription turns Premium on', () async {
    billing.onRestore = [billing.purchase(PremiumProducts.annual, restored: true)];
    final c = make();
    await c.read(premiumProvider.notifier).restore();
    await c.settleAll();
    expect(c.read(isPremiumProvider), isTrue);
    expect(c.read(premiumProvider).notice, PremiumNotice.restored);
  });

  test('Ask to Buy waits; a failed check keeps the receipt for later', () async {
    final c = make();
    await c.read(premiumProvider.notifier).buy(annualOffer);
    billing.controller.add(const BillingPending());
    await c.settleAll();
    expect(c.read(premiumProvider).notice, PremiumNotice.pending);
    expect(c.read(premiumProvider).busy, isFalse);

    remote.error = Exception('offline');
    await c.read(premiumProvider.notifier).buy(annualOffer);
    billing.controller.add(billing.purchase(PremiumProducts.annual));
    await c.settleAll();
    expect(c.read(premiumProvider).notice, PremiumNotice.checkFailed);
    expect(c.read(isPremiumProvider), isFalse);
    expect(prefs.receiptJson, isNotNull);
    expect(billing.completed, 1);
  });

  test('a cancelled purchase sheet just goes back to idle', () async {
    final c = make();
    await c.read(premiumProvider.notifier).buy(monthlyOffer);
    billing.controller.add(const BillingCanceled());
    await c.settleAll();
    expect(c.read(premiumProvider).busy, isFalse);
    expect(c.read(premiumProvider).notice, isNull);
  });

  test('Premium on the signed-in account counts on this device too', () async {
    final c = make(user: const AppUser(uid: 'u1'));
    await c.settleAll();
    remote.account.add(Entitlement(
      active: true,
      productId: PremiumProducts.annual,
      expiresAt: testNow.add(const Duration(days: 100)),
    ));
    await c.settleAll();
    expect(c.read(isPremiumProvider), isTrue);
  });

  test('ISO periods from Google Play convert to days', () {
    expect(isoPeriodDays('P7D'), 7);
    expect(isoPeriodDays('P1W'), 7);
    expect(isoPeriodDays('P1M'), 30);
    expect(isoPeriodDays('P1Y'), 365);
    expect(isoPeriodDays('P0D'), isNull);
    expect(isoPeriodDays('7 days'), isNull);
  });

  test('entitlement JSON round-trips and ignores junk', () {
    final e = Entitlement(
      active: true,
      productId: 'premium_annual',
      expiresAt: DateTime.fromMillisecondsSinceEpoch(1800000000000),
      trial: true,
      familyShared: true,
    );
    expect(Entitlement.fromJson(jsonDecode(jsonEncode(e.toJson()))), e);
    expect(Entitlement.fromJson('nope'), Entitlement.none);
    expect(StoreReceipt.fromJson({'platform': 'x', 'productId': 'y', 'token': ''}), isNull);
  });
}

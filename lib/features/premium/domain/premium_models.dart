import 'package:flutter/foundation.dart';

/// Store product ids. Create these in App Store Connect (one subscription
/// group, Family Sharing on, a 7-day free trial on the annual plan) and in
/// Google Play Console (one base plan each, a 7-day free-trial offer on the
/// annual one). See docs/premium-setup.md.
abstract final class PremiumProducts {
  static const annual = 'premium_annual';
  static const monthly = 'premium_monthly';
  static const all = {annual, monthly};

  /// Matches the introductory offer configured in App Store Connect. iOS
  /// says only whether the reader is eligible, not its length.
  static const appStoreTrialDays = 7;
}

enum PlanPeriod { monthly, annual }

/// A plan as the store sells it to this reader, with localized prices.
@immutable
class PlanOffer {
  const PlanOffer({
    required this.productId,
    required this.period,
    required this.price,
    required this.rawPrice,
    required this.currencyCode,
    this.trialDays,
    this.platformProduct,
  });

  final String productId;
  final PlanPeriod period;

  /// Formatted recurring price, e.g. "$29.99".
  final String price;
  final double rawPrice;
  final String currencyCode;

  /// Free days before the first charge, when this reader can still get them.
  final int? trialDays;

  /// The store's own product object, passed back to [BillingService.buy].
  final Object? platformProduct;
}

/// What the store hands over after a purchase, for server-side checking.
@immutable
class StoreReceipt {
  const StoreReceipt({
    required this.platform,
    required this.productId,
    required this.token,
  });

  /// `app_store` (a StoreKit 2 signed transaction), `google_play` (a purchase
  /// token) or `fake` (dev builds only).
  final String platform;
  final String productId;
  final String token;

  Map<String, String> toJson() =>
      {'platform': platform, 'productId': productId, 'token': token};

  static StoreReceipt? fromJson(Object? json) {
    if (json is! Map) return null;
    final platform = json['platform'], productId = json['productId'], token = json['token'];
    if (platform is! String || productId is! String || token is! String) return null;
    if (token.isEmpty) return null;
    return StoreReceipt(platform: platform, productId: productId, token: token);
  }

  @override
  bool operator ==(Object other) =>
      other is StoreReceipt &&
      other.platform == platform &&
      other.productId == productId &&
      other.token == token;

  @override
  int get hashCode => Object.hash(platform, productId, token);
}

/// Whether Premium is on, as checked by the server.
@immutable
class Entitlement {
  const Entitlement({
    this.active = false,
    this.productId,
    this.expiresAt,
    this.trial = false,
    this.familyShared = false,
    this.willRenew = false,
    this.checkedAt,
    this.platform,
  });

  static const none = Entitlement();

  /// Where it was bought when that wasn't this device's store, e.g.
  /// `paypal` for the family web sign-up. Null for store purchases.
  final String? platform;

  /// Bought outside the app stores (the web sign-up), so it is changed or
  /// cancelled there, not in the store's subscription settings.
  bool get boughtOnWeb => platform == 'paypal';

  final bool active;
  final String? productId;

  /// End of the paid (or trial) period; null for "doesn't expire".
  final DateTime? expiresAt;
  final bool trial;

  /// Shared by a family organiser through Apple Family Sharing.
  final bool familyShared;
  final bool willRenew;

  /// When the server last confirmed this.
  final DateTime? checkedAt;

  bool isActiveAt(DateTime now) =>
      active && (expiresAt == null || expiresAt!.isAfter(now));

  Entitlement copyWith({DateTime? checkedAt}) => Entitlement(
        active: active,
        productId: productId,
        expiresAt: expiresAt,
        trial: trial,
        familyShared: familyShared,
        willRenew: willRenew,
        checkedAt: checkedAt ?? this.checkedAt,
        platform: platform,
      );

  Map<String, Object?> toJson() => {
        'active': active,
        'productId': productId,
        'expiresAt': expiresAt?.millisecondsSinceEpoch,
        'trial': trial,
        'familyShared': familyShared,
        'willRenew': willRenew,
        'checkedAt': checkedAt?.millisecondsSinceEpoch,
        if (platform != null) 'platform': platform,
      };

  /// Reads the callable's result, the Firestore document (timestamps arrive
  /// as `DateTime` via [toDate]) or the JSON cached on the device.
  static Entitlement fromJson(Object? json, {DateTime? Function(Object?)? toDate}) {
    if (json is! Map) return none;
    DateTime? date(Object? v) => switch (v) {
          int ms => DateTime.fromMillisecondsSinceEpoch(ms),
          String s => DateTime.tryParse(s),
          _ => toDate?.call(v),
        };
    final productId = json['productId'];
    final platform = json['platform'];
    return Entitlement(
      active: json['active'] == true,
      productId: productId is String ? productId : null,
      expiresAt: date(json['expiresAt']),
      trial: json['trial'] == true,
      familyShared: json['familyShared'] == true,
      willRenew: json['willRenew'] == true,
      checkedAt: date(json['checkedAt']),
      platform: platform == 'paypal' ? platform as String : null,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Entitlement &&
      other.active == active &&
      other.productId == productId &&
      other.expiresAt == expiresAt &&
      other.trial == trial &&
      other.familyShared == familyShared &&
      other.willRenew == willRenew &&
      other.checkedAt == checkedAt &&
      other.platform == platform;

  @override
  int get hashCode => Object.hash(
      active, productId, expiresAt, trial, familyShared, willRenew, checkedAt, platform);
}

/// Events from the store's purchase queue.
sealed class BillingUpdate {
  const BillingUpdate();
}

/// A purchase (or restored purchase) to check and then [complete].
final class BillingPurchased extends BillingUpdate {
  const BillingPurchased(this.receipt, {required this.complete, this.restored = false});

  final StoreReceipt receipt;
  final bool restored;

  /// Finishes the transaction (acknowledges it on Google Play). Call after
  /// the receipt is saved, whatever the check said.
  final Future<void> Function() complete;
}

/// Waiting on something outside the app (Ask to Buy, a pending payment).
final class BillingPending extends BillingUpdate {
  const BillingPending();
}

final class BillingCanceled extends BillingUpdate {
  const BillingCanceled();
}

final class BillingFailed extends BillingUpdate {
  const BillingFailed([this.message]);
  final String? message;
}

/// The device's app store.
abstract interface class BillingService {
  /// Plans this reader can buy; empty when the store isn't reachable.
  Future<List<PlanOffer>> loadOffers();

  Stream<BillingUpdate> get updates;

  /// Starts the store's purchase sheet; the result arrives on [updates].
  Future<void> buy(PlanOffer offer);

  /// Asks the store to send past purchases again (on [updates]).
  Future<void> restore();

  void dispose();
}

/// Checks a receipt with the server.
abstract interface class EntitlementRemote {
  Future<Entitlement> verify(StoreReceipt receipt);

  /// Premium linked to the signed-in account (any device, any store).
  Stream<Entitlement> watchAccount(String uid);
}

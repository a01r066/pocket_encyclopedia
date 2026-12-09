import 'dart:async';

import '../domain/premium_models.dart';

/// Dev-only store for simulators and emulators without store products.
/// Turned on with `--dart-define=BILLING=fake` in the dev flavor; never in
/// prod (see premium_providers.dart).
class FakeBillingService implements BillingService {
  final _updates = StreamController<BillingUpdate>.broadcast();
  final _bought = <String>{};

  @override
  Stream<BillingUpdate> get updates => _updates.stream;

  @override
  Future<List<PlanOffer>> loadOffers() async => const [
        PlanOffer(
          productId: PremiumProducts.annual,
          period: PlanPeriod.annual,
          price: r'$29.99',
          rawPrice: 29.99,
          currencyCode: 'USD',
          trialDays: 7,
        ),
        PlanOffer(
          productId: PremiumProducts.monthly,
          period: PlanPeriod.monthly,
          price: r'$3.99',
          rawPrice: 3.99,
          currencyCode: 'USD',
        ),
      ];

  @override
  Future<void> buy(PlanOffer offer) async {
    _bought.add(offer.productId);
    _updates.add(BillingPurchased(_receipt(offer.productId), complete: () async {}));
  }

  @override
  Future<void> restore() async {
    for (final id in _bought) {
      _updates.add(BillingPurchased(_receipt(id), restored: true, complete: () async {}));
    }
  }

  static StoreReceipt _receipt(String productId) =>
      StoreReceipt(platform: 'fake', productId: productId, token: 'fake-$productId');

  @override
  void dispose() => _updates.close();
}

/// Dev-only checker for [FakeBillingService] receipts: Premium for the
/// plan's length from now, a 7-day trial on the annual plan.
class FakeEntitlementRemote implements EntitlementRemote {
  FakeEntitlementRemote(this._now);

  final DateTime Function() _now;

  @override
  Future<Entitlement> verify(StoreReceipt receipt) async {
    if (receipt.platform != 'fake') return Entitlement.none;
    final annual = receipt.productId == PremiumProducts.annual;
    final now = _now();
    return Entitlement(
      active: true,
      productId: receipt.productId,
      expiresAt: now.add(Duration(days: annual ? 7 : 30)),
      trial: annual,
      willRenew: true,
      checkedAt: now,
    );
  }

  @override
  Stream<Entitlement> watchAccount(String uid) => Stream.value(Entitlement.none);
}

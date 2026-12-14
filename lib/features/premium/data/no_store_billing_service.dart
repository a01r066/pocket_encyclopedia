import 'dart:async';

import '../domain/premium_models.dart';

/// The web has no app store. Premium there comes from the signed-in account
/// (`entitlements/{uid}`), so this store offers nothing and buys nothing.
class NoStoreBillingService implements BillingService {
  final _updates = StreamController<BillingUpdate>.broadcast();

  @override
  Future<List<PlanOffer>> loadOffers() async => const [];

  @override
  Stream<BillingUpdate> get updates => _updates.stream;

  @override
  Future<void> buy(PlanOffer offer) async {}

  @override
  Future<void> restore() async {}

  @override
  void dispose() => _updates.close();
}

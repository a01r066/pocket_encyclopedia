import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:in_app_purchase_platform_interface/in_app_purchase_platform_interface.dart';
import 'package:in_app_purchase_storekit/in_app_purchase_storekit.dart';

import '../domain/premium_models.dart';

/// App Store (StoreKit 2) and Google Play Billing through `in_app_purchase`.
///
/// Subscribe to [updates] early: the store re-delivers unfinished purchases
/// at launch.
class StoreBillingService implements BillingService {
  StoreBillingService({InAppPurchase? iap}) : _iap = iap ?? InAppPurchase.instance {
    _sub = _iap.purchaseStream.listen(
      _onPurchases,
      onError: (Object e) => _updates.add(BillingFailed('$e')),
    );
  }

  final InAppPurchase _iap;
  final _updates = StreamController<BillingUpdate>.broadcast();
  late final StreamSubscription<List<PurchaseDetails>> _sub;

  bool get _isIos => defaultTargetPlatform == TargetPlatform.iOS;

  @override
  Stream<BillingUpdate> get updates => _updates.stream;

  @override
  Future<List<PlanOffer>> loadOffers() async {
    if (!await _iap.isAvailable()) return const [];
    final response = await _iap.queryProductDetails(PremiumProducts.all);
    final offers = <PlanOffer>[];
    for (final id in [PremiumProducts.annual, PremiumProducts.monthly]) {
      final matches = [for (final d in response.productDetails) if (d.id == id) d];
      if (matches.isEmpty) continue;
      final offer = _isIos ? await _appStoreOffer(matches.first) : _playOffer(matches);
      if (offer != null) offers.add(offer);
    }
    return offers;
  }

  Future<PlanOffer?> _appStoreOffer(ProductDetails d) async {
    int? trialDays;
    if (d.id == PremiumProducts.annual) {
      try {
        final platform = InAppPurchasePlatform.instance;
        if (platform is InAppPurchaseStoreKitPlatform &&
            await platform.isIntroductoryOfferEligible(d.id)) {
          trialDays = PremiumProducts.appStoreTrialDays;
        }
      } catch (_) {
        // Unknown eligibility: don't promise a trial.
      }
    }
    return _offer(d, price: d.price, rawPrice: d.rawPrice, trialDays: trialDays);
  }

  /// Google Play lists one entry per base plan and offer; pick the free-trial
  /// offer when Play says this reader can have it, else the base plan.
  PlanOffer? _playOffer(List<ProductDetails> details) {
    PlanOffer? base;
    for (final d in details) {
      if (d is! GooglePlayProductDetails) continue;
      final index = d.subscriptionIndex;
      final offers = d.productDetails.subscriptionOfferDetails;
      if (index == null || offers == null) continue;
      final phases = offers[index].pricingPhases;
      if (phases.isEmpty) continue;
      final recurring = phases.last;
      final free = phases.where((p) => p.priceAmountMicros == 0).firstOrNull;
      final offer = _offer(
        d,
        price: recurring.formattedPrice,
        rawPrice: recurring.priceAmountMicros / 1e6,
        currencyCode: recurring.priceCurrencyCode,
        trialDays: free == null ? null : isoPeriodDays(free.billingPeriod),
      );
      if (offer?.trialDays != null) return offer;
      base ??= offer;
    }
    return base;
  }

  PlanOffer? _offer(
    ProductDetails d, {
    required String price,
    required double rawPrice,
    String? currencyCode,
    int? trialDays,
  }) {
    final period = switch (d.id) {
      PremiumProducts.annual => PlanPeriod.annual,
      PremiumProducts.monthly => PlanPeriod.monthly,
      _ => null,
    };
    if (period == null) return null;
    return PlanOffer(
      productId: d.id,
      period: period,
      price: price,
      rawPrice: rawPrice,
      currencyCode: currencyCode ?? d.currencyCode,
      trialDays: trialDays,
      platformProduct: d,
    );
  }

  @override
  Future<void> buy(PlanOffer offer) async {
    final details = offer.platformProduct;
    if (details is! ProductDetails) throw StateError('Offer has no store product');
    final param = details is GooglePlayProductDetails
        ? GooglePlayPurchaseParam(productDetails: details, offerToken: details.offerToken)
        : PurchaseParam(productDetails: details);
    await _iap.buyNonConsumable(purchaseParam: param);
  }

  @override
  Future<void> restore() => _iap.restorePurchases();

  void _onPurchases(List<PurchaseDetails> purchases) {
    for (final p in purchases) {
      Future<void> complete() async {
        if (p.pendingCompletePurchase) await _iap.completePurchase(p);
      }

      switch (p.status) {
        case PurchaseStatus.pending:
          _updates.add(const BillingPending());
        case PurchaseStatus.canceled:
          unawaited(complete());
          _updates.add(const BillingCanceled());
        case PurchaseStatus.error:
          unawaited(complete());
          _updates.add(BillingFailed(p.error?.message));
        case PurchaseStatus.purchased || PurchaseStatus.restored:
          final token = p.verificationData.serverVerificationData;
          if (token.isEmpty || !PremiumProducts.all.contains(p.productID)) {
            unawaited(complete());
            continue;
          }
          _updates.add(BillingPurchased(
            StoreReceipt(
              platform: _isIos ? 'app_store' : 'google_play',
              productId: p.productID,
              token: token,
            ),
            restored: p.status == PurchaseStatus.restored,
            complete: complete,
          ));
      }
    }
  }

  @override
  void dispose() {
    _sub.cancel();
    _updates.close();
  }
}

/// Days in an ISO 8601 period such as `P7D`, `P1W` or `P1M` (30 days).
@visibleForTesting
int? isoPeriodDays(String period) {
  final m = RegExp(r'^P(?:(\d+)Y)?(?:(\d+)M)?(?:(\d+)W)?(?:(\d+)D)?$').firstMatch(period);
  if (m == null) return null;
  int part(int i) => int.tryParse(m.group(i) ?? '') ?? 0;
  final days = part(1) * 365 + part(2) * 30 + part(3) * 7 + part(4);
  return days > 0 ? days : null;
}

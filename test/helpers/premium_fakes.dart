import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_encyclopedia/core/clock/clock.dart';
import 'package:pocket_encyclopedia/features/auth/domain/entities/app_user.dart';
import 'package:pocket_encyclopedia/features/auth/presentation/providers/auth_providers.dart';
import 'package:pocket_encyclopedia/features/field_guides/data/guide_images.dart';
import 'package:pocket_encyclopedia/features/field_guides/data/guide_store.dart';
import 'package:pocket_encyclopedia/features/field_guides/domain/field_guide.dart';
import 'package:pocket_encyclopedia/features/field_guides/presentation/providers/field_guides_providers.dart';
import 'package:pocket_encyclopedia/features/premium/domain/premium_models.dart';
import 'package:pocket_encyclopedia/features/premium/presentation/providers/premium_providers.dart';

final testNow = DateTime(2026, 12, 9, 10);

const annualOffer = PlanOffer(
  productId: PremiumProducts.annual,
  period: PlanPeriod.annual,
  price: r'$29.99',
  rawPrice: 29.99,
  currencyCode: 'USD',
  trialDays: 7,
);

const monthlyOffer = PlanOffer(
  productId: PremiumProducts.monthly,
  period: PlanPeriod.monthly,
  price: r'$3.99',
  rawPrice: 3.99,
  currencyCode: 'USD',
);

/// A store whose events tests push by hand.
class ScriptedBilling implements BillingService {
  final controller = StreamController<BillingUpdate>.broadcast();
  final bought = <String>[];
  var restores = 0;
  var completed = 0;
  List<PlanOffer> offers = const [annualOffer, monthlyOffer];

  /// What [restore] emits.
  List<BillingUpdate> onRestore = const [];

  @override
  Stream<BillingUpdate> get updates => controller.stream;

  @override
  Future<List<PlanOffer>> loadOffers() async => offers;

  @override
  Future<void> buy(PlanOffer offer) async => bought.add(offer.productId);

  @override
  Future<void> restore() async {
    restores++;
    for (final u in onRestore) {
      controller.add(u);
    }
  }

  BillingPurchased purchase(String productId, {bool restored = false}) => BillingPurchased(
        StoreReceipt(platform: 'app_store', productId: productId, token: 'jws-$productId'),
        restored: restored,
        complete: () async => completed++,
      );

  @override
  void dispose() => controller.close();
}

/// A server whose answer tests choose.
class ScriptedRemote implements EntitlementRemote {
  Entitlement Function(StoreReceipt) answer = (r) => Entitlement(
        active: true,
        productId: r.productId,
        expiresAt: testNow.add(const Duration(days: 7)),
        trial: true,
        willRenew: true,
      );
  Object? error;
  final verified = <StoreReceipt>[];
  final account = StreamController<Entitlement>.broadcast();

  @override
  Future<Entitlement> verify(StoreReceipt receipt) async {
    verified.add(receipt);
    if (error case final e?) throw e;
    return answer(receipt);
  }

  @override
  Stream<Entitlement> watchAccount(String uid) => account.stream;
}

class MemoryGuideStore implements GuideStore {
  final guides = <String, SavedGuide>{};
  final articles = <String, Map<String, Map<String, dynamic>>>{};

  @override
  Future<Map<String, SavedGuide>> index() async => {...guides};

  @override
  Future<void> put(SavedGuide guide, List<Map<String, dynamic>> raw) async {
    guides[guide.id] = guide;
    articles[guide.id] = {for (final a in raw) a['id'] as String: a};
  }

  @override
  Future<void> delete(String guideId) async {
    guides.remove(guideId);
    articles.remove(guideId);
  }

  @override
  Future<Map<String, dynamic>?> article(String guideId, String articleId) async =>
      articles[guideId]?[articleId];
}

class RecordingImages implements GuideImages {
  final fetched = <String>[];
  final evicted = <String>[];

  @override
  Future<void> fetch(String url) async => fetched.add(url);

  @override
  Future<void> evict(String url) async => evicted.add(url);
}

/// Overrides for premium, auth and offline storage in widget/unit tests.
List premiumOverrides({
  required ScriptedBilling billing,
  required ScriptedRemote remote,
  MemoryGuideStore? store,
  RecordingImages? images,
  AppUser? user,
}) =>
    [
      clockProvider.overrideWithValue(() => testNow),
      billingServiceProvider.overrideWithValue(billing),
      entitlementRemoteProvider.overrideWithValue(remote),
      authStateChangesProvider.overrideWith((ref) => Stream.value(user)),
      guideStoreProvider.overrideWithValue(store ?? MemoryGuideStore()),
      guideImagesProvider.overrideWithValue(images ?? RecordingImages()),
    ];

/// Lets microtasks and stream events run.
Future<void> settle() => Future<void>.delayed(Duration.zero);

extension ContainerSettle on ProviderContainer {
  Future<void> settleAll([int times = 10]) async {
    for (var i = 0; i < times; i++) {
      await settle();
    }
  }
}

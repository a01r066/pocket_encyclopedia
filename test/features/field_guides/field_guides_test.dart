import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_encyclopedia/core/error/failure.dart';
import 'package:pocket_encyclopedia/core/widgets/parental_gate.dart';
import 'package:pocket_encyclopedia/features/encyclopedia/data/datasources/encyclopedia_remote_datasource.dart';
import 'package:pocket_encyclopedia/features/encyclopedia/data/models/article_model.dart';
import 'package:pocket_encyclopedia/features/encyclopedia/data/repositories/encyclopedia_repository_impl.dart';
import 'package:pocket_encyclopedia/features/field_guides/domain/field_guide.dart';
import 'package:pocket_encyclopedia/features/field_guides/presentation/pages/field_guide_page.dart';
import 'package:pocket_encyclopedia/features/field_guides/presentation/providers/field_guides_providers.dart';
import 'package:pocket_encyclopedia/features/premium/domain/premium_models.dart';
import 'package:pocket_encyclopedia/features/premium/presentation/providers/premium_providers.dart';
import 'package:pocket_encyclopedia/shared/providers/firebase_providers.dart';

import '../../helpers/fixtures.dart';
import '../../helpers/premium_fakes.dart';

/// Server unreachable for single articles (as when offline).
class OfflineDataSource extends EncyclopediaRemoteDataSource {
  OfflineDataSource(super.db, {super.language});

  @override
  Future<ArticleModel> getArticle(String id) =>
      throw FirebaseException(plugin: 'cloud_firestore', code: 'unavailable');
}

Future<FakeFirebaseFirestore> guidesFirestore() async {
  final db = await seededFirestore();
  await db.collection('articles').doc('volcano').update({
    'hero': {'imageUrl': 'https://img/volcano.png', 'altText': 'Volcano'},
    'i18n': {
      'vi': {
        'title': 'Núi lửa',
        'summary': 'Nơi đá nóng chảy thoát ra.',
        'sections': [
          {'heading': 'Tổng quan', 'body': 'Nội dung về núi lửa.'},
        ],
      },
    },
  });
  await db.collection('fieldGuides').doc('earth').set({
    'title': 'Planet Earth',
    'description': 'Rocks and fire.',
    'status': 'published',
    'order': 1,
    'version': 2,
    'free': true,
    'coverUrl': 'https://img/earth-cover.png',
    'articleIds': ['volcano', 'plate', 'draft-one'],
    'i18n': {
      'vi': {'title': 'Trái Đất'},
    },
  });
  await db.collection('fieldGuides').doc('science').set({
    'title': 'Science lab',
    'status': 'published',
    'order': 2,
    'free': false,
    'articleIds': ['lava-lamp'],
  });
  await db.collection('fieldGuides').doc('hidden').set({
    'title': 'Hidden',
    'status': 'draft',
    'order': 3,
    'articleIds': ['plate'],
  });
  return db;
}

void main() {
  late FakeFirebaseFirestore db;
  late MemoryGuideStore store;
  late RecordingImages images;
  late ScriptedBilling billing;
  late ScriptedRemote remote;

  setUp(() async {
    db = await guidesFirestore();
    store = MemoryGuideStore();
    images = RecordingImages();
    billing = ScriptedBilling();
    remote = ScriptedRemote();
  });

  Future<ProviderContainer> make() async {
    final prefs = await testPrefs();
    final c = ProviderContainer.test(overrides: [
      prefsProvider.overrideWithValue(prefs),
      firestoreProvider.overrideWithValue(db),
      ...premiumOverrides(billing: billing, remote: remote, store: store, images: images),
    ]);
    c.listen(guideDownloadsProvider, (_, _) {});
    c.listen(isPremiumProvider, (_, _) {});
    await c.settleAll();
    return c;
  }

  Future<void> goPremium(ProviderContainer c) async {
    await c.read(premiumProvider.notifier).buy(annualOffer);
    billing.controller.add(billing.purchase(PremiumProducts.annual));
    await c.settleAll();
  }

  test('lists published guides in order', () async {
    final c = await make();
    final guides = await c.read(fieldGuidesProvider.future);
    expect(guides.map((g) => g.id), ['earth', 'science']);
    expect(guides.first.version, 2);
    expect(guides.first.free, isTrue);
    expect(guides.last.free, isFalse);
  });

  test('a free guide downloads its published articles and pictures', () async {
    final c = await make();
    final earth = (await c.read(fieldGuidesProvider.future)).first;
    expect(await c.read(guideDownloadsProvider.notifier).download(earth), isTrue);

    final saved = store.guides['earth']!;
    expect(saved.articleIds, ['volcano', 'plate'], reason: 'drafts are skipped');
    expect(saved.version, 2);
    expect(images.fetched, ['https://img/earth-cover.png', 'https://img/volcano.png']);
    expect(c.read(savedImageUrlsProvider), contains('https://img/volcano.png'));
    expect(c.read(guideDownloadsProvider).progress, isEmpty);
    // Saved with every language and JSON-safe dates.
    final raw = store.articles['earth']!['volcano']!;
    expect(raw['i18n'], isNotNull);
    expect(raw['reviewedAt'], isA<String>());
  });

  test('a Premium guide needs Premium', () async {
    final c = await make();
    final science = (await c.read(fieldGuidesProvider.future)).last;
    final n = c.read(guideDownloadsProvider.notifier);
    expect(n.canDownload(science), isFalse);
    expect(await n.download(science), isFalse);
    expect(store.guides, isEmpty);

    await goPremium(c);
    expect(n.canDownload(science), isTrue);
    expect(await n.download(science), isTrue);
  });

  test('removing a guide drops pictures no other guide uses', () async {
    final c = await make();
    await goPremium(c);
    final guides = await c.read(fieldGuidesProvider.future);
    final n = c.read(guideDownloadsProvider.notifier);
    for (final g in guides) {
      await n.download(g);
    }
    await n.remove('earth');
    expect(store.guides.keys, ['science']);
    expect(images.evicted, ['https://img/earth-cover.png', 'https://img/volcano.png']);
    expect(c.read(guideDownloadsProvider).saved.keys, ['science']);
  });

  test('offline, articles come from saved guides in the reader\'s language', () async {
    final c = await make();
    final earth = (await c.read(fieldGuidesProvider.future)).first;
    await c.read(guideDownloadsProvider.notifier).download(earth);

    final source = c.read(offlineArticleSourceProvider);
    final repo = EncyclopediaRepositoryImpl(OfflineDataSource(db, language: 'vi'), offline: source);
    final result = await repo.getArticle('volcano');
    expect(result.isRight(), isTrue);
    expect(result.getOrElse(() => throw 'x').title, 'Núi lửa');

    final missing = await EncyclopediaRepositoryImpl(OfflineDataSource(db), offline: source)
        .getArticle('lava-lamp');
    expect(missing.fold((f) => f, (_) => null), isA<NetworkFailure>());
  });

  test('saved Premium guides are readable only while Premium is on', () async {
    final c = await make();
    await goPremium(c);
    final science = (await c.read(fieldGuidesProvider.future)).last;
    await c.read(guideDownloadsProvider.notifier).download(science);
    final source = c.read(offlineArticleSourceProvider);
    expect(await source.rawArticle('lava-lamp'), isNotNull);

    remote.answer = (_) => const Entitlement();
    billing.controller.add(billing.purchase(PremiumProducts.annual, restored: true));
    await c.settleAll();
    expect(c.read(isPremiumProvider), isFalse);
    expect(await source.rawArticle('lava-lamp'), isNull);
  });

  test('saved guides survive the round trip through JSON', () {
    final g = SavedGuide(
      id: 'earth',
      title: 'Planet Earth',
      version: 3,
      free: true,
      articleIds: const ['a'],
      imageUrls: const ['u'],
      savedAt: DateTime.utc(2026, 12, 9),
    );
    final back = SavedGuide.fromJson(g.toJson())!;
    expect(back.title, 'Planet Earth');
    expect(back.version, 3);
    expect(back.isOlderThan(const FieldGuide(id: 'earth', title: 't', version: 4)), isTrue);
    expect(SavedGuide.fromJson({'id': 'x'}), isNull);
  });

  group('guide page', () {
    Future<void> show(WidgetTester tester, String id) async {
      final prefs = await testPrefs();
      tester.view.physicalSize = const Size(1170, 4000);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(testApp(
        FieldGuidePage(guideId: id),
        overrides: [
          prefsProvider.overrideWithValue(prefs),
          firestoreProvider.overrideWithValue(db),
          ...premiumOverrides(billing: billing, remote: remote, store: store, images: images),
        ],
      ));
      await tester.pumpAndSettle();
    }

    testWidgets('free guide: download, then saved with a remove button', (tester) async {
      await show(tester, 'earth');
      expect(find.text('Planet Earth'), findsWidgets);
      expect(find.text('Volcanoes'), findsOneWidget);
      expect(find.text('Tectonic plates'), findsOneWidget);
      expect(find.text('Free'), findsOneWidget);

      await tester.tap(find.text('Download for offline'));
      await tester.pumpAndSettle();
      expect(find.text('Saved on this device.'), findsOneWidget);
      expect(find.text('Remove download'), findsOneWidget);

      await tester.tap(find.text('Remove download'));
      await tester.pumpAndSettle();
      expect(find.text('Download for offline'), findsOneWidget);
    });

    testWidgets('Premium guide without Premium asks a grown-up first', (tester) async {
      await show(tester, 'science');
      expect(find.text('Premium'), findsOneWidget);
      await tester.tap(find.text('Unlock with Premium'));
      await tester.pumpAndSettle();
      expect(find.byType(ParentalGateDialog), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(store.guides, isEmpty);
    });
  });
}

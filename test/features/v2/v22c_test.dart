import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_encyclopedia/features/encyclopedia/domain/entities/article.dart';
import 'package:pocket_encyclopedia/features/encyclopedia/presentation/pages/connections_page.dart';
import 'package:pocket_encyclopedia/features/encyclopedia/presentation/providers/connections_providers.dart';
import 'package:pocket_encyclopedia/features/encyclopedia/presentation/providers/encyclopedia_providers.dart';
import 'package:pocket_encyclopedia/features/encyclopedia/presentation/widgets/connections_section.dart';
import 'package:pocket_encyclopedia/features/field_guides/presentation/providers/field_guides_providers.dart';
import 'package:pocket_encyclopedia/features/history/presentation/providers/history_providers.dart';
import 'package:pocket_encyclopedia/l10n/l10n.dart';
import 'package:pocket_encyclopedia/shared/providers/firebase_providers.dart';

import '../../helpers/fixtures.dart';
import '../../helpers/premium_fakes.dart';

Article a(String id, [List<ArticleConnection> links = const []]) =>
    Article(id: id, title: id, categoryId: 'earth', summary: 's', connections: links);

/// seededFirestore + typed links: volcano → plate (causedBy); lava-lamp →
/// volcano (influencedBy); draft-one → volcano (never shown).
Future<FakeFirebaseFirestore> linkedDb() async {
  final db = await seededFirestore();
  await db.doc('articles/volcano').update({
    'connections': [
      {'type': 'causedBy', 'articleId': 'plate'},
      {'type': 'partOf', 'articleId': 'missing'},
      {'type': 'nonsense', 'articleId': 'plate'},
    ],
    'connectionIds': ['plate', 'missing'],
  });
  await db.doc('articles/lava-lamp').update({
    'connections': [
      {'type': 'influencedBy', 'articleId': 'volcano'},
    ],
    'connectionIds': ['volcano'],
  });
  await db.doc('articles/draft-one').update({
    'connections': [
      {'type': 'partOf', 'articleId': 'volcano'},
    ],
    'connectionIds': ['volcano'],
  });
  return db;
}

void main() {
  test('links merge both directions, each once, never to itself', () {
    final volcano = a('volcano', const [
      ArticleConnection(type: ConnectionType.causedBy, articleId: 'plate'),
      ArticleConnection(type: ConnectionType.relatedTo, articleId: 'gone'),
    ]);
    final plate = a('plate', const [ArticleConnection(type: ConnectionType.causes, articleId: 'volcano')]);
    final lamp = a('lamp', const [ArticleConnection(type: ConnectionType.influencedBy, articleId: 'volcano')]);
    final links = mergeConnections(volcano, [plate], [plate, lamp, volcano]);
    expect([for (final (t, x) in links) '${t.wire}:${x.id}'], ['causedBy:plate', 'influenced:lamp']);
    expect(ConnectionType.values.every((t) => t.inverse.inverse == t), isTrue);
    expect(ArticleConnection.fromJson({'type': 'partOf', 'articleId': ''}), isNull);
  });

  testWidgets('How it connects and the explorer, from both sides', (tester) async {
    final db = await linkedDb();
    final prefs = await testPrefs();
    final router = GoRouter(initialLocation: '/start', routes: [
      GoRoute(path: '/start', builder: (_, _) => const Scaffold(body: SingleChildScrollView(child: ConnectionsSection(articleId: 'volcano')))),
      GoRoute(path: '/connections/:id', builder: (_, s) => ConnectionsPage(articleId: s.pathParameters['id']!)),
      GoRoute(path: '/article/:id', builder: (_, s) => Text('article ${s.pathParameters['id']}')),
    ]);
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      retry: (_, _) => null,
      overrides: [firestoreProvider.overrideWithValue(db), prefsProvider.overrideWithValue(prefs)],
      child: MaterialApp.router(
        routerConfig: router,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text('How it connects'), findsOneWidget);
    expect(find.text('Caused by'), findsOneWidget);
    expect(find.widgetWithText(ActionChip, 'Tectonic plates'), findsOneWidget);
    expect(find.text('Influenced'), findsOneWidget, reason: 'the inverse of the lamp\'s link');
    expect(find.widgetWithText(ActionChip, 'Lava lamps'), findsOneWidget);
    expect(find.text('Unfinished draft'), findsNothing);

    await tester.tap(find.text('Explore connections'));
    await tester.pumpAndSettle();
    expect(find.text('Volcanoes'), findsOneWidget, reason: 'in the middle');
    expect(find.bySemanticsLabel(RegExp('Connections of Volcanoes: 2 articles')), findsOneWidget);
    // Walk: the plate moves to the middle and shows the inverse link.
    await tester.tap(find.text('Tectonic plates').last);
    await tester.pumpAndSettle();
    expect(find.text('Led to'), findsWidgets);
    expect(find.text('Volcanoes'), findsWidgets);
  });

  test('Because you read picks unread linked articles', () async {
    final db = await linkedDb();
    final prefs = await testPrefs();
    final container = ProviderContainer(overrides: [
      firestoreProvider.overrideWithValue(db),
      prefsProvider.overrideWithValue(prefs),
      ...premiumOverrides(billing: ScriptedBilling(), remote: ScriptedRemote()),
    ]);
    addTearDown(container.dispose);
    expect(await container.read(becauseYouReadProvider.future), isNull, reason: 'no history yet');
    final volcano = await container.read(articleProvider('volcano').future);
    await container.read(deviceHistoryProvider.notifier).record(volcano, 1.0);
    final picks = await container.read(becauseYouReadProvider.future);
    expect(picks!.$1, 'Volcanoes');
    expect(picks.$2.map((x) => x.id), containsAll(['plate', 'lava-lamp']));
    expect(picks.$2.map((x) => x.id), isNot(contains('volcano')));
  });

  test('single articles saved for offline reading, kept apart from guides', () async {
    final db = await seededFirestore();
    await db.doc('articles/volcano').update({'hero': {'imageUrl': 'https://img/v.png', 'altText': 'V', 'labels': []}});
    final prefs = await testPrefs();
    final store = MemoryGuideStore();
    final images = RecordingImages();
    final container = ProviderContainer(overrides: [
      firestoreProvider.overrideWithValue(db),
      prefsProvider.overrideWithValue(prefs),
      ...premiumOverrides(billing: ScriptedBilling(), remote: ScriptedRemote(), store: store, images: images),
    ]);
    addTearDown(container.dispose);
    await container.settleAll();
    final notifier = container.read(guideDownloadsProvider.notifier);
    expect(await notifier.saveArticle('volcano'), isTrue);
    expect(await notifier.saveArticle('plate'), isTrue);
    expect(await notifier.saveArticle('draft-one'), isFalse, reason: 'drafts are not published');
    expect(container.read(offlineArticleIdsProvider), ['volcano', 'plate']);
    expect(images.fetched, ['https://img/v.png']);
    final offline = await container.read(offlineArticlesProvider.future);
    expect(offline.map((x) => x.title), ['Tectonic plates', 'Volcanoes']);
    // Readable through the offline source like a guide article.
    expect(await container.read(offlineArticleSourceProvider).rawArticle('plate'), isNotNull);

    await notifier.removeArticle('volcano');
    expect(container.read(offlineArticleIdsProvider), ['plate']);
    expect(images.evicted, ['https://img/v.png']);
    await notifier.removeArticle('plate');
    expect(store.guides, isEmpty);
  });
}


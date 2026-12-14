import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_encyclopedia/core/error/failure.dart';
import 'package:pocket_encyclopedia/core/locale/content_language.dart';
import 'package:pocket_encyclopedia/core/speech/speech_service.dart';
import 'package:pocket_encyclopedia/core/storage/prefs_service.dart';
import 'package:pocket_encyclopedia/core/widgets/skeleton.dart';
import 'package:pocket_encyclopedia/core/typedefs/typedefs.dart';
import 'package:pocket_encyclopedia/features/auth/presentation/providers/auth_providers.dart';
import 'package:pocket_encyclopedia/features/encyclopedia/domain/entities/article.dart';
import 'package:pocket_encyclopedia/features/encyclopedia/domain/entities/category.dart';
import 'package:pocket_encyclopedia/features/encyclopedia/domain/repositories/encyclopedia_repository.dart';
import 'package:pocket_encyclopedia/features/encyclopedia/presentation/pages/article_page.dart';
import 'package:pocket_encyclopedia/features/encyclopedia/presentation/providers/encyclopedia_providers.dart';
import 'package:pocket_encyclopedia/features/progress/presentation/providers/activity_providers.dart';
import 'package:pocket_encyclopedia/shared/providers/firebase_providers.dart';

import '../../helpers/fixtures.dart';

/// Pretends the device is set to [lang].
class _FixedLanguage extends ContentLanguageNotifier {
  _FixedLanguage(this.lang);
  final String lang;
  @override
  String build() => lang;
}

/// Never finishes loading, to show the skeleton.
class _SlowRepo extends _FakeRepo {
  final pending = Completer<Never>();
  @override
  ResultFuture<Article> getArticle(String id) => pending.future;
}

/// Pieces of [finder]'s rich text that have a highlight background.
List<String> highlighted(WidgetTester tester) {
  final out = <String>[];
  for (final rt in tester.widgetList<RichText>(find.byType(RichText))) {
    rt.text.visitChildren((span) {
      if (span is TextSpan && span.style?.backgroundColor != null && span.text != null) {
        out.add(span.text!);
      }
      return true;
    });
  }
  return out;
}


class _FakeRepo implements EncyclopediaRepository {
  static const volcano = Article(
    id: 'volcano',
    title: 'Volcanoes',
    categoryId: 'earth',
    summary: 'Openings where molten rock escapes.',
    juniorSummary: 'Places where hot melted rock comes out.',
    hero: Illustration(
      altText: 'Cross-section of a volcano',
      labels: [
        ImageLabel(text: 'Magma chamber', x: 0.5, y: 0.8, detail: 'A pool of molten rock.'),
      ],
    ),
    sections: [
      ArticleSection(
        heading: 'How eruptions start',
        body: 'Pressure from magma builds.',
        juniorBody: 'Hot magma pushes up.',
      ),
      ArticleSection(heading: 'Where they form', body: 'Mostly near plate edges.'),
      ArticleSection(heading: 'Living nearby', body: 'Farmers love the rich soil.'),
    ],
    keyFacts: [KeyFact(label: 'Active volcanoes', value: 'About 1,350')],
    relatedIds: ['plate'],
    sources: [Source(title: 'USGS', url: 'https://www.usgs.gov/')],
    glossary: [GlossaryTerm(term: 'magma', definition: 'Melted rock underground.')],
    creditLine: 'Text © 2026 Example Press',
    sourceId: 'example-press',
  );

  @override
  ResultFuture<Article> getArticle(String id) async =>
      id == 'volcano' ? const Right(volcano) : const Left(NotFoundFailure());

  @override
  ResultFuture<List<Category>> getCategories() async => const Right([
        Category(
          id: 'earth',
          title: 'Earth',
          description: '',
          icon: CategoryIcon.earth,
          accentColor: 0xFFB5532E,
          order: 1,
        ),
      ]);

  @override
  ResultFuture<List<Article>> getArticlesByIds(List<String> ids) async => const Right([
        Article(
          id: 'plate',
          title: 'Tectonic plates',
          categoryId: 'earth',
          summary: 'Giant moving slabs of crust.',
        ),
      ]);

  @override
  ResultFuture<List<Article>> getArticlesByCategory(String categoryId) async =>
      const Right([]);

  @override
  ResultFuture<List<Article>> getArticlesByCategories(List<String> categoryIds) async => const Right([]);

  @override
  ResultFuture<List<Article>> getDatedArticles() async => const Right([]);

  @override
  ResultFuture<List<Article>> getPlacedArticles() async => const Right([]);

  @override
  ResultFuture<List<Article>> getArticlesConnectedTo(String id) async => const Right([]);

  @override
  ResultFuture<List<Article>> getPublishedArticles({int limit = 200}) async => const Right([volcano]);

  @override
  ResultFuture<List<Article>> getRecentlyUpdated({int limit = 12}) async => const Right([volcano]);
}

void main() {
  late PrefsService prefs;
  late FakeSpeechService speech;

  setUp(() async {
    prefs = await testPrefs();
    speech = FakeSpeechService();
  });

  List overrides({String lang = 'en', EncyclopediaRepository? repo}) => [
        encyclopediaRepositoryProvider.overrideWithValue(repo ?? _FakeRepo()),
        contentLanguageProvider.overrideWith(() => _FixedLanguage(lang)),
        currentUserProvider.overrideWithValue(null),
        firestoreProvider.overrideWithValue(FakeFirebaseFirestore()),
        prefsProvider.overrideWithValue(prefs),
        speechServiceProvider.overrideWithValue(speech),
      ];

  Future<void> pumpArticle(WidgetTester tester, [String id = 'volcano', String lang = 'en']) async {
    await tester.pumpWidget(testApp(ArticlePage(articleId: id), overrides: overrides(lang: lang)));
    await tester.pumpAndSettle();
  }

  testWidgets('renders an article with facts, trail and review status',
      (tester) async {
    await pumpArticle(tester);

    expect(find.text('Volcanoes'), findsOneWidget);
    expect(find.text('EARTH'), findsOneWidget);
    expect(find.text('Not yet editorially reviewed'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Tectonic plates'), 200,
        scrollable: find.byType(Scrollable).first);
    expect(find.text('About 1,350'), findsOneWidget);
    expect(find.text('Keep exploring'), findsOneWidget);
 
    await tester.scrollUntilVisible(find.text('Text © 2026 Example Press'), 200,
        scrollable: find.byType(Scrollable).first);
    expect(find.bySemanticsLabel('Credit: Text © 2026 Example Press. Opens About.'),
        findsOneWidget);
  });

  testWidgets('tapping an image label opens its detail', (tester) async {
    await pumpArticle(tester);

    final hotspot = find.bySemanticsLabel('Label: Magma chamber');
    await tester.ensureVisible(hotspot);
    await tester.pumpAndSettle();
    await tester.tap(hotspot);
    await tester.pumpAndSettle();
    expect(find.text('A pool of molten rock.'), findsOneWidget);
  });

  testWidgets('reading level switch changes text and is remembered', (tester) async {
    await pumpArticle(tester);
    expect(find.text('Openings where molten rock escapes.'), findsOneWidget);

    await tester.tap(find.text('Younger'));
    await tester.pumpAndSettle();
    expect(find.text('Places where hot melted rock comes out.'), findsOneWidget);
    expect(find.textContaining('Hot magma pushes up.', findRichText: true), findsOneWidget);
    // Sections without younger text keep the standard text.
    expect(find.textContaining('Mostly near plate edges.', findRichText: true), findsOneWidget);
    expect(prefs.readingLevel, 'junior');
  });

  testWidgets('glossary words open a definition', (tester) async {
    await pumpArticle(tester);
    final term = find.textRange.ofSubstring('magma');
    await tester.ensureVisible(find.textContaining('magma', findRichText: true).first);
    await tester.pumpAndSettle();
    await tester.tapOnText(term.first);
    await tester.pumpAndSettle();
    expect(find.text('Melted rock underground.'), findsOneWidget);
  });

  testWidgets('related topics open a preview before leaving', (tester) async {
    await pumpArticle(tester);
    await tester.scrollUntilVisible(find.text('Tectonic plates'), 200,
        scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Tectonic plates'));
    await tester.pumpAndSettle();
    expect(find.text('Giant moving slabs of crust.'), findsOneWidget);
    expect(find.text('Read article'), findsOneWidget);
  });

  testWidgets('contents sheet jumps to a section', (tester) async {
    await pumpArticle(tester);
    // Below the fold (test viewport is 600 px tall).
    expect(tester.getRect(find.text('Sources')).top, greaterThan(600));

    await tester.tap(find.byTooltip('Contents'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Sources'));
    await tester.pumpAndSettle();

    // Now on screen (it's the last item, so it can't scroll to the very top).
    final top = tester.getRect(find.text('Sources')).top;
    expect(top, inInclusiveRange(0, 580));
  });

  testWidgets('read aloud speaks the current level and stops on leave',
      (tester) async {
    await pumpArticle(tester);
    await tester.tap(find.byTooltip('Read aloud'));
    await tester.pumpAndSettle();

    expect(speech.spoken.single.take(2),
        ['Volcanoes', 'Openings where molten rock escapes.']);

    await tester.pumpWidget(const SizedBox()); // page closes
    await tester.pumpAndSettle();
    expect(speech.stops, greaterThan(0));
  });

  testWidgets('opening an article records it for Continue reading', (tester) async {
    await pumpArticle(tester);
    expect(prefs.lastRead['id'], 'volcano');
  });

  testWidgets('v1.4 reading to the end counts as finished for the reader', (tester) async {
    await pumpArticle(tester);
    final c = ProviderScope.containerOf(tester.element(find.byType(ArticlePage)));
    expect(c.read(readerActivityProvider).finished, isNot(contains('volcano')));
    await tester.fling(find.byType(Scrollable).first, const Offset(0, -6000), 3000);
    await tester.pumpAndSettle();
    expect(c.read(readerActivityProvider).finished, contains('volcano'));
    expect(c.read(streakProvider).days, 1);
  });

  testWidgets('v1.4 key facts open the share cards', (tester) async {
    await pumpArticle(tester);
    await tester.ensureVisible(find.byTooltip('Share a fact'));
    await tester.tap(find.byTooltip('Share a fact'));
    await tester.pumpAndSettle();
    expect(find.text('Did you know?'), findsWidgets);
  });

  testWidgets('guests tapping bookmark are asked to sign in', (tester) async {
    await pumpArticle(tester);
    await tester.tap(find.byTooltip('Save topic'));
    await tester.pump();
    expect(find.text('Sign in to save topics.'), findsOneWidget);
  });

  testWidgets('missing article shows a friendly not-found message',
      (tester) async {
    await pumpArticle(tester, 'nope');
    expect(find.text("We couldn't find that topic."), findsOneWidget);
    expect(find.byType(FilledButton), findsOneWidget); // retry
  });

  group('v1.2', () {
    testWidgets('read-along highlights the word being spoken, then clears', (tester) async {
      speech
        ..script = [(partId: 's0.body', start: 0, end: 8)]
        ..hold = Completer<void>();
      await pumpArticle(tester);
      await tester.tap(find.byTooltip('Read aloud'));
      await tester.pump();
      expect(highlighted(tester), ['Pressure']);

      speech.hold!.complete();
      await tester.pumpAndSettle();
      expect(highlighted(tester), isEmpty);
    });

    testWidgets('a highlighted glossary word stays tappable', (tester) async {
      // "magma" in "Pressure from magma builds." is 14..19.
      speech
        ..script = [(partId: 's0.body', start: 14, end: 19)]
        ..hold = Completer<void>();
      await pumpArticle(tester);
      await tester.tap(find.byTooltip('Read aloud'));
      await tester.pumpAndSettle(); // auto-scroll brings the passage into view
      expect(highlighted(tester), ['magma']);
      expect(tester.getRect(find.textContaining('Pressure from')).top, inInclusiveRange(0, 600));
      await tester.tapOnText(find.textRange.ofSubstring('magma').first);
      await tester.pumpAndSettle();
      expect(find.text('Melted rock underground.'), findsOneWidget);
      speech.hold!.complete();
    });

    testWidgets('Listen from here starts at that section', (tester) async {
      await pumpArticle(tester);
      await tester.ensureVisible(find.byTooltip('Listen from here').at(1));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Listen from here').at(1));
      await tester.pumpAndSettle();
      expect(speech.spokenIds.single.first, 's1.heading');
      expect(speech.spoken.single.first, 'Where they form');
      expect(speech.spoken.single, isNot(contains('How eruptions start')));
    });

    testWidgets('read-aloud speaks in the content language', (tester) async {
      await pumpArticle(tester, 'volcano', 'vi');
      await tester.tap(find.byTooltip('Read aloud'));
      await tester.pumpAndSettle();
      expect(speech.languages.single, 'vi');
    });

    testWidgets('text size applies to the article and is remembered', (tester) async {
      await pumpArticle(tester);
      await tester.tap(find.byTooltip('Reading appearance'));
      await tester.pumpAndSettle();
      expect(find.text('Text size'), findsOneWidget);
      tester.widget<Slider>(find.byType(Slider)).onChanged!(4);
      await tester.pumpAndSettle();
      expect(find.text('Largest'), findsWidgets);
      await tester.tap(find.text('Sepia'));
      await tester.pumpAndSettle();
      expect(prefs.textSize, 4);
      expect(prefs.theme, 'sepia');

      Navigator.of(tester.element(find.text('Text size'))).pop();
      await tester.pumpAndSettle();
      final scaler = MediaQuery.textScalerOf(tester.element(find.text('Where they form')));
      expect(scaler.scale(10), closeTo(15, 0.001));
    });

    testWidgets('shows a skeleton of the page while loading', (tester) async {
      await tester.pumpWidget(testApp(
        const ArticlePage(articleId: 'volcano'),
        overrides: overrides(repo: _SlowRepo()),
      ));
      await tester.pump();
      expect(find.byType(ArticleSkeleton), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('shows a Surprise me button and a reading progress bar', (tester) async {
      await pumpArticle(tester);
      expect(find.text('Surprise me'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -3000));
      await tester.pumpAndSettle();
      expect(tester.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator)).value, 1.0);
    });
  });
}

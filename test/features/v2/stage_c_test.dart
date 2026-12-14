import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_encyclopedia/core/firestore/localized_json.dart';
import 'package:pocket_encyclopedia/core/widgets/parental_gate.dart';
import 'package:pocket_encyclopedia/features/encyclopedia/domain/entities/article.dart';
import 'package:pocket_encyclopedia/features/encyclopedia/presentation/pages/article_page.dart';
import 'package:pocket_encyclopedia/features/encyclopedia/presentation/widgets/glossary_text.dart';
import 'package:pocket_encyclopedia/shared/providers/firebase_providers.dart';

import '../../helpers/fixtures.dart';
import '../../helpers/premium_fakes.dart';

void main() {
  group('citations', () {
    test('markers come out of the text and point at sources by id', () {
      final c = parseCitations('Magma rises [^usgs] because it is light.[^nasa] Done [^nope].', ['usgs', null, 'nasa']);
      expect(c.text, 'Magma rises because it is light. Done.');
      expect(c.citations, const [
        Citation(offset: 11, sourceIndex: 0),
        Citation(offset: 32, sourceIndex: 2),
      ]);
      expect(parseCitations('Plain text.', const []).citations, isEmpty);
    });

    test('text pieces split where citations go', () {
      final pieces = splitAtOffsets([
        (text: 'Hello world', term: null, highlighted: false),
        (text: '!', term: null, highlighted: false),
      ], [5, 11]);
      expect(pieces.map((p) => p.text), ['Hello', ' world', '!']);
    });
  });

  group('blocks', () {
    test('known blocks parse; unknown and broken ones are skipped safely', () {
      expect(ArticleBlock.fromJson({'type': 'quote', 'text': 'Hi', 'attribution': 'Me'}), isA<QuoteBlock>());
      expect(ArticleBlock.fromJson({'type': 'callout', 'tone': 'warning', 'text': 'Careful'}), isA<CalloutBlock>()
          .having((c) => c.tone, 'tone', CalloutTone.warning));
      final table = ArticleBlock.fromJson({
        'type': 'table',
        'columns': ['A', 'B'],
        'rows': [
          {'cells': ['1', '2']},
          {'cells': ['only one']},
          ['old', 'shape'],
        ],
      });
      expect((table as TableBlock).rows, [['1', '2']]);
      expect(ArticleBlock.fromJson({'type': 'script', 'text': 'alert(1)'}), isNull);
      expect(ArticleBlock.fromJson({'type': 'list', 'items': []}), isNull);
      expect(ArticleBlock.fromJson('junk'), isNull);
      expect((ArticleBlock.fromJson({
        'type': 'timeline',
        'items': [
          {'date': '1883', 'title': 'Krakatoa'},
          {'date': '', 'title': 'no date'},
        ],
      }) as TimelineBlock).items, hasLength(1));
    });

    test('content types default to article', () {
      expect(ContentType.fromWire('place'), ContentType.place);
      expect(ContentType.fromWire('alien'), ContentType.article);
      expect(ContentType.fromWire(null), ContentType.article);
    });
  });

  group('language', () {
    final doc = {
      'title': 'Volcanoes',
      'summary': 'Hot.',
      'sections': [
        {'heading': 'A', 'body': 'a'},
        {'heading': 'B', 'body': 'b'},
      ],
      'i18n': {
        'vi': {
          'title': 'Núi lửa',
          'summary': 'Nóng.',
          'sections': [
            {'heading': 'A', 'body': 'a'},
            {'heading': 'B'},
          ],
        },
      },
    };

    test('an article is in a language only when title, summary and every section are', () {
      expect(isArticleTranslated(doc, 'en'), isTrue);
      expect(isArticleTranslated(doc, 'vi'), isFalse);
      expect(localizedArticleJson(doc, 'vi')['title'], 'Volcanoes');
      expect(localizedArticleJson(doc, 'vi')['missingLanguage'], 'vi');
      final full = {
        ...doc,
        'i18n': {
          'vi': {
            ...(doc['i18n'] as Map)['vi'] as Map,
            'sections': [
              {'heading': 'A', 'body': 'a'},
              {'heading': 'B', 'body': 'b'},
            ],
          },
        },
      };
      expect(isArticleTranslated(full, 'vi'), isTrue);
      expect(localizedArticleJson(full, 'vi')['title'], 'Núi lửa');
      expect(localizedArticleJson(full, 'vi').containsKey('missingLanguage'), isFalse);
    });
  });

  group('article page', () {
    Future<FakeFirebaseFirestore> richDb() async {
      final db = await seededFirestore();
      await db.doc('articles/volcano').update({
        'contentType': 'place',
        'subtitle': 'Mountains that breathe fire',
        'sources': [
          {'title': 'USGS', 'id': 'usgs'},
          {'title': 'Smithsonian', 'id': 'gvp'},
        ],
        'sections': [
          {
            'heading': 'Overview',
            'body': 'Magma rises [^gvp] fast.',
            'blocks': [
              {'id': 'b1', 'type': 'callout', 'tone': 'tip', 'title': 'Did you know?', 'text': 'Obsidian is volcanic glass.'},
              {
                'id': 'b2',
                'type': 'table',
                'columns': ['Name', 'Height'],
                'rows': [
                  {'cells': ['Fuji', '3,776 m']},
                ],
              },
              {'id': 'b3', 'type': 'mystery', 'text': 'never shown'},
            ],
          },
        ],
      });
      return db;
    }

    Future<void> pump(WidgetTester tester, FakeFirebaseFirestore db) async {
      tester.view.physicalSize = const Size(700, 2600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(testApp(const ArticlePage(articleId: 'volcano'), overrides: [
        prefsProvider.overrideWithValue(await testPrefs()),
        firestoreProvider.overrideWithValue(db),
        ...premiumOverrides(billing: ScriptedBilling(), remote: ScriptedRemote()),
      ]));
      await tester.pumpAndSettle();
    }

    testWidgets('shows the kind, subtitle, numbered citations, blocks and numbered sources', (tester) async {
      final semantics = tester.ensureSemantics();
      await pump(tester, await richDb());
      expect(find.text('Place'), findsOneWidget);
      expect(find.text('Mountains that breathe fire'), findsOneWidget);
      expect(find.textContaining(RegExp(r'Magma rises\W? fast\.'), findRichText: true), findsOneWidget);
      expect(find.text('[2]'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('Source 2')), findsWidgets);
      expect(find.text('Did you know?'), findsOneWidget);
      expect(find.text('Obsidian is volcanic glass.'), findsOneWidget);
      expect(find.text('Fuji'), findsOneWidget);
      expect(find.text('never shown'), findsNothing);
      expect(find.text('1. USGS'), findsOneWidget);
      expect(find.text('2. Smithsonian'), findsOneWidget);
      expect(find.textContaining("isn't written in"), findsNothing);
      semantics.dispose();
    });

    testWidgets('report a problem asks a grown-up, then sends what is wrong', (tester) async {
      final db = await richDb();
      await pump(tester, db);
      await tester.ensureVisible(find.text('Report a problem'));
      await tester.tap(find.text('Report a problem'));
      await tester.pumpAndSettle();
      expect(find.byType(ParentalGateDialog), findsOneWidget);
      final sum = tester.widget<Text>(find.byKey(ParentalGateDialog.questionKey)).data!;
      final parts = sum.split(' × ').map(int.parse).toList();
      await tester.enterText(find.byType(TextField), '${parts[0] * parts[1]}');
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Something is wrong'));
      await tester.pump();
      await tester.enterText(find.byType(TextField), 'Fuji is taller.');
      await tester.tap(find.text('Send'));
      await tester.pumpAndSettle();
      final reports = await db.collection('feedback').get();
      expect(reports.docs, hasLength(1));
      final r = reports.docs.single.data();
      expect(r['articleId'], 'volcano');
      expect(r['kind'], 'mistake');
      expect(r['message'], 'Fuji is taller.');
      expect(r['status'], 'new');
      expect(r.keys, isNot(contains('uid')));
      expect(find.text('Thank you. Our editors will take a look.'), findsOneWidget);
    });
  });
}

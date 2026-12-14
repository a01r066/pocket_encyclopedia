import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_encyclopedia/features/about/data/datasources/content_sources_remote_datasource.dart';
import 'package:pocket_encyclopedia/features/encyclopedia/data/datasources/encyclopedia_remote_datasource.dart';
import 'package:pocket_encyclopedia/features/quizzes/data/datasources/quiz_remote_datasource.dart';

/// Documents shaped like the content-package importer writes them
/// (tool/content_package/lib.mjs `toFirestoreDocs`).
Future<FakeFirebaseFirestore> importedFirestore() async {
  final db = FakeFirebaseFirestore();
  const stamp = {'packageId': 'example-2026-12', 'sourceId': 'pocket-original'};
  await db.collection('contentSources').doc('pocket-original').set({
    'name': 'Pocket Encyclopedia editorial team',
    'creditLine': 'Text and illustrations © 2026 Pocket Encyclopedia',
    'url': 'https://example.org/about',
    'i18n': {
      'vi': {
        'creditLine': 'Nội dung và hình minh họa © 2026 Pocket Encyclopedia',
      },
    },
  });
  await db.collection('contentSources').doc('another').set({
    'name': 'Atlas Press',
    'creditLine': '',
  });
  await db.collection('categories').doc('weather').set({
    'title': 'Weather',
    'description': 'Sky and seasons',
    'icon': 'earth',
    'accent': '#2F7FC1',
    'order': 20,
    ...stamp,
    'i18n': {
      'vi': {'title': 'Thời tiết'},
    },
  });
  await db.collection('articles').doc('rainbows').set({
    'title': 'Rainbows',
    'categoryId': 'weather',
    'status': 'published',
    'summary': 'Sunlight split by raindrops.',
    'sections': [
      {'heading': 'Light', 'body': 'Sunlight is a mix of colours.'},
    ],
    'glossary': [
      {'term': 'raindrop', 'definition': 'A drop of rain.'},
    ],
    'creditLine': 'Text and illustrations © 2026 Pocket Encyclopedia',
    ...stamp,
    'i18n': {
      'vi': {
        'title': 'Cầu vồng',
        'creditLine': 'Nội dung và hình minh họa © 2026 Pocket Encyclopedia',
        'sections': [
          {'heading': 'Ánh sáng', 'body': 'Ánh nắng là hỗn hợp màu.'},
        ],
        'glossary': [
          {'term': 'giọt mưa', 'definition': 'Một giọt nước mưa.'},
        ],
      },
    },
  });
  await db.collection('quizzes').doc('weather-basics').set({
    'title': 'Weather basics',
    'description': '',
    'status': 'published',
    'order': 0,
    'questions': [
      {
        'prompt': 'What splits sunlight?',
        'options': ['Raindrops', 'Wind'],
        'correctIndex': 0,
        'explanation': '',
      },
    ],
    'i18n': {
      'vi': {
        'title': 'Thời tiết cơ bản',
        'questions': [
          {
            'prompt': 'Điều gì tách ánh nắng?',
            'options': ['Giọt mưa'],
          },
        ],
      },
    },
  });
  return db;
}

void main() {
  test(
    'articles are shown whole in one language: Vietnamese when fully translated, else English with a note',
    () async {
      final db = await importedFirestore();
      final vi = EncyclopediaRemoteDataSource(db, language: 'vi');
      // The fixture's Vietnamese has no summary: not fully translated.
      var article = (await vi.getArticle('rainbows')).toEntity();
      expect(article.title, 'Rainbows');
      expect(article.summary, 'Sunlight split by raindrops.');
      expect(article.sections.single.body, 'Sunlight is a mix of colours.');
      expect(article.missingLanguage, 'vi');
      expect(article.creditLine, 'Text and illustrations © 2026 Pocket Encyclopedia');
      expect((await vi.getCategories()).single.title, 'Thời tiết');

      await db.doc('articles/rainbows').update({'i18n.vi.summary': 'Ánh nắng bị giọt mưa tách ra.'});
      article = (await vi.getArticle('rainbows')).toEntity();
      expect(article.title, 'Cầu vồng');
      expect(article.summary, 'Ánh nắng bị giọt mưa tách ra.');
      expect(article.sections.single.body, 'Ánh nắng là hỗn hợp màu.');
      expect(article.glossary.single.term, 'giọt mưa');
      expect(article.missingLanguage, isNull);
      expect(
        article.creditLine,
        'Nội dung và hình minh họa © 2026 Pocket Encyclopedia',
      );
      expect(article.sourceId, 'pocket-original');

      final en = EncyclopediaRemoteDataSource(db);
      final enArticle = (await en.getArticle('rainbows')).toEntity();
      expect(enArticle.title, 'Rainbows');
      expect(enArticle.missingLanguage, isNull);
      expect(
        enArticle.creditLine,
        'Text and illustrations © 2026 Pocket Encyclopedia',
      );
    },
  );

  test('quiz options stay English unless every option is translated', () async {
    final db = await importedFirestore();
    final quiz = (await QuizRemoteDataSource(
      db,
      language: 'vi',
    ).getQuiz('weather-basics')).toEntity();
    expect(quiz.title, 'Thời tiết cơ bản');
    expect(quiz.questions.single.prompt, 'Điều gì tách ánh nắng?');
    expect(quiz.questions.single.options, ['Raindrops', 'Wind']);
  });

  test('content sources are localised and sorted by name', () async {
    final db = await importedFirestore();
    final sources = [
      for (final m in await ContentSourcesRemoteDataSource(
        db,
        language: 'vi',
      ).getContentSources())
        m.toEntity(),
    ];
    expect(sources.map((s) => s.name), [
      'Atlas Press',
      'Pocket Encyclopedia editorial team',
    ]);
    expect(
      sources.last.creditLine,
      'Nội dung và hình minh họa © 2026 Pocket Encyclopedia',
    );
    expect(sources.last.url, 'https://example.org/about');
  });
}

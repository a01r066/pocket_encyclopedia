import 'dart:convert';
import 'dart:io';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_encyclopedia/core/error/exceptions.dart';
import 'package:pocket_encyclopedia/features/encyclopedia/data/datasources/encyclopedia_remote_datasource.dart';
import 'package:pocket_encyclopedia/features/quizzes/data/datasources/quiz_remote_datasource.dart';
import 'package:pocket_encyclopedia/features/search/data/datasources/search_remote_datasource.dart';
import 'package:pocket_encyclopedia/features/search/data/repositories/search_repository_impl.dart';
import 'package:pocket_encyclopedia/features/search/domain/entities/search_query.dart';
import 'package:pocket_encyclopedia/features/today/data/datasources/today_remote_datasource.dart';
import 'package:pocket_encyclopedia/features/today/data/repositories/today_repository_impl.dart';

/// The dev mock data (tool/seed/mock_content.json) is built to hit edge
/// cases. These tests pin down that the app handles each one as intended.
void main() {
  late FakeFirebaseFirestore db;

  Map<String, dynamic> load(String file) =>
      jsonDecode(File('tool/seed/$file').readAsStringSync()) as Map<String, dynamic>;

  setUpAll(() async {
    db = FakeFirebaseFirestore();
    final curated = load('content.json');
    final mock = load('mock_content.json');
    for (final col in ['categories', 'articles', 'quizzes']) {
      for (final raw in [...curated[col] as List, ...mock[col] as List]) {
        final data = Map<String, dynamic>.from(raw as Map);
        await db.collection(col).doc(data.remove('id') as String).set(data);
      }
    }
    // Same rule as seed.mjs: curated days win over mock days.
    for (final raw in [...curated['daily'] as List, ...mock['daily'] as List]) {
      final data = Map<String, dynamic>.from(raw as Map);
      final ref = db.collection('daily').doc(data.remove('date') as String);
      if (!(await ref.get()).exists) await ref.set(data);
    }
  });

  test('every published mock article parses; drafts and archived stay hidden', () async {
    final ds = EncyclopediaRemoteDataSource(db);
    final published = await ds.getPublishedArticles();
    expect(published.length, 7 + 42);
    for (final a in published) {
      expect(a.toEntity().sections, isNotEmpty, reason: a.id);
    }
    expect(() => ds.getArticle('mock-draft-article'), throwsA(isA<NotFoundException>()));
    expect(() => ds.getArticle('mock-archived-article'), throwsA(isA<NotFoundException>()));
  });

  test('the empty mock category lists nothing (empty state)', () async {
    expect(await EncyclopediaRemoteDataSource(db).getArticlesByCategory('mock-culture'), isEmpty);
  });

  test('edge-case articles look the way the mocks intend', () async {
    final ds = EncyclopediaRemoteDataSource(db);
    final long = (await ds.getArticle('mock-very-long-article')).toEntity();
    expect(long.sections, hasLength(10));
    expect(long.hero!.labels, hasLength(8));

    final bare = (await ds.getArticle('mock-bare-minimum')).toEntity();
    expect(bare.hero, isNull);
    expect(bare.keyFacts, isEmpty);
    expect(bare.glossary, isEmpty);

    final broken = (await ds.getArticle('mock-broken-image')).toEntity();
    expect(broken.hero!.imageUrl, contains('example.invalid'));

    final mars = (await ds.getArticle('mock-mars')).toEntity();
    expect(mars.relatedIds, contains('mock-draft-article'));
    final related = await ds.getArticlesByIds(mars.relatedIds);
    expect(related.map((a) => a.id), isNot(contains('mock-draft-article')));
  });

  test('search finds mock topics, including Vietnamese titles', () async {
    final repo = SearchRepositoryImpl(SearchRemoteDataSource(db));
    Future<String?> top(String q) async =>
        (await repo.search(SearchQuery.parse(q))).getOrElse(() => []).firstOrNull?.id;
    expect(await top('Mars'), 'mock-mars');
    expect(await top('Hạ Long'), 'mock-vinh-ha-long');
    expect(await top('ha long bay'), 'mock-vinh-ha-long');
    expect(await top('Why do penguins swim?'), 'mock-penguins');
  });

  test('broken quiz question is dropped and the draft quiz is hidden', () async {
    final quizzes = await QuizRemoteDataSource(db).getQuizzes();
    final ids = quizzes.map((q) => q.id).toList();
    expect(ids, isNot(contains('mock-quiz-draft')));
    final broken = quizzes.firstWhere((q) => q.id == 'mock-quiz-broken');
    expect(broken.questions, hasLength(4));
    expect(broken.toEntity().questions, hasLength(3));
  });

  test('a Today schedule pointing at a draft falls back to a published article', () async {
    final repo = TodayRepositoryImpl(
      TodayRemoteDataSource(db),
      EncyclopediaRemoteDataSource(db),
      QuizRemoteDataSource(db),
    );
    final pick = (await repo.getDailyPick(DateTime(2026, 12, 6, 9))).getOrElse(() => throw 'left');
    expect(pick.article.id, isNot('mock-draft-article'));
    final scheduled = (await repo.getDailyPick(DateTime(2026, 12, 4, 9))).getOrElse(() => throw 'left');
    expect(scheduled.hook, startsWith('Mock hook for'));
  });
}

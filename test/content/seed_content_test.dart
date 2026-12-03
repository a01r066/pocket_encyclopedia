import 'dart:convert';
import 'dart:io';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_encyclopedia/features/encyclopedia/data/datasources/encyclopedia_remote_datasource.dart';
import 'package:pocket_encyclopedia/features/encyclopedia/domain/entities/reading_level.dart';
import 'package:pocket_encyclopedia/features/encyclopedia/presentation/widgets/glossary_text.dart';
import 'package:pocket_encyclopedia/features/quizzes/data/datasources/quiz_remote_datasource.dart';
import 'package:pocket_encyclopedia/features/search/data/datasources/search_remote_datasource.dart';
import 'package:pocket_encyclopedia/features/search/data/repositories/search_repository_impl.dart';
import 'package:pocket_encyclopedia/features/search/domain/entities/search_query.dart';
import 'package:pocket_encyclopedia/l10n/gen/app_localizations_en.dart';

/// Keeps tool/seed/content.json and the app's parsing/search in sync.
void main() {
  late FakeFirebaseFirestore db;

  setUpAll(() async {
    final json = jsonDecode(File('tool/seed/content.json').readAsStringSync())
        as Map<String, dynamic>;
    db = FakeFirebaseFirestore();
    for (final entry in {
      'categories': json['categories'],
      'articles': json['articles'],
      'quizzes': json['quizzes'],
    }.entries) {
      for (final raw in entry.value as List) {
        final data = Map<String, dynamic>.from(raw as Map);
        final id = data.remove('id') as String;
        await db.collection(entry.key).doc(id).set(data);
      }
    }
    for (final raw in (json['daily'] as List? ?? const [])) {
      final data = Map<String, dynamic>.from(raw as Map);
      await db.collection('daily').doc(data.remove('date') as String).set(data);
    }
  });

  test('every seed article and quiz parses', () async {
    final ds = EncyclopediaRemoteDataSource(db);
    final cats = await ds.getCategories();
    expect(cats, isNotEmpty);
    for (final c in cats) {
      for (final a in await ds.getArticlesByCategory(c.id)) {
        final entity = a.toEntity();
        expect(entity.sections, isNotEmpty, reason: a.id);
        expect(entity.hero?.altText, isNotEmpty, reason: a.id);
      }
    }
    final quizzes = await QuizRemoteDataSource(db).getQuizzes();
    expect(quizzes.every((q) => q.toEntity().questions.length == q.questions.length),
        isTrue);
  });

  test('every article has younger-reader text and working glossary words', () async {
    final ds = EncyclopediaRemoteDataSource(db);
    for (final model in await ds.getPublishedArticles()) {
      final a = model.toEntity();
      expect(a.hasJuniorText, isTrue, reason: a.id);
      expect(a.summaryFor(ReadingLevel.junior), isNot(a.summary), reason: a.id);
      expect(a.glossary, isNotEmpty, reason: a.id);
      for (final term in a.glossary) {
        final linked = a.sections.any((s) => [s.body, s.bodyFor(ReadingLevel.junior)]
            .any((text) => splitByGlossary(text, [term]).any((seg) => seg.term != null)));
        expect(linked, isTrue, reason: '${a.id}: "${term.term}" is never highlighted');
      }
    }
  });

  test('the suggested questions on the Search tab find the right article', () async {
    final repo = SearchRepositoryImpl(SearchRemoteDataSource(db));
    final l10n = AppLocalizationsEn();
    final expectations = {
      l10n.searchSuggestion1: 'Volcanoes',
      l10n.searchSuggestion2: 'The heart',
      l10n.searchSuggestion3: 'Magnets',
    };
    for (final MapEntry(key: question, value: title) in expectations.entries) {
      final result = await repo.search(SearchQuery.parse(question));
      final titles = result.getOrElse(() => []).map((a) => a.title).toList();
      expect(titles.firstOrNull, title, reason: question);
    }
  });
}

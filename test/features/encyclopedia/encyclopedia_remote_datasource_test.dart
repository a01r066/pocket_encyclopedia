import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_encyclopedia/core/error/exceptions.dart';
import 'package:pocket_encyclopedia/core/error/failure.dart';
import 'package:pocket_encyclopedia/features/encyclopedia/data/datasources/encyclopedia_remote_datasource.dart';
import 'package:pocket_encyclopedia/features/encyclopedia/data/repositories/encyclopedia_repository_impl.dart';
import 'package:pocket_encyclopedia/features/encyclopedia/domain/entities/category.dart';

import '../../helpers/fixtures.dart';

void main() {
  late EncyclopediaRemoteDataSource ds;

  setUp(() async => ds = EncyclopediaRemoteDataSource(await seededFirestore()));

  test('categories come back ordered with parsed colour and icon', () async {
    final cats = [for (final m in await ds.getCategories()) m.toEntity()];
    expect(cats.map((c) => c.id), ['earth', 'science']);
    expect(cats.first.accentColor, 0xFFB5532E);
    expect(cats.first.icon, CategoryIcon.earth);
  });

  test('category listing excludes drafts and sorts by title', () async {
    final list = await ds.getArticlesByCategory('earth');
    expect(list.map((a) => a.title), ['Tectonic plates', 'Volcanoes']);
  });

  test('article parses nested models and Timestamps', () async {
    final a = (await ds.getArticle('volcano')).toEntity();
    expect(a.sections.single.heading, 'Overview');
    expect(a.keyFacts.single.value, '42');
    expect(a.reviewedAt, DateTime.utc(2026, 11, 1).toLocal());
    expect(a.isReviewed, isTrue);
  });

  test('drafts and missing ids are not found', () async {
    expect(() => ds.getArticle('draft-one'), throwsA(isA<NotFoundException>()));
    expect(() => ds.getArticle('nope'), throwsA(isA<NotFoundException>()));
  });

  test('repository maps not-found to NotFoundFailure', () async {
    final repo = EncyclopediaRepositoryImpl(ds);
    final result = await repo.getArticle('nope');
    expect(result.fold((f) => f, (_) => null), isA<NotFoundFailure>());
  });

  test('getArticlesByIds keeps order and skips drafts/missing', () async {
    final list = await ds.getArticlesByIds(['plate', 'draft-one', 'missing', 'volcano']);
    expect(list.map((a) => a.id), ['plate', 'volcano']);
  });
}

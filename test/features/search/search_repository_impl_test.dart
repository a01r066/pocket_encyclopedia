import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_encyclopedia/features/search/data/datasources/search_remote_datasource.dart';
import 'package:pocket_encyclopedia/features/search/data/repositories/search_repository_impl.dart';
import 'package:pocket_encyclopedia/features/search/domain/entities/search_query.dart';

import '../../helpers/fixtures.dart';

void main() {
  late SearchRepositoryImpl repo;

  setUp(() async {
    repo = SearchRepositoryImpl(SearchRemoteDataSource(await seededFirestore()));
  });

  test('a question finds the matching article first; drafts never appear',
      () async {
    final result = await repo.search(SearchQuery.parse('Why do volcanoes erupt?'));
    final titles = result.getOrElse(() => []).map((a) => a.title).toList();
    expect(titles.first, 'Volcanoes');
    expect(titles, contains('Tectonic plates'));
    expect(titles, isNot(contains('Unfinished draft')));
  });

  test('title matches outrank keyword-only matches', () async {
    final result = await repo.search(SearchQuery.parse('lava'));
    final titles = result.getOrElse(() => []).map((a) => a.title).toList();
    expect(titles, ['Lava lamps', 'Volcanoes']);
  });

  test('empty query returns nothing without querying', () async {
    final result = await repo.search(SearchQuery.parse('why?'));
    expect(result.getOrElse(() => throw 'left'), isEmpty);
  });
}

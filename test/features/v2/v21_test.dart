import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_encyclopedia/core/error/failure.dart';
import 'package:pocket_encyclopedia/core/locale/content_language.dart';
import 'package:pocket_encyclopedia/core/typedefs/typedefs.dart';
import 'package:pocket_encyclopedia/core/theme/contrast.dart';
import 'package:pocket_encyclopedia/core/web/page_meta.dart';
import 'package:material_ui/material_ui.dart' show Color;
import 'package:pocket_encyclopedia/features/encyclopedia/domain/entities/article.dart';
import 'package:pocket_encyclopedia/features/encyclopedia/domain/repositories/encyclopedia_repository.dart';
import 'package:pocket_encyclopedia/features/encyclopedia/presentation/providers/encyclopedia_providers.dart';

Article a(String id, {List<String> related = const [], String category = 'earth'}) =>
    Article(id: id, title: id, categoryId: category, summary: '', relatedIds: related);

class _Repo implements EncyclopediaRepository {
  _Repo(this.articles);
  final Map<String, Article> articles;
  final categoryReads = <String>[];

  @override
  ResultFuture<Article> getArticle(String id) async =>
      articles[id] == null ? const Left(NotFoundFailure()) : Right(articles[id]!);

  @override
  ResultFuture<List<Article>> getArticlesByIds(List<String> ids) async =>
      Right([for (final id in ids) ?articles[id]]);

  @override
  ResultFuture<List<Article>> getArticlesByCategory(String categoryId) async {
    categoryReads.add(categoryId);
    return Right(articles.values.where((x) => x.categoryId == categoryId).toList());
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('keep exploring', () {
    test('curated first, then the same subject, no repeats, never itself', () {
      final self = a('volcano');
      final out = fillRelated(self, [a('plate'), a('lava')], [a('volcano'), a('plate'), a('rivers'), a('caves')]);
      expect(out.map((x) => x.id), ['plate', 'lava', 'rivers', 'caves']);
    });

    test('at most $keepExploringSize', () {
      final many = [for (var i = 0; i < 10; i++) a('a$i')];
      expect(fillRelated(a('x'), many.take(2).toList(), many), hasLength(keepExploringSize));
    });

    test('the provider tops up from the subject only when needed', () async {
      final repo = _Repo({
        'volcano': a('volcano', related: ['plate']),
        'plate': a('plate'),
        'rivers': a('rivers'),
        'lamp': a('lamp', category: 'science'),
      });
      final container = ProviderContainer(overrides: [encyclopediaRepositoryProvider.overrideWithValue(repo)]);
      addTearDown(container.dispose);
      final related = await container.read(relatedArticlesProvider('volcano').future);
      expect(related.map((x) => x.id), ['plate', 'rivers']);
      expect(repo.categoryReads, ['earth']);
    });
  });

  group('web page details', () {
    test('titles, descriptions and article links', () {
      expect(pageTitle('Volcanoes', 'Pocket Encyclopedia'), 'Volcanoes · Pocket Encyclopedia');
      expect(pageTitle(' ', 'Pocket Encyclopedia'), 'Pocket Encyclopedia');
      expect(metaDescription('Melted rock [^usgs] escapes.'), 'Melted rock escapes.');
      final d = metaDescription('word ' * 60, max: 50);
      expect(d.length <= 50 && d.endsWith('…'), isTrue);
      expect(articlePath('great-pyramid', 'en'), '/article/great-pyramid');
      expect(articlePath('great-pyramid', 'vi'), '/article/great-pyramid?lang=vi');
    });

    test('?lang= in the opened link picks the language', () {
      expect(linkLanguage(Uri.parse('https://x.web.app/article/v?lang=vi')), 'vi');
      expect(linkLanguage(Uri.parse('https://x.web.app/article/v?lang=fr')), isNull);
      expect(linkLanguage(Uri.parse('https://x.web.app/discover')), isNull);
      // Outside the web build the link is never consulted.
      expect(linkLanguage(), isNull);
    });
  });

  test('accent text is adjusted only as far as needed for 4.5:1', () {
    const sepia = Color(0xFFF4ECD8);
    const dark = Color(0xFF181E24);
    const earth = Color(0xFFB5532E);
    expect(contrastRatio(earth, sepia), lessThan(4.5));
    final onSepia = readableOn(earth, sepia);
    expect(contrastRatio(onSepia, sepia), greaterThanOrEqualTo(4.5));
    expect(contrastRatio(onSepia, sepia), lessThan(6));
    expect(contrastRatio(readableOn(earth, dark), dark), greaterThanOrEqualTo(4.5));
    const ink = Color(0xFF202B36);
    expect(readableOn(ink, sepia), ink);
  });
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../../core/locale/content_language.dart';
import '../../../../core/typedefs/typedefs.dart';
import '../../../../shared/providers/firebase_providers.dart';
import '../../../encyclopedia/domain/entities/article.dart';
import '../../data/datasources/search_remote_datasource.dart';
import '../../data/repositories/search_repository_impl.dart';
import '../../../../core/riverpod/cache_for.dart';
import '../../../encyclopedia/presentation/providers/encyclopedia_providers.dart';
import '../../domain/entities/search_query.dart';
import '../../domain/entities/title_match.dart';
import '../../domain/repositories/search_repository.dart';
import '../../../usage/usage_reporter.dart';
import 'recent_searches_notifier.dart';

final searchDataSourceProvider =
    Provider((ref) => SearchRemoteDataSource(
          ref.watch(firestoreProvider),
          language: ref.watch(contentLanguageProvider),
        ));

final searchRepositoryProvider = Provider<SearchRepository>(
  (ref) => SearchRepositoryImpl(ref.watch(searchDataSourceProvider)),
);

/// Raw text in the search field. Kept alive so switching tabs keeps it.
final searchTextProvider = StateProvider<String>((ref) => '');

final searchQueryProvider = Provider<SearchQuery>(
  (ref) => SearchQuery.parse(ref.watch(searchTextProvider)),
);

const searchDebounce = Duration(milliseconds: 300);

/// `null` means "nothing to search yet" (show suggestions instead).
final searchResultsProvider =
    FutureProvider.autoDispose<List<Article>?>((ref) async {
  final query = ref.watch(searchQueryProvider);
  if (query.isEmpty) return null;

  // Debounce: a newer keystroke disposes this run before the delay ends.
  await Future<void>.delayed(searchDebounce);
  if (!ref.mounted) return null;

  final results = (await ref.watch(searchRepositoryProvider).search(query)).getOrThrow();
  ref.read(usageReporterProvider).searched(results: results.length, terms: query.terms);
  return results;
});

final recentSearchesProvider =
    StateNotifierProvider<RecentSearchesNotifier, List<String>>(
  (ref) => RecentSearchesNotifier(ref.watch(prefsProvider)),
);

/// Kind of article chosen under the results (people, places …); null
/// shows every kind. Reset when the query changes.
final searchTypeProvider = StateProvider<ContentType?>((ref) => null);

/// Results are shown [searchPageSize] at a time ("Show more").
const searchPageSize = 20;

/// How many results are on screen. Reset when the query changes.
final searchVisibleProvider = StateProvider<int>((ref) => searchPageSize);

/// Subject chosen under the results; null shows every subject. Reset when
/// the query changes.
final searchCategoryProvider = StateProvider<String?>((ref) => null);

/// Published articles, for title suggestions while typing. One read, kept
/// for ten minutes.
final titleIndexProvider = FutureProvider.autoDispose<List<Article>>((ref) async {
  final list = (await ref.watch(encyclopediaRepositoryProvider).getPublishedArticles()).getOrThrow();
  ref.cacheFor(const Duration(minutes: 10));
  return list;
});

/// Up to five titles that match what is typed so far, including partial
/// words the keyword search can't match yet.
final titleSuggestionsProvider = Provider.autoDispose<List<Article>>((ref) {
  final text = ref.watch(searchTextProvider).trim();
  if (text.length < 2) return const [];
  final index = ref.watch(titleIndexProvider).value ?? const [];
  return index.where((a) => titleMatches(a.title, text)).take(5).toList();
});

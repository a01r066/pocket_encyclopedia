import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../../core/locale/content_language.dart';
import '../../../../core/typedefs/typedefs.dart';
import '../../../../shared/providers/firebase_providers.dart';
import '../../../encyclopedia/domain/entities/article.dart';
import '../../data/datasources/search_remote_datasource.dart';
import '../../data/repositories/search_repository_impl.dart';
import '../../domain/entities/search_query.dart';
import '../../domain/repositories/search_repository.dart';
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

  return (await ref.watch(searchRepositoryProvider).search(query))
      .getOrThrow();
});

final recentSearchesProvider =
    StateNotifierProvider<RecentSearchesNotifier, List<String>>(
  (ref) => RecentSearchesNotifier(ref.watch(prefsProvider)),
);

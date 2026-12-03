import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../../shared/providers/firebase_providers.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/datasources/bookmarks_remote_datasource.dart';
import '../../data/repositories/bookmarks_repository_impl.dart';
import '../../domain/entities/bookmark.dart';
import '../../domain/repositories/bookmarks_repository.dart';
import 'bookmarks_notifier.dart';
import 'bookmarks_state.dart';

final bookmarksDataSourceProvider =
    Provider((ref) => BookmarksRemoteDataSource(ref.watch(firestoreProvider)));

final bookmarksRepositoryProvider = Provider<BookmarksRepository>(
  (ref) => BookmarksRepositoryImpl(ref.watch(bookmarksDataSourceProvider)),
);

/// The one Firestore listener for bookmarks. Guests get an empty list and
/// never touch `users/…` (which would be a permission error).
final bookmarksProvider = StreamProvider<List<Bookmark>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value(const []);
  return ref.watch(bookmarksRepositoryProvider).watchBookmarks(user.uid);
});

final bookmarkToggleProvider =
    StateNotifierProvider<BookmarkToggleNotifier, BookmarkToggleState>(
  (ref) => BookmarkToggleNotifier(
    ref.watch(bookmarksRepositoryProvider),
    ref.watch(currentUserProvider)?.uid,
  ),
);

/// Saved ids with in-flight optimistic changes applied.
final bookmarkedIdsProvider = Provider<Set<String>>((ref) {
  final saved = {
    for (final b in ref.watch(bookmarksProvider).value ?? const <Bookmark>[])
      b.articleId,
  };
  final pending = ref.watch(bookmarkToggleProvider.select((s) => s.pending));
  pending.forEach((id, isSaved) => isSaved ? saved.add(id) : saved.remove(id));
  return saved;
});

/// Per-article selector: many widgets, one listener.
final isBookmarkedProvider = Provider.family<bool, String>(
  (ref, articleId) =>
      ref.watch(bookmarkedIdsProvider.select((ids) => ids.contains(articleId))),
);

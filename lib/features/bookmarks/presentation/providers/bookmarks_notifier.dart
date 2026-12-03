import 'package:flutter_riverpod/legacy.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/bookmark.dart';
import '../../domain/repositories/bookmarks_repository.dart';
import 'bookmarks_state.dart';

/// Optimistic toggle: flip immediately, write, roll back on failure.
class BookmarkToggleNotifier extends StateNotifier<BookmarkToggleState> {
  BookmarkToggleNotifier(this._repository, this._uid)
      : super(const BookmarkToggleState());

  final BookmarksRepository _repository;
  final String? _uid;

  /// Returns false when signed out (the caller prompts for sign-in).
  Future<bool> toggle(Bookmark bookmark, {required bool currentlySaved}) async {
    final uid = _uid;
    if (uid == null) return false;
    final id = bookmark.articleId;
    if (state.pending.containsKey(id)) return true; // ignore double taps

    state = state.copyWith(
      pending: {...state.pending, id: !currentlySaved},
      lastFailure: null,
    );

    final result = currentlySaved
        ? await _repository.remove(uid, id)
        : await _repository.add(uid, bookmark);
    if (!mounted) return true;

    final pending = {...state.pending}..remove(id);
    state = result.fold(
      (failure) => state.copyWith(pending: pending, lastFailure: failure),
      // Firestore's local snapshot already reflects the write, so dropping
      // the override causes no flicker.
      (_) => state.copyWith(pending: pending),
    );
    return true;
  }

  Failure? consumeFailure() {
    final f = state.lastFailure;
    if (f != null) state = state.copyWith(lastFailure: null);
    return f;
  }
}

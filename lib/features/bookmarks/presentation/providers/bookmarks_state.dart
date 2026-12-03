import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/error/failure.dart';

part 'bookmarks_state.freezed.dart';

@freezed
abstract class BookmarkToggleState with _$BookmarkToggleState {
  const factory BookmarkToggleState({
    /// Optimistic values (articleId → saved?) for writes still in flight.
    @Default({}) Map<String, bool> pending,
    /// Last failed toggle, for a one-shot snackbar.
    Failure? lastFailure,
  }) = _BookmarkToggleState;
}

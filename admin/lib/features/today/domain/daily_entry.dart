import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/model/localized_text.dart';

part 'daily_entry.freezed.dart';

/// `daily/{yyyy-MM-dd}`: an editor's pick for one day. Anything left empty
/// falls back to the app's automatic rotation.
@freezed
abstract class DailyEntry with _$DailyEntry {
  const factory DailyEntry({
    required String dateKey,
    String? articleId,
    /// A one-line teaser shown on the Curiosity card.
    @Default(LocalizedText.empty) LocalizedText hook,
    String? quizId,
    int? questionIndex,
    Timestamp? updatedAt,
    String? updatedBy,
  }) = _DailyEntry;
}

String dateKeyOf(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

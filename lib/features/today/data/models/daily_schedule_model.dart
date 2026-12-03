import 'package:freezed_annotation/freezed_annotation.dart';

part 'daily_schedule_model.freezed.dart';
part 'daily_schedule_model.g.dart';

/// `daily/{yyyy-MM-dd}` — an editor's choice for one day. Every field is
/// optional; anything missing falls back to the automatic rotation.
@freezed
abstract class DailyScheduleModel with _$DailyScheduleModel {
  const factory DailyScheduleModel({
    String? articleId,
    String? hook,
    String? quizId,
    int? questionIndex,
  }) = _DailyScheduleModel;

  factory DailyScheduleModel.fromJson(Map<String, dynamic> json) =>
      _$DailyScheduleModelFromJson(json);
}

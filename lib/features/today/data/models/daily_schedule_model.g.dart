// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'daily_schedule_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DailyScheduleModel _$DailyScheduleModelFromJson(Map<String, dynamic> json) =>
    _DailyScheduleModel(
      articleId: json['articleId'] as String?,
      hook: json['hook'] as String?,
      quizId: json['quizId'] as String?,
      questionIndex: (json['questionIndex'] as num?)?.toInt(),
    );

Map<String, dynamic> _$DailyScheduleModelToJson(_DailyScheduleModel instance) =>
    <String, dynamic>{
      'articleId': ?instance.articleId,
      'hook': ?instance.hook,
      'quizId': ?instance.quizId,
      'questionIndex': ?instance.questionIndex,
    };

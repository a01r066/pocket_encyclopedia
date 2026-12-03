// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bookmark_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_BookmarkModel _$BookmarkModelFromJson(Map<String, dynamic> json) =>
    _BookmarkModel(
      articleId: json['articleId'] as String,
      title: json['title'] as String,
      categoryId: json['categoryId'] as String,
      createdAt: const TimestampConverter().fromJson(json['createdAt']),
    );

Map<String, dynamic> _$BookmarkModelToJson(_BookmarkModel instance) =>
    <String, dynamic>{
      'articleId': instance.articleId,
      'title': instance.title,
      'categoryId': instance.categoryId,
      'createdAt': ?const TimestampConverter().toJson(instance.createdAt),
    };

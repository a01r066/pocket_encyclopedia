// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'content_source_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ContentSourceModel _$ContentSourceModelFromJson(Map<String, dynamic> json) =>
    _ContentSourceModel(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      creditLine: json['creditLine'] as String? ?? '',
      url: json['url'] as String?,
    );

Map<String, dynamic> _$ContentSourceModelToJson(_ContentSourceModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'creditLine': instance.creditLine,
      'url': ?instance.url,
    };

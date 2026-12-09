import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/content_source.dart';

part 'content_source_model.freezed.dart';
part 'content_source_model.g.dart';

/// `contentSources/{id}`, written by the content-package importer.
@freezed
abstract class ContentSourceModel with _$ContentSourceModel {
  const ContentSourceModel._();

  const factory ContentSourceModel({
    required String id,
    @Default('') String name,
    @Default('') String creditLine,
    String? url,
  }) = _ContentSourceModel;

  factory ContentSourceModel.fromJson(Map<String, dynamic> json) =>
      _$ContentSourceModelFromJson(json);

  ContentSource toEntity() => ContentSource(
    id: id,
    name: name.trim().isEmpty ? id : name.trim(),
    creditLine: creditLine.trim(),
    url: (url?.trim().isEmpty ?? true) ? null : url!.trim(),
  );
}

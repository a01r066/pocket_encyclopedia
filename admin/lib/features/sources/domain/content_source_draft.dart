import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/model/localized_text.dart';

part 'content_source_draft.freezed.dart';

/// `contentSources/{id}`: who supplied content and the credit their licence
/// requires. Shown on the app's About screen.
@freezed
abstract class ContentSourceDraft with _$ContentSourceDraft {
  const factory ContentSourceDraft({
    required String id,
    @Default(LocalizedText.empty) LocalizedText name,
    @Default(LocalizedText.empty) LocalizedText creditLine,
    @Default('') String url,
    String? lastPackageId,
    Timestamp? updatedAt,
    String? updatedBy,
    @Default({}) Map<String, dynamic> otherI18n,
    @Default({}) Map<String, dynamic> passthrough,
  }) = _ContentSourceDraft;
}

/// `contentPackages/{packageId}`, written by the importer (read-only here).
@freezed
abstract class ContentPackage with _$ContentPackage {
  const factory ContentPackage({
    required String packageId,
    @Default('') String version,
    @Default('') String sourceId,
    @Default('') String sourceName,
    @Default([]) List<String> languages,
    @Default({}) Map<String, int> counts,
    @Default(false) bool published,
    DateTime? importedAt,
  }) = _ContentPackage;
}

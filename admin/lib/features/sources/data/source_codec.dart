import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/firestore/doc_codec.dart';
import '../domain/content_source_draft.dart';

abstract final class SourceCodec {
  static const _known = {'name', 'creditLine', 'url', 'lastPackageId', 'updatedAt', 'updatedBy', 'i18n'};

  static ContentSourceDraft fromDoc(String id, Map<String, dynamic> data) {
    final vi = viOf(data);
    return ContentSourceDraft(
      id: id,
      name: textAt(data, vi, 'name'),
      creditLine: textAt(data, vi, 'creditLine'),
      url: str(data['url']),
      lastPackageId: str(data['lastPackageId']).isEmpty ? null : str(data['lastPackageId']),
      updatedAt: data['updatedAt'] is Timestamp ? data['updatedAt'] as Timestamp : null,
      updatedBy: data['updatedBy'] as String?,
      otherI18n: otherLanguages(data),
      passthrough: Map.of(data)..removeWhere((k, _) => _known.contains(k)),
    );
  }

  static Map<String, dynamic> toDoc(ContentSourceDraft s) => {
        ...s.passthrough,
        'name': s.name.enValue,
        'creditLine': s.creditLine.enValue,
        if (s.url.trim().isNotEmpty) 'url': s.url.trim(),
        'lastPackageId': ?s.lastPackageId,
        'updatedAt': s.updatedAt,
        'updatedBy': s.updatedBy,
        'i18n': ?i18nField({'name': s.name.vi, 'creditLine': s.creditLine.vi}, s.otherI18n),
      };

  static ContentPackage packageFromDoc(String id, Map<String, dynamic> data) => ContentPackage(
        packageId: id,
        version: str(data['version']),
        sourceId: str(data['sourceId']),
        sourceName: str(data['sourceName']),
        languages: asStrings(data['languages']),
        counts: {
          for (final MapEntry(:key, :value) in asMap(data['counts']).entries)
            if (value is num) key: value.toInt(),
        },
        published: data['published'] == true,
        importedAt: data['importedAt'] is Timestamp ? (data['importedAt'] as Timestamp).toDate() : null,
      );
}

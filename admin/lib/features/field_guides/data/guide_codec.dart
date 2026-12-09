import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/firestore/doc_codec.dart';
import '../../../core/model/content_status.dart';
import '../domain/guide_draft.dart';

/// Same shape the app reads (lib/features/field_guides/domain/field_guide.dart
/// in the app): English at the top, Vietnamese under `i18n.vi`.
abstract final class GuideCodec {
  static const _known = {
    'title', 'description', 'coverUrl', 'articleIds', 'free', 'status', 'order', 'version',
    'publishedAt', 'updatedAt', 'updatedBy', 'i18n',
  };

  static GuideDraft fromDoc(String id, Map<String, dynamic> data) {
    final vi = viOf(data);
    return GuideDraft(
      id: id,
      title: textAt(data, vi, 'title'),
      description: textAt(data, vi, 'description'),
      coverUrl: str(data['coverUrl']).isEmpty ? null : str(data['coverUrl']),
      articleIds: asStrings(data['articleIds']),
      free: data['free'] == true,
      status: ContentStatus.parse(data['status']),
      order: intOr(data['order'], 0),
      version: intOr(data['version'], 1).clamp(1, 1 << 30),
      publishedAt: data['publishedAt'] is Timestamp ? data['publishedAt'] as Timestamp : null,
      updatedAt: data['updatedAt'] is Timestamp ? data['updatedAt'] as Timestamp : null,
      updatedBy: data['updatedBy'] as String?,
      otherI18n: otherLanguages(data),
      passthrough: Map.of(data)..removeWhere((k, _) => _known.contains(k)),
    );
  }

  static Map<String, dynamic> toDoc(GuideDraft g) => {
        ...g.passthrough,
        'title': g.title.enValue,
        'description': g.description.enValue,
        'coverUrl': g.coverUrl,
        'articleIds': g.articleIds,
        'free': g.free,
        'status': g.status.name,
        'order': g.order,
        'version': g.version,
        'publishedAt': g.publishedAt,
        'updatedAt': g.updatedAt,
        'updatedBy': g.updatedBy,
        'i18n': ?i18nField({'title': g.title.vi, 'description': g.description.vi}, g.otherI18n),
      };
}

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/firestore/doc_codec.dart';
import '../../../core/model/content_status.dart';
import '../domain/collection_draft.dart';

/// Same shape the app reads (lib/features/collections/domain/collection.dart
/// in the app): English at the top, Vietnamese under `i18n.vi`.
abstract final class CollectionCodec {
  static const _known = {
    'title', 'description', 'coverUrl', 'articleIds', 'status', 'order',
    'publishedAt', 'updatedAt', 'updatedBy', 'i18n',
  };

  static CollectionDraft fromDoc(String id, Map<String, dynamic> data) {
    final vi = viOf(data);
    return CollectionDraft(
      id: id,
      title: textAt(data, vi, 'title'),
      description: textAt(data, vi, 'description'),
      coverUrl: str(data['coverUrl']).isEmpty ? null : str(data['coverUrl']),
      articleIds: asStrings(data['articleIds']),
      status: ContentStatus.parse(data['status']),
      order: intOr(data['order'], 0),
      publishedAt: data['publishedAt'] is Timestamp ? data['publishedAt'] as Timestamp : null,
      updatedAt: data['updatedAt'] is Timestamp ? data['updatedAt'] as Timestamp : null,
      updatedBy: data['updatedBy'] as String?,
      otherI18n: otherLanguages(data),
      passthrough: Map.of(data)..removeWhere((k, _) => _known.contains(k)),
    );
  }

  static Map<String, dynamic> toDoc(CollectionDraft g) => {
        ...g.passthrough,
        'title': g.title.enValue,
        'description': g.description.enValue,
        'coverUrl': g.coverUrl,
        'articleIds': g.articleIds,
        'status': g.status.name,
        'order': g.order,
        'publishedAt': g.publishedAt,
        'updatedAt': g.updatedAt,
        'updatedBy': g.updatedBy,
        'i18n': ?i18nField({'title': g.title.vi, 'description': g.description.vi}, g.otherI18n),
      };
}

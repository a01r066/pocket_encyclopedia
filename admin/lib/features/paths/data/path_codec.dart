import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/firestore/doc_codec.dart';
import '../../../core/model/content_status.dart';
import '../domain/path_draft.dart';

/// Same shape the app reads (lib/features/paths/domain/learning_path.dart).
abstract final class PathCodec {
  static const _known = {
    'title', 'description', 'categoryId', 'steps', 'quizId', 'free', 'status', 'order',
    'publishedAt', 'updatedAt', 'updatedBy', 'i18n',
  };

  static PathDraft fromDoc(String id, Map<String, dynamic> data) {
    final vi = viOf(data);
    String? opt(Object? v) => str(v).isEmpty ? null : str(v);
    return PathDraft(
      id: id,
      title: textAt(data, vi, 'title'),
      description: textAt(data, vi, 'description'),
      categoryId: opt(data['categoryId']),
      steps: [
        for (final (e, v) in pairs(data['steps'], vi['steps']))
          if (str(e['articleId']).isNotEmpty)
            PathStepDraft(articleId: str(e['articleId']), note: textAt(e, v, 'note')),
      ],
      quizId: opt(data['quizId']),
      free: data['free'] == true,
      status: ContentStatus.parse(data['status']),
      order: intOr(data['order'], 0),
      publishedAt: data['publishedAt'] is Timestamp ? data['publishedAt'] as Timestamp : null,
      updatedAt: data['updatedAt'] is Timestamp ? data['updatedAt'] as Timestamp : null,
      updatedBy: data['updatedBy'] as String?,
      otherI18n: otherLanguages(data),
      passthrough: Map.of(data)..removeWhere((k, _) => _known.contains(k)),
    );
  }

  static Map<String, dynamic> toDoc(PathDraft p) => {
        ...p.passthrough,
        'title': p.title.enValue,
        'description': p.description.enValue,
        'categoryId': p.categoryId,
        'steps': [
          for (final s in p.steps) {'articleId': s.articleId, 'note': s.note.enValue},
        ],
        'quizId': p.quizId,
        'free': p.free,
        'status': p.status.name,
        'order': p.order,
        'publishedAt': p.publishedAt,
        'updatedAt': p.updatedAt,
        'updatedBy': p.updatedBy,
        'i18n': ?i18nField({
          'title': p.title.vi,
          'description': p.description.vi,
          'steps': [for (final s in p.steps) {'note': s.note.vi}],
        }, p.otherI18n),
      };
}

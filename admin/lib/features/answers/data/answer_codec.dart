import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/firestore/doc_codec.dart';
import '../../../core/model/content_status.dart';
import '../domain/answer_draft.dart';

/// Same shape the app reads (lib/features/answers/domain/answer.dart).
abstract final class AnswerCodec {
  static const _known = {
    'question', 'answer', 'juniorAnswer', 'articleId', 'keywords', 'searchTerms', 'status',
    'order', 'publishedAt', 'updatedAt', 'updatedBy', 'i18n',
  };

  static AnswerDraft fromDoc(String id, Map<String, dynamic> data) {
    final vi = viOf(data);
    return AnswerDraft(
      id: id,
      question: textAt(data, vi, 'question'),
      answer: textAt(data, vi, 'answer'),
      juniorAnswer: textAt(data, vi, 'juniorAnswer'),
      articleId: str(data['articleId']).isEmpty ? null : str(data['articleId']),
      keywords: asStrings(data['keywords']),
      status: ContentStatus.parse(data['status']),
      order: intOr(data['order'], 0),
      publishedAt: data['publishedAt'] is Timestamp ? data['publishedAt'] as Timestamp : null,
      updatedAt: data['updatedAt'] is Timestamp ? data['updatedAt'] as Timestamp : null,
      updatedBy: data['updatedBy'] as String?,
      otherI18n: otherLanguages(data),
      passthrough: Map.of(data)..removeWhere((k, _) => _known.contains(k)),
    );
  }

  static Map<String, dynamic> toDoc(AnswerDraft a) => {
        ...a.passthrough,
        'question': a.question.enValue,
        'answer': a.answer.enValue,
        'juniorAnswer': a.juniorAnswer.enValue.isEmpty ? null : a.juniorAnswer.enValue,
        'articleId': a.articleId,
        'keywords': a.keywords,
        'searchTerms': a.searchTerms,
        'status': a.status.name,
        'order': a.order,
        'publishedAt': a.publishedAt,
        'updatedAt': a.updatedAt,
        'updatedBy': a.updatedBy,
        'i18n': ?i18nField({
          'question': a.question.vi,
          'answer': a.answer.vi,
          'juniorAnswer': a.juniorAnswer.vi,
        }, a.otherI18n),
      };
}

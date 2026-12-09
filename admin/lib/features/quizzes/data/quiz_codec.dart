import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/firestore/doc_codec.dart';
import '../../../core/model/content_status.dart';
import '../../../core/model/localized_text.dart';
import '../domain/quiz_draft.dart';

abstract final class QuizCodec {
  static const _known = {
    'title', 'description', 'categoryId', 'status', 'order', 'questions', 'packageId',
    'publishedAt', 'updatedAt', 'updatedBy', 'i18n',
  };

  static QuizDraft fromDoc(String id, Map<String, dynamic> data) {
    final vi = viOf(data);
    return QuizDraft(
      id: id,
      title: textAt(data, vi, 'title'),
      description: textAt(data, vi, 'description'),
      categoryId: str(data['categoryId']).isEmpty ? null : str(data['categoryId']),
      status: ContentStatus.parse(data['status']),
      order: intOr(data['order'], 0),
      questions: [
        for (final (e, v) in pairs(data['questions'], vi['questions']))
          QuestionDraft(
            prompt: textAt(e, v, 'prompt'),
            options: [
              for (final (i, o) in asStrings(e['options']).indexed)
                LocalizedText(
                  en: o,
                  vi: () {
                    final viOptions = asStrings(v['options']);
                    return i < viOptions.length ? viOptions[i] : '';
                  }(),
                ),
            ],
            correctIndex: intOr(e['correctIndex'], 0),
            explanation: textAt(e, v, 'explanation'),
            articleId: str(e['articleId']).isEmpty ? null : str(e['articleId']),
          ),
      ],
      packageId: str(data['packageId']).isEmpty ? null : str(data['packageId']),
      publishedAt: data['publishedAt'] is Timestamp ? data['publishedAt'] as Timestamp : null,
      updatedAt: data['updatedAt'] is Timestamp ? data['updatedAt'] as Timestamp : null,
      updatedBy: data['updatedBy'] as String?,
      otherI18n: otherLanguages(data),
      passthrough: Map.of(data)..removeWhere((k, _) => _known.contains(k)),
    );
  }

  static Map<String, dynamic> toDoc(QuizDraft q) => {
        ...q.passthrough,
        'title': q.title.enValue,
        'description': q.description.enValue,
        'categoryId': q.categoryId,
        'status': q.status.name,
        'order': q.order,
        'questions': [
          for (final qq in q.questions)
            {
              'prompt': qq.prompt.enValue,
              'options': [for (final o in qq.options) o.enValue],
              'correctIndex': qq.correctIndex.clamp(0, qq.options.isEmpty ? 0 : qq.options.length - 1),
              'explanation': qq.explanation.enValue,
              'articleId': ?qq.articleId,
            },
        ],
        'packageId': ?q.packageId,
        'publishedAt': q.publishedAt,
        'updatedAt': q.updatedAt,
        'updatedBy': q.updatedBy,
        'i18n': ?i18nField({
          'title': q.title.vi,
          'description': q.description.vi,
          'questions': [
            for (final qq in q.questions)
              {
                'prompt': qq.prompt.vi,
                if (qq.optionsTranslated) 'options': [for (final o in qq.options) o.viValue],
                'explanation': qq.explanation.vi,
              },
          ],
        }, q.otherI18n),
      };
}

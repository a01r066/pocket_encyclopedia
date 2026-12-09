import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/firestore/doc_codec.dart';
import '../domain/daily_entry.dart';

abstract final class DailyCodec {
  static DailyEntry fromDoc(String dateKey, Map<String, dynamic> data) {
    final vi = viOf(data);
    return DailyEntry(
      dateKey: dateKey,
      articleId: str(data['articleId']).isEmpty ? null : str(data['articleId']),
      hook: textAt(data, vi, 'hook'),
      quizId: str(data['quizId']).isEmpty ? null : str(data['quizId']),
      questionIndex: data['questionIndex'] is num ? (data['questionIndex'] as num).toInt() : null,
      updatedAt: data['updatedAt'] is Timestamp ? data['updatedAt'] as Timestamp : null,
      updatedBy: data['updatedBy'] as String?,
    );
  }

  static Map<String, dynamic> toDoc(DailyEntry e) => {
        'articleId': ?e.articleId,
        if (e.hook.enValue.isNotEmpty) 'hook': e.hook.enValue,
        'quizId': ?e.quizId,
        if (e.quizId != null) 'questionIndex': ?e.questionIndex,
        'updatedAt': e.updatedAt,
        'updatedBy': e.updatedBy,
        'i18n': ?i18nField({'hook': e.hook.vi}, const {}),
      };
}

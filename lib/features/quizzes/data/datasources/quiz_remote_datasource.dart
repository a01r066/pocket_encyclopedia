import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/firestore/converters.dart';
import '../../../../core/firestore/localized_json.dart';
import '../models/quiz_model.dart';

class QuizRemoteDataSource {
  QuizRemoteDataSource(this._db, {this.language = 'en'});

  final FirebaseFirestore _db;

  /// Content language: `i18n.<language>` is laid over the English fields
  /// (see [localizedJson]).
  final String language;

  CollectionReference<Map<String, dynamic>> get _quizzes =>
      _db.collection('quizzes');

  Future<List<QuizModel>> getQuizzes() async {
    final snap = await _quizzes
        .where('status', isEqualTo: 'published')
        .orderBy('order')
        .get();
    return [for (final d in snap.docs) QuizModel.fromJson(localizedJson(withId(d), language))];
  }

  Future<QuizModel> getQuiz(String id) async {
    final DocumentSnapshot<Map<String, dynamic>> doc;
    try {
      doc = await _quizzes.doc(id).get();
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') throw NotFoundException('quiz $id');
      rethrow;
    }
    if (!doc.exists) throw NotFoundException('quiz $id');
    final model = QuizModel.fromJson(localizedJson(withId(doc), language));
    if (model.status != 'published') throw NotFoundException('quiz $id');
    return model;
  }
}

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/providers/firebase_providers.dart';

/// What the reader thinks is wrong with an article.
enum FeedbackKind {
  mistake('mistake'),
  unclear('unclear'),
  picture('picture'),
  other('other');

  const FeedbackKind(this.wire);
  final String wire;
}

/// Sends "Report a problem" to `feedback/{auto}`. No account, device or
/// contact details are stored; the rules limit the shape and length. Staff
/// read reports in the admin portal's feedback inbox.
class FeedbackRemote {
  FeedbackRemote(this._db);
  final FirebaseFirestore _db;

  static const maxMessage = 500;

  Future<void> send({
    required String articleId,
    required String articleTitle,
    required FeedbackKind kind,
    required String language,
    String message = '',
  }) => _db.collection('feedback').add({
    'articleId': articleId,
    'articleTitle': articleTitle.length > 200 ? articleTitle.substring(0, 200) : articleTitle,
    'kind': kind.wire,
    'message': message.trim().length > maxMessage ? message.trim().substring(0, maxMessage) : message.trim(),
    'language': language,
    'status': 'new',
    'createdAt': FieldValue.serverTimestamp(),
  });
}

final feedbackRemoteProvider = Provider((ref) => FeedbackRemote(ref.watch(firestoreProvider)));

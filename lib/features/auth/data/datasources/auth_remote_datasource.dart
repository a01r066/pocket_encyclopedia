import 'package:firebase_auth/firebase_auth.dart';

/// Talks to Firebase Auth. Throws; the repository converts to `Failure`.
///
/// Accounts are for parents/adults (bookmarks sync across devices). Children
/// browse as guests, so the app collects no personal data from them.
class AuthRemoteDataSource {
  AuthRemoteDataSource(this._auth);

  final FirebaseAuth _auth;

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  Future<void> signIn(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email, password: password);

  Future<void> signUp(String email, String password) =>
      _auth.createUserWithEmailAndPassword(email: email, password: password);

  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email);

  Future<void> signOut() => _auth.signOut();
}

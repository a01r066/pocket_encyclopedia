import 'dart:async';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';

import 'exceptions.dart';
import 'failure.dart';

/// Called for failures we did not anticipate. bootstrap.dart points this at
/// Crashlytics; tests leave it null.
typedef UnexpectedErrorReporter = void Function(Object error, StackTrace st);

UnexpectedErrorReporter? unexpectedErrorReporter;

/// Converts any thrown object into a [Failure]. Pure apart from the optional
/// reporter, so repositories stay easy to test.
Failure mapToFailure(Object error, StackTrace stackTrace) {
  final failure = switch (error) {
    Failure() => error,
    FirebaseAuthException(:final code) => AuthFailure(_authReason(code), code),
    FirebaseException(:final code) => _firebaseFailure(code, error.message),
    NotFoundException(:final what) => NotFoundFailure(what),
    SocketException() || TimeoutException() => NetworkFailure(error.toString()),
    _ => UnknownFailure(error.toString()),
  };
  if (failure is UnknownFailure) {
    unexpectedErrorReporter?.call(error, stackTrace);
  }
  return failure;
}

Failure _firebaseFailure(String code, String? message) => switch (code) {
      'permission-denied' || 'unauthenticated' => PermissionFailure(message),
      'not-found' => NotFoundFailure(message),
      'unavailable' || 'deadline-exceeded' || 'network-request-failed' =>
        NetworkFailure(message),
      _ => UnknownFailure('$code: $message'),
    };

AuthFailureReason _authReason(String code) => switch (code) {
      'invalid-credential' ||
      'wrong-password' ||
      'user-not-found' ||
      'user-disabled' =>
        AuthFailureReason.invalidCredentials,
      'email-already-in-use' => AuthFailureReason.emailInUse,
      'weak-password' => AuthFailureReason.weakPassword,
      'invalid-email' => AuthFailureReason.invalidEmail,
      'too-many-requests' => AuthFailureReason.tooManyRequests,
      'requires-recent-login' => AuthFailureReason.requiresRecentLogin,
      _ => AuthFailureReason.unknown,
    };

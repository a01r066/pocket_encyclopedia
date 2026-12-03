import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_encyclopedia/core/error/exceptions.dart';
import 'package:pocket_encyclopedia/core/error/failure.dart';
import 'package:pocket_encyclopedia/core/error/failure_mapper.dart';

void main() {
  final st = StackTrace.empty;

  test('Firestore codes map to typed failures', () {
    expect(
      mapToFailure(FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied'), st),
      isA<PermissionFailure>(),
    );
    expect(
      mapToFailure(FirebaseException(plugin: 'cloud_firestore', code: 'unavailable'), st),
      isA<NetworkFailure>(),
    );
  });

  test('auth codes map to reasons', () {
    final f = mapToFailure(FirebaseAuthException(code: 'invalid-credential'), st);
    expect((f as AuthFailure).reason, AuthFailureReason.invalidCredentials);
  });

  test('NotFoundException -> NotFoundFailure; unknown errors are reported', () {
    Object? reported;
    unexpectedErrorReporter = (e, _) => reported = e;
    addTearDown(() => unexpectedErrorReporter = null);

    expect(mapToFailure(const NotFoundException('x'), st), isA<NotFoundFailure>());
    expect(reported, isNull);

    expect(mapToFailure(StateError('boom'), st), isA<UnknownFailure>());
    expect(reported, isA<StateError>());
  });
}

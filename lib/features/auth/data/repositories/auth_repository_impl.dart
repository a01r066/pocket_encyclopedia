import 'package:dartz/dartz.dart';

import '../../../../core/error/failure_mapper.dart';
import '../../../../core/typedefs/typedefs.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remote);

  final AuthRemoteDataSource _remote;

  @override
  Stream<AppUser?> watchUser() => _remote.authStateChanges().map(
        (user) => user == null
            ? null
            : AppUser(
                uid: user.uid,
                email: user.email,
                displayName: user.displayName,
              ),
      );

  @override
  ResultVoid signIn({required String email, required String password}) =>
      _guard(() => _remote.signIn(email.trim(), password));

  @override
  ResultVoid signUp({required String email, required String password}) =>
      _guard(() => _remote.signUp(email.trim(), password));

  @override
  ResultVoid sendPasswordReset(String email) =>
      _guard(() => _remote.sendPasswordReset(email.trim()));

  @override
  ResultVoid signOut() => _guard(_remote.signOut);

  ResultVoid _guard(Future<void> Function() body) async {
    try {
      await body();
      return const Right(unit);
    } catch (e, st) {
      return Left(mapToFailure(e, st));
    }
  }
}

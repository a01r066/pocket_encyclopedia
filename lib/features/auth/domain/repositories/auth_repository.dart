import '../../../../core/typedefs/typedefs.dart';
import '../entities/app_user.dart';

abstract interface class AuthRepository {
  Stream<AppUser?> watchUser();

  ResultVoid signIn({required String email, required String password});

  ResultVoid signUp({required String email, required String password});

  ResultVoid sendPasswordReset(String email);

  ResultVoid signOut();
}

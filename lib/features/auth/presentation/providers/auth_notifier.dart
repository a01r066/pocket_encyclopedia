import 'package:flutter_riverpod/legacy.dart';

import '../../../../core/session/before_sign_out_hooks.dart';
import '../../../../core/typedefs/typedefs.dart';
import '../../domain/repositories/auth_repository.dart';
import 'auth_state.dart';

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier(this._repository, this._beforeSignOut) : super(const AuthState());

  final AuthRepository _repository;
  final BeforeSignOutHooks _beforeSignOut;

  Future<bool> signIn(String email, String password) =>
      _submit(() => _repository.signIn(email: email, password: password));

  Future<bool> signUp(String email, String password) =>
      _submit(() => _repository.signUp(email: email, password: password));

  Future<bool> sendPasswordReset(String email) async {
    final ok = await _submit(() => _repository.sendPasswordReset(email));
    if (ok && mounted) state = state.copyWith(resetEmailSent: true);
    return ok;
  }

  Future<void> logout() async {
    await _beforeSignOut.runAll();
    await _submit(_repository.signOut);
  }

  void clearFailure() => state = state.copyWith(failure: null);

  Future<bool> _submit(ResultVoid Function() action) async {
    state = state.copyWith(isSubmitting: true, failure: null);
    final result = await action();
    if (!mounted) return result.isRight();
    state = result.fold(
      (failure) => state.copyWith(isSubmitting: false, failure: failure),
      (_) => state.copyWith(isSubmitting: false),
    );
    return result.isRight();
  }
}

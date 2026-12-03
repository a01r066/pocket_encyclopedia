import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/error/failure.dart';

part 'auth_state.freezed.dart';

@freezed
abstract class AuthState with _$AuthState {
  const factory AuthState({
    @Default(false) bool isSubmitting,
    @Default(false) bool resetEmailSent,
    Failure? failure,
  }) = _AuthState;
}

/// The only error type the presentation layer ever sees.
///
/// Repositories convert every exception into a [Failure] with `mapToFailure`.
/// Widgets show `failure.displayMessage(l10n)`, never raw exception text.
sealed class Failure implements Exception {
  const Failure([this.debugMessage]);

  /// Developer-facing detail for logs. Never shown to users.
  final String? debugMessage;

  @override
  String toString() => '$runtimeType(${debugMessage ?? ''})';
}

final class NetworkFailure extends Failure {
  const NetworkFailure([super.debugMessage]);
}

final class PermissionFailure extends Failure {
  const PermissionFailure([super.debugMessage]);
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure([super.debugMessage]);
}

enum AuthFailureReason {
  invalidCredentials,
  emailInUse,
  weakPassword,
  invalidEmail,
  tooManyRequests,
  requiresRecentLogin,
  unknown,
}

final class AuthFailure extends Failure {
  const AuthFailure(this.reason, [super.debugMessage]);
  final AuthFailureReason reason;
}

final class UnknownFailure extends Failure {
  const UnknownFailure([super.debugMessage]);
}

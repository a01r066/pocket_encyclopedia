import '../../l10n/gen/app_localizations.dart';
import 'failure.dart';

extension FailureMessage on Failure {
  /// Localized, user-safe message.
  String displayMessage(AppLocalizations l10n) => switch (this) {
        NetworkFailure() => l10n.errorNetwork,
        PermissionFailure() => l10n.errorPermission,
        NotFoundFailure() => l10n.errorNotFound,
        AuthFailure(:final reason) => switch (reason) {
            AuthFailureReason.invalidCredentials => l10n.errorAuthInvalid,
            AuthFailureReason.emailInUse => l10n.errorAuthEmailInUse,
            AuthFailureReason.weakPassword => l10n.errorAuthWeakPassword,
            AuthFailureReason.invalidEmail => l10n.errorAuthInvalidEmail,
            AuthFailureReason.tooManyRequests => l10n.errorAuthTooMany,
            AuthFailureReason.requiresRecentLogin ||
            AuthFailureReason.unknown =>
              l10n.errorGeneric,
          },
        UnknownFailure() => l10n.errorGeneric,
      };
}

/// For `AsyncValue.error` values, which are typed as [Object].
String errorMessageFor(Object error, AppLocalizations l10n) =>
    error is Failure ? error.displayMessage(l10n) : l10n.errorGeneric;

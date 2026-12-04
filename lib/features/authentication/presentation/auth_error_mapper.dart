import 'package:rent_management_app/features/authentication/data/auth_repository.dart';
import 'package:rent_management_app/l10n/app_localizations.dart';

String mapAuthErrorMessage(Object error, AppLocalizations l10n) {
  if (error is AuthException) {
    switch (error.code) {
      case AuthErrorCode.emailAlreadyExists:
        return l10n.errEmailExists;
      case AuthErrorCode.invalidCredentials:
        return l10n.errInvalidCredentials;
      case AuthErrorCode.ownerNotFound:
        return l10n.errOwnerNotFound;
      case AuthErrorCode.recoveryNotConfigured:
        return l10n.errRecoveryNotConfigured;
      case AuthErrorCode.invalidRecoveryAnswer:
        return l10n.errInvalidRecoveryAnswer;
      case AuthErrorCode.wrongCurrentPassword:
        return l10n.errWrongCurrentPassword;
    }
  }
  return error.toString();
}

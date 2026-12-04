import 'package:rent_management_app/features/payments/data/rent_payment_repository.dart';
import 'package:rent_management_app/l10n/app_localizations.dart';

String mapPaymentErrorMessage(Object error, AppLocalizations l10n) {
  if (error is PaymentException) {
    switch (error.code) {
      case PaymentErrorCode.invalidAmount:
        return l10n.valInvalidAmount;
      case PaymentErrorCode.tenancyNotFound:
      case PaymentErrorCode.paymentNotFound:
        return l10n.errOwnerNotFound;
      case PaymentErrorCode.noPendingRentToAllocate:
        return l10n.errNoPendingRent;
      case PaymentErrorCode.exceedsPendingRent:
        return l10n.errExceedsPendingRent;
      case PaymentErrorCode.cannotReverseReversal:
      case PaymentErrorCode.alreadyReversed:
        return l10n.errAlreadyReversed;
    }
  }
  return error.toString();
}

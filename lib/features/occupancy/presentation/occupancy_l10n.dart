import 'package:rent_management_app/core/constants/app_enums.dart';
import 'package:rent_management_app/features/occupancy/data/occupancy_repository.dart';
import 'package:rent_management_app/features/tenants/data/tenant_repository.dart';
import 'package:rent_management_app/features/tenants/presentation/tenant_l10n.dart';
import 'package:rent_management_app/l10n/app_localizations.dart';

String paymentMethodLabel(PaymentMethod method, AppLocalizations l10n) {
  switch (method) {
    case PaymentMethod.cash:
      return l10n.payMethodCash;
    case PaymentMethod.upi:
      return l10n.payMethodUpi;
    case PaymentMethod.bankTransfer:
      return l10n.payMethodBank;
    case PaymentMethod.other:
      return l10n.payMethodOther;
  }
}

String mapOccupancyErrorMessage(Object error, AppLocalizations l10n) {
  if (error is TenantException) {
    return mapTenantErrorMessage(error, l10n);
  }
  if (error is OccupancyException) {
    switch (error.code) {
      case OccupancyErrorCode.tenancyNotFound:
      case OccupancyErrorCode.roomNotFound:
        return l10n.errOwnerNotFound;
      case OccupancyErrorCode.sameRoomTransfer:
        return l10n.errSameRoomTransfer;
      case OccupancyErrorCode.roomUnderMaintenance:
        return l10n.errRoomMaintenance;
      case OccupancyErrorCode.roomCapacityFull:
        return l10n.errRoomFull;
      case OccupancyErrorCode.alreadyCheckedOut:
        return l10n.errAlreadyCheckedOut;
    }
  }
  return error.toString();
}

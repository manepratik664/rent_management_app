import 'package:material_ui/material_ui.dart';
import 'package:rent_management_app/core/constants/app_enums.dart';
import 'package:rent_management_app/core/theme/app_theme.dart';
import 'package:rent_management_app/features/tenants/data/tenant_repository.dart';
import 'package:rent_management_app/l10n/app_localizations.dart';

String idTypeLabel(IdType type, AppLocalizations l10n) {
  switch (type) {
    case IdType.aadhaar:
      return l10n.idTypeAadhaar;
    case IdType.panCard:
      return l10n.idTypePan;
    case IdType.voterId:
      return l10n.idTypeVoterId;
    case IdType.drivingLicence:
      return l10n.idTypeDrivingLicence;
    case IdType.passport:
      return l10n.idTypePassport;
    case IdType.other:
      return l10n.idTypeOther;
  }
}

String paymentStatusLabel(RentPaymentStatus status, AppLocalizations l10n) {
  switch (status) {
    case RentPaymentStatus.paid:
      return l10n.statusPaid;
    case RentPaymentStatus.unpaid:
      return l10n.statusUnpaid;
    case RentPaymentStatus.partial:
      return l10n.statusPartial;
    case RentPaymentStatus.overdue:
      return l10n.statusOverdue;
  }
}

Color paymentStatusColor(RentPaymentStatus status, ThemeData theme) {
  switch (status) {
    case RentPaymentStatus.paid:
      return AppTheme.successColor;
    case RentPaymentStatus.unpaid:
      return theme.colorScheme.secondary;
    case RentPaymentStatus.partial:
      return AppTheme.warningColor;
    case RentPaymentStatus.overdue:
      return AppTheme.dangerColor;
  }
}

String mapTenantErrorMessage(Object error, AppLocalizations l10n) {
  if (error is TenantException) {
    switch (error.code) {
      case TenantErrorCode.notFound:
        return l10n.errOwnerNotFound;
      case TenantErrorCode.roomNotFound:
        return l10n.errOwnerNotFound;
      case TenantErrorCode.roomUnderMaintenance:
        return l10n.errRoomMaintenance;
      case TenantErrorCode.roomCapacityFull:
        return l10n.errRoomFull;
      case TenantErrorCode.tenantAlreadyActiveInRoom:
        return l10n.errTenantAlreadyActive;
    }
  }
  return error.toString();
}

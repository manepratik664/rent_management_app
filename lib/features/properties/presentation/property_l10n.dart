import 'package:material_ui/material_ui.dart';
import 'package:rent_management_app/core/constants/app_enums.dart';
import 'package:rent_management_app/core/theme/app_theme.dart';
import 'package:rent_management_app/features/properties/data/property_repository.dart';
import 'package:rent_management_app/l10n/app_localizations.dart';

String propertyTypeLabel(PropertyType type, AppLocalizations l10n) {
  switch (type) {
    case PropertyType.residentialHouse:
      return l10n.propTypeHouse;
    case PropertyType.apartment:
      return l10n.propTypeApartment;
    case PropertyType.building:
      return l10n.propTypeBuilding;
    case PropertyType.pg:
      return l10n.propTypePg;
    case PropertyType.hostel:
      return l10n.propTypeHostel;
    case PropertyType.commercial:
      return l10n.propTypeCommercial;
    case PropertyType.individualRooms:
      return l10n.propTypeIndividualRooms;
    case PropertyType.other:
      return l10n.propTypeOther;
  }
}

String roomTypeLabel(RoomType type, AppLocalizations l10n) {
  switch (type) {
    case RoomType.singleOccupancy:
      return l10n.roomTypeSingle;
    case RoomType.doubleSharing:
      return l10n.roomTypeDouble;
    case RoomType.tripleSharing:
      return l10n.roomTypeTriple;
    case RoomType.multipleSharing:
      return l10n.roomTypeMultiple;
    case RoomType.familyRoom:
      return l10n.roomTypeFamily;
    case RoomType.commercialRoom:
      return l10n.roomTypeCommercial;
  }
}

String roomOccupancyLabel(
  RoomOccupancyStatus status,
  AppLocalizations l10n,
) {
  switch (status) {
    case RoomOccupancyStatus.vacant:
      return l10n.statusVacant;
    case RoomOccupancyStatus.partiallyOccupied:
      return l10n.statusPartiallyOccupied;
    case RoomOccupancyStatus.fullyOccupied:
      return l10n.statusFullyOccupied;
    case RoomOccupancyStatus.maintenance:
      return l10n.statusMaintenance;
  }
}

Color roomOccupancyColor(RoomOccupancyStatus status, ThemeData theme) {
  switch (status) {
    case RoomOccupancyStatus.vacant:
      return theme.colorScheme.primary;
    case RoomOccupancyStatus.partiallyOccupied:
      return AppTheme.warningColor;
    case RoomOccupancyStatus.fullyOccupied:
      return AppTheme.successColor;
    case RoomOccupancyStatus.maintenance:
      return AppTheme.dangerColor;
  }
}

String mapPropertyErrorMessage(Object error, AppLocalizations l10n) {
  if (error is PropertyException) {
    switch (error.code) {
      case PropertyErrorCode.notFound:
        return l10n.errOwnerNotFound;
      case PropertyErrorCode.cannotArchiveActiveTenants:
        return l10n.errPropActiveTenantsArchive;
      case PropertyErrorCode.cannotDeleteHasDependencies:
        return l10n.errCannotDeleteDependencies;
      case PropertyErrorCode.capacityBelowOccupancy:
        return l10n.errCapacityBelowOccupancy;
      case PropertyErrorCode.duplicateRoomNumber:
        return l10n.errDuplicateRoomNumber;
    }
  }
  return error.toString();
}

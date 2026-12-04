import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rent_management_app/core/constants/app_enums.dart';
import 'package:rent_management_app/database/local/database_providers.dart';
import 'package:rent_management_app/features/authentication/presentation/auth_provider.dart';
import 'package:rent_management_app/features/reports/data/reports_repository.dart';
import 'package:rent_management_app/l10n/app_localizations.dart';

final reportsRepositoryProvider = Provider<ReportsRepository>((ref) {
  return ReportsRepository(database: ref.watch(appDatabaseProvider));
});

class ReportSelectionState {
  const ReportSelectionState({
    required this.reportType,
    required this.filter,
  });

  final ReportType reportType;
  final ReportFilter filter;

  ReportSelectionState copyWith({
    ReportType? reportType,
    ReportFilter? filter,
  }) {
    return ReportSelectionState(
      reportType: reportType ?? this.reportType,
      filter: filter ?? this.filter,
    );
  }
}

class ReportSelectionNotifier extends Notifier<ReportSelectionState> {
  @override
  ReportSelectionState build() {
    final now = DateTime.now();
    return ReportSelectionState(
      reportType: ReportType.monthlyRentCollection,
      filter: ReportFilter(month: now.month, year: now.year),
    );
  }

  void setReportType(ReportType type) =>
      state = state.copyWith(reportType: type);

  void setProperty(String? propertyId) {
    state = state.copyWith(
      filter: propertyId == null
          ? state.filter.copyWith(clearProperty: true, clearRoom: true)
          : state.filter.copyWith(propertyId: propertyId, clearRoom: true),
    );
  }

  void setRoom(String? roomId) {
    state = state.copyWith(
      filter: roomId == null
          ? state.filter.copyWith(clearRoom: true)
          : state.filter.copyWith(roomId: roomId),
    );
  }

  void setTenant(String? tenantId) {
    state = state.copyWith(
      filter: tenantId == null
          ? state.filter.copyWith(clearTenant: true)
          : state.filter.copyWith(tenantId: tenantId),
    );
  }

  void setMonth(int? month) {
    state = state.copyWith(
      filter: month == null
          ? state.filter.copyWith(clearMonth: true)
          : state.filter.copyWith(month: month),
    );
  }

  void setYear(int? year) {
    state = state.copyWith(
      filter: year == null
          ? state.filter.copyWith(clearYear: true)
          : state.filter.copyWith(year: year),
    );
  }

  void setPaymentStatus(RentPaymentStatus? status) {
    state = state.copyWith(
      filter: status == null
          ? state.filter.copyWith(clearPaymentStatus: true)
          : state.filter.copyWith(paymentStatus: status),
    );
  }

  void setDateRange(int? startEpochMs, int? endEpochMs) {
    state = state.copyWith(
      filter: (startEpochMs == null || endEpochMs == null)
          ? state.filter.copyWith(clearStartDate: true, clearEndDate: true)
          : state.filter.copyWith(
              startDateEpochMs: startEpochMs,
              endDateEpochMs: endEpochMs,
            ),
    );
  }
}

final reportSelectionProvider =
    NotifierProvider<ReportSelectionNotifier, ReportSelectionState>(
  ReportSelectionNotifier.new,
);

final activeReportDataProvider = FutureProvider<ReportTableData?>((ref) {
  final ownerId = ref.watch(currentOwnerIdProvider);
  if (ownerId == null) return null;
  final sel = ref.watch(reportSelectionProvider);
  return ref.watch(reportsRepositoryProvider).generateReport(
        ownerId: ownerId,
        type: sel.reportType,
        filter: sel.filter,
      );
});

String reportTypeLabel(ReportType type, AppLocalizations l10n) {
  switch (type) {
    case ReportType.monthlyRentCollection:
      return l10n.repMonthlyRent;
    case ReportType.yearlyRentCollection:
      return l10n.repYearlyRent;
    case ReportType.paidRent:
      return l10n.repPaidRent;
    case ReportType.unpaidRent:
      return l10n.repUnpaidRent;
    case ReportType.partialPayment:
      return l10n.repPartialPayment;
    case ReportType.overdueRent:
      return l10n.repOverdueRent;
    case ReportType.tenantWiseRent:
      return l10n.repTenantWise;
    case ReportType.propertyWiseCollection:
      return l10n.repPropertyWise;
    case ReportType.roomWiseCollection:
      return l10n.repRoomWise;
    case ReportType.outstandingBalance:
      return l10n.repOutstanding;
    case ReportType.securityDeposit:
      return l10n.repDeposit;
    case ReportType.expense:
      return l10n.repExpense;
    case ReportType.checkIn:
      return l10n.repCheckIn;
    case ReportType.checkOut:
      return l10n.repCheckOut;
    case ReportType.tenantHistory:
      return l10n.repTenantHistory;
    case ReportType.finalSettlement:
      return l10n.repFinalSettlement;
  }
}

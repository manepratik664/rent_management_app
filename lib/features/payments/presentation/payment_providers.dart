import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rent_management_app/core/constants/app_enums.dart';
import 'package:rent_management_app/database/local/database_providers.dart';
import 'package:rent_management_app/features/authentication/presentation/auth_provider.dart';
import 'package:rent_management_app/features/deposits/data/deposit_repository.dart';
import 'package:rent_management_app/features/payments/data/rent_payment_repository.dart';
import 'package:rent_management_app/models/deposit_model.dart';

final rentPaymentRepositoryProvider = Provider<RentPaymentRepository>((ref) {
  return RentPaymentRepository(database: ref.watch(appDatabaseProvider));
});

final depositRepositoryProvider = Provider<DepositRepository>((ref) {
  return DepositRepository(database: ref.watch(appDatabaseProvider));
});

class PaymentPeriodFilter {
  const PaymentPeriodFilter({
    required this.month,
    required this.year,
    this.propertyId,
    this.statusFilter,
  });

  final int month;
  final int year;
  final String? propertyId;
  final RentPaymentStatus? statusFilter;

  PaymentPeriodFilter copyWith({
    int? month,
    int? year,
    String? propertyId,
    bool clearProperty = false,
    RentPaymentStatus? statusFilter,
    bool clearStatus = false,
  }) {
    return PaymentPeriodFilter(
      month: month ?? this.month,
      year: year ?? this.year,
      propertyId: clearProperty ? null : (propertyId ?? this.propertyId),
      statusFilter: clearStatus ? null : (statusFilter ?? this.statusFilter),
    );
  }
}

class PaymentFilterNotifier extends Notifier<PaymentPeriodFilter> {
  @override
  PaymentPeriodFilter build() {
    final now = DateTime.now();
    return PaymentPeriodFilter(month: now.month, year: now.year);
  }

  void setMonthYear(int month, int year) =>
      state = state.copyWith(month: month, year: year);

  void setProperty(String? propertyId) => state = propertyId == null
      ? state.copyWith(clearProperty: true)
      : state.copyWith(propertyId: propertyId);

  void setStatus(RentPaymentStatus? status) => state = status == null
      ? state.copyWith(clearStatus: true)
      : state.copyWith(statusFilter: status);
}

final paymentFilterProvider =
    NotifierProvider<PaymentFilterNotifier, PaymentPeriodFilter>(
  PaymentFilterNotifier.new,
);

final periodRentSummaryProvider = FutureProvider<PeriodRentSummary>((ref) {
  final ownerId = ref.watch(currentOwnerIdProvider);
  if (ownerId == null) {
    return const PeriodRentSummary(
      currentMonthExpectedPaise: 0,
      currentMonthCollectedPaise: 0,
      currentMonthPendingPaise: 0,
      previousOutstandingPaise: 0,
    );
  }
  final filter = ref.watch(paymentFilterProvider);
  return ref.watch(rentPaymentRepositoryProvider).getPeriodSummary(
        ownerId: ownerId,
        billingMonth: filter.month,
        billingYear: filter.year,
        propertyId: filter.propertyId,
      );
});

final rentRecordsProvider = FutureProvider<List<RentRecordSummary>>((ref) {
  final ownerId = ref.watch(currentOwnerIdProvider);
  if (ownerId == null) return const <RentRecordSummary>[];
  final filter = ref.watch(paymentFilterProvider);
  return ref.watch(rentPaymentRepositoryProvider).listRentRecords(
        ownerId: ownerId,
        billingMonth: filter.month,
        billingYear: filter.year,
        propertyId: filter.propertyId,
        statusFilter: filter.statusFilter,
      );
});

final tenancyRentRecordsProvider =
    FutureProvider.family<List<RentRecordSummary>, String>((ref, tenancyId) {
  final ownerId = ref.watch(currentOwnerIdProvider);
  if (ownerId == null) return const <RentRecordSummary>[];
  return ref.watch(rentPaymentRepositoryProvider).listRentRecords(
        ownerId: ownerId,
        tenancyId: tenancyId,
      );
});

final paymentsListProvider = FutureProvider<List<PaymentListItem>>((ref) {
  final ownerId = ref.watch(currentOwnerIdProvider);
  if (ownerId == null) return const <PaymentListItem>[];
  final filter = ref.watch(paymentFilterProvider);
  return ref.watch(rentPaymentRepositoryProvider).listPayments(
        ownerId: ownerId,
        propertyId: filter.propertyId,
      );
});

final depositsListProvider = FutureProvider<List<DepositSummary>>((ref) {
  final ownerId = ref.watch(currentOwnerIdProvider);
  if (ownerId == null) return const <DepositSummary>[];
  return ref.watch(depositRepositoryProvider).listDeposits(ownerId: ownerId);
});

final depositTransactionsProvider =
    FutureProvider.family<List<DepositTransactionModel>, String>(
        (ref, depositId) {
  final ownerId = ref.watch(currentOwnerIdProvider);
  if (ownerId == null) return const <DepositTransactionModel>[];
  return ref.watch(depositRepositoryProvider).listTransactions(
        ownerId: ownerId,
        depositId: depositId,
      );
});

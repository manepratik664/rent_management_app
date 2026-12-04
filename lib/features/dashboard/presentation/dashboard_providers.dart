import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rent_management_app/database/local/database_providers.dart';
import 'package:rent_management_app/features/authentication/presentation/auth_provider.dart';
import 'package:rent_management_app/features/dashboard/data/dashboard_repository.dart';
import 'package:rent_management_app/features/payments/presentation/payment_providers.dart';

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return DashboardRepository(
    database: ref.watch(appDatabaseProvider),
    rentPaymentRepository: ref.watch(rentPaymentRepositoryProvider),
  );
});

class DashboardFilterState {
  const DashboardFilterState({
    required this.month,
    required this.year,
    this.propertyId,
  });

  final int month;
  final int year;
  final String? propertyId;

  DashboardFilterState copyWith({
    int? month,
    int? year,
    String? propertyId,
    bool clearProperty = false,
  }) {
    return DashboardFilterState(
      month: month ?? this.month,
      year: year ?? this.year,
      propertyId: clearProperty ? null : (propertyId ?? this.propertyId),
    );
  }
}

class DashboardFilterNotifier extends Notifier<DashboardFilterState> {
  @override
  DashboardFilterState build() {
    final now = DateTime.now();
    return DashboardFilterState(month: now.month, year: now.year);
  }

  void setMonthYear(int month, int year) =>
      state = state.copyWith(month: month, year: year);

  void setProperty(String? propertyId) => state = propertyId == null
      ? state.copyWith(clearProperty: true)
      : state.copyWith(propertyId: propertyId);
}

final dashboardFilterProvider =
    NotifierProvider<DashboardFilterNotifier, DashboardFilterState>(
  DashboardFilterNotifier.new,
);

final dashboardSnapshotProvider = FutureProvider<DashboardSnapshot?>((ref) {
  final ownerId = ref.watch(currentOwnerIdProvider);
  if (ownerId == null) return null;
  final filter = ref.watch(dashboardFilterProvider);
  return ref.watch(dashboardRepositoryProvider).loadSnapshot(
        ownerId: ownerId,
        month: filter.month,
        year: filter.year,
        propertyId: filter.propertyId,
      );
});

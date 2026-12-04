import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rent_management_app/database/local/database_providers.dart';
import 'package:rent_management_app/features/authentication/presentation/auth_provider.dart';
import 'package:rent_management_app/features/occupancy/data/occupancy_repository.dart';
import 'package:rent_management_app/models/tenant_model.dart';

final occupancyRepositoryProvider = Provider<OccupancyRepository>((ref) {
  return OccupancyRepository(database: ref.watch(appDatabaseProvider));
});

final checkInEligibleTenantsProvider = FutureProvider<List<TenantModel>>((ref) {
  final ownerId = ref.watch(currentOwnerIdProvider);
  if (ownerId == null) return const <TenantModel>[];
  return ref
      .watch(occupancyRepositoryProvider)
      .listCheckInEligibleTenants(ownerId: ownerId);
});

final activeTenanciesProvider =
    FutureProvider<List<ActiveTenancySummary>>((ref) {
  final ownerId = ref.watch(currentOwnerIdProvider);
  if (ownerId == null) return const <ActiveTenancySummary>[];
  return ref
      .watch(occupancyRepositoryProvider)
      .listActiveTenancies(ownerId: ownerId);
});

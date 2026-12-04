import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rent_management_app/database/local/database_providers.dart';
import 'package:rent_management_app/features/authentication/presentation/auth_provider.dart';
import 'package:rent_management_app/features/tenants/data/tenant_repository.dart';
import 'package:rent_management_app/services/tenant_photo_service.dart';

final tenantPhotoServiceProvider = Provider<TenantPhotoService>((ref) {
  return TenantPhotoService();
});

final tenantRepositoryProvider = Provider<TenantRepository>((ref) {
  return TenantRepository(
    database: ref.watch(appDatabaseProvider),
    cryptoService: ref.watch(cryptoServiceProvider),
  );
});

class TenantFilterState {
  const TenantFilterState({
    this.searchQuery = '',
    this.propertyId,
    this.roomId,
    this.activeOnly,
  });

  final String searchQuery;
  final String? propertyId;
  final String? roomId;
  final bool? activeOnly;

  TenantFilterState copyWith({
    String? searchQuery,
    String? propertyId,
    bool clearProperty = false,
    String? roomId,
    bool clearRoom = false,
    bool? activeOnly,
    bool clearActiveOnly = false,
  }) {
    return TenantFilterState(
      searchQuery: searchQuery ?? this.searchQuery,
      propertyId: clearProperty ? null : (propertyId ?? this.propertyId),
      roomId: clearRoom ? null : (roomId ?? this.roomId),
      activeOnly: clearActiveOnly ? null : (activeOnly ?? this.activeOnly),
    );
  }
}

class TenantFilterNotifier extends Notifier<TenantFilterState> {
  @override
  TenantFilterState build() => const TenantFilterState();

  void setSearch(String query) => state = state.copyWith(searchQuery: query);

  void setActiveOnly(bool? activeOnly) {
    state = activeOnly == null
        ? state.copyWith(clearActiveOnly: true)
        : state.copyWith(activeOnly: activeOnly);
  }

  void setProperty(String? propertyId) {
    state = propertyId == null
        ? state.copyWith(clearProperty: true, clearRoom: true)
        : state.copyWith(propertyId: propertyId, clearRoom: true);
  }

  void setRoom(String? roomId) {
    state = roomId == null
        ? state.copyWith(clearRoom: true)
        : state.copyWith(roomId: roomId);
  }
}

final tenantFilterProvider =
    NotifierProvider<TenantFilterNotifier, TenantFilterState>(
  TenantFilterNotifier.new,
);

final tenantsListProvider = FutureProvider<List<TenantListItem>>((ref) {
  final ownerId = ref.watch(currentOwnerIdProvider);
  if (ownerId == null) return const <TenantListItem>[];
  final filter = ref.watch(tenantFilterProvider);
  return ref.watch(tenantRepositoryProvider).listTenants(
        ownerId: ownerId,
        searchQuery: filter.searchQuery,
        propertyId: filter.propertyId,
        roomId: filter.roomId,
        activeOnly: filter.activeOnly,
      );
});

final tenantDetailProvider =
    FutureProvider.family<TenantDetailData?, String>((ref, tenantId) {
  final ownerId = ref.watch(currentOwnerIdProvider);
  if (ownerId == null) return null;
  return ref.watch(tenantRepositoryProvider).getTenantDetail(
        ownerId: ownerId,
        tenantId: tenantId,
      );
});

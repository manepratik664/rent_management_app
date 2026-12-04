import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rent_management_app/database/local/database_providers.dart';
import 'package:rent_management_app/features/authentication/presentation/auth_provider.dart';
import 'package:rent_management_app/features/properties/data/property_repository.dart';
import 'package:rent_management_app/models/building_model.dart';
import 'package:rent_management_app/models/floor_model.dart';
import 'package:rent_management_app/models/room_model.dart';

final propertyRepositoryProvider = Provider<PropertyRepository>((ref) {
  return PropertyRepository(database: ref.watch(appDatabaseProvider));
});

/// Controls whether archived properties are displayed in the list.
class ShowArchivedPropertiesNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setShowArchived(bool value) => state = value;
}

final showArchivedPropertiesProvider =
    NotifierProvider<ShowArchivedPropertiesNotifier, bool>(
  ShowArchivedPropertiesNotifier.new,
);

/// Owner-isolated list of properties with live building/floor/room/occupancy stats.
final propertySummariesProvider = FutureProvider<List<PropertySummary>>((ref) {
  final ownerId = ref.watch(currentOwnerIdProvider);
  if (ownerId == null) return const <PropertySummary>[];
  final includeArchived = ref.watch(showArchivedPropertiesProvider);
  return ref.watch(propertyRepositoryProvider).listPropertySummaries(
        ownerId: ownerId,
        includeArchived: includeArchived,
      );
});

final propertyBuildingsProvider =
    FutureProvider.family<List<BuildingModel>, String>((ref, propertyId) {
  final ownerId = ref.watch(currentOwnerIdProvider);
  if (ownerId == null) return const <BuildingModel>[];
  return ref.watch(propertyRepositoryProvider).listBuildings(
        ownerId: ownerId,
        propertyId: propertyId,
      );
});

final propertyFloorsProvider =
    FutureProvider.family<List<FloorModel>, String>((ref, propertyId) {
  final ownerId = ref.watch(currentOwnerIdProvider);
  if (ownerId == null) return const <FloorModel>[];
  return ref.watch(propertyRepositoryProvider).listFloors(
        ownerId: ownerId,
        propertyId: propertyId,
      );
});

final propertyRoomsProvider =
    FutureProvider.family<List<RoomModel>, String>((ref, propertyId) {
  final ownerId = ref.watch(currentOwnerIdProvider);
  if (ownerId == null) return const <RoomModel>[];
  return ref.watch(propertyRepositoryProvider).listRooms(
        ownerId: ownerId,
        propertyId: propertyId,
      );
});

final allOwnerRoomsProvider = FutureProvider<List<RoomModel>>((ref) {
  final ownerId = ref.watch(currentOwnerIdProvider);
  if (ownerId == null) return const <RoomModel>[];
  return ref.watch(propertyRepositoryProvider).listRooms(ownerId: ownerId);
});

final roomDetailProvider =
    FutureProvider.family<RoomModel?, String>((ref, roomId) {
  final ownerId = ref.watch(currentOwnerIdProvider);
  if (ownerId == null) return null;
  return ref.watch(propertyRepositoryProvider).getRoomById(
        ownerId: ownerId,
        roomId: roomId,
      );
});

final roomOccupantsProvider =
    FutureProvider.family<List<RoomOccupantSummary>, String>((ref, roomId) {
  final ownerId = ref.watch(currentOwnerIdProvider);
  if (ownerId == null) return const <RoomOccupantSummary>[];
  return ref.watch(propertyRepositoryProvider).listActiveTenantsInRoom(
        ownerId: ownerId,
        roomId: roomId,
      );
});

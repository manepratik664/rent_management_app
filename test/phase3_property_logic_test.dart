import 'package:rent_management_app/core/constants/app_enums.dart';
import 'package:rent_management_app/models/building_model.dart';
import 'package:rent_management_app/models/floor_model.dart';
import 'package:rent_management_app/models/property_model.dart';
import 'package:rent_management_app/models/room_model.dart';
import 'package:test/test.dart';

void main() {
  group('RoomModel Occupancy & Capacity Logic', () {
    const now = 1700000000000;
    RoomModel makeRoom({
      int maxCapacity = 3,
      int occupied = 0,
      String manualStatus = 'normal',
    }) {
      return RoomModel(
        roomId: 'room-1',
        propertyId: 'prop-1',
        floorId: 'floor-1',
        ownerId: 'owner-1',
        roomNumber: '101',
        roomType: RoomType.tripleSharing,
        maxCapacity: maxCapacity,
        defaultRentPaise: 300000,
        defaultDepositPaise: 600000,
        manualStatus: manualStatus,
        createdAt: now,
        updatedAt: now,
        activeOccupancyCount: occupied,
      );
    }

    test('computes vacant, partiallyOccupied, fullyOccupied, and maintenance', () {
      final vacant = makeRoom(maxCapacity: 3, occupied: 0);
      expect(vacant.occupancyStatus, RoomOccupancyStatus.vacant);
      expect(vacant.availableCapacity, 3);
      expect(vacant.canAcceptOccupant, isTrue);

      final partial = makeRoom(maxCapacity: 3, occupied: 2);
      expect(partial.occupancyStatus, RoomOccupancyStatus.partiallyOccupied);
      expect(partial.availableCapacity, 1);
      expect(partial.canAcceptOccupant, isTrue);

      final full = makeRoom(maxCapacity: 3, occupied: 3);
      expect(full.occupancyStatus, RoomOccupancyStatus.fullyOccupied);
      expect(full.availableCapacity, 0);
      expect(full.canAcceptOccupant, isFalse);

      final maint = makeRoom(
        maxCapacity: 3,
        occupied: 1,
        manualStatus: 'maintenance',
      );
      expect(maint.occupancyStatus, RoomOccupancyStatus.maintenance);
      expect(maint.canAcceptOccupant, isFalse);
    });
  });

  group('Property Hierarchy Model Serialization', () {
    const now = 1700000000000;

    test('PropertyModel, BuildingModel, FloorModel, RoomModel round-trip cleanly', () {
      const prop = PropertyModel(
        propertyId: 'p1',
        ownerId: 'o1',
        name: 'Sai Krupa PG',
        propertyType: PropertyType.pg,
        address: '12 MG Road',
        city: 'Pune',
        state: 'Maharashtra',
        pinCode: '411001',
        buildingsCount: 2,
        floorsCount: 3,
        createdAt: now,
        updatedAt: now,
      );
      final propDecoded = PropertyModel.fromMap(prop.toMap());
      expect(propDecoded.name, 'Sai Krupa PG');
      expect(propDecoded.propertyType, PropertyType.pg);
      expect(propDecoded.isArchived, isFalse);

      const building = BuildingModel(
        buildingId: 'b1',
        propertyId: 'p1',
        ownerId: 'o1',
        name: 'Wing A',
        totalFloors: 3,
        createdAt: now,
        updatedAt: now,
      );
      expect(BuildingModel.fromMap(building.toMap()).name, 'Wing A');

      const floor = FloorModel(
        floorId: 'f1',
        propertyId: 'p1',
        buildingId: 'b1',
        ownerId: 'o1',
        floorName: 'First Floor',
        floorNumber: 1,
        createdAt: now,
        updatedAt: now,
      );
      expect(FloorModel.fromMap(floor.toMap()).floorNumber, 1);

      const room = RoomModel(
        roomId: 'r1',
        propertyId: 'p1',
        floorId: 'f1',
        ownerId: 'o1',
        roomNumber: '101',
        roomType: RoomType.tripleSharing,
        maxCapacity: 3,
        defaultRentPaise: 300000,
        createdAt: now,
        updatedAt: now,
      );
      final roomDecoded = RoomModel.fromMap(room.toMap());
      expect(roomDecoded.roomNumber, '101');
      expect(roomDecoded.defaultRentPaise, 300000);
      expect(roomDecoded.roomType, RoomType.tripleSharing);
    });
  });
}

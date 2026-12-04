import 'package:rent_management_app/core/constants/app_enums.dart';
import 'package:rent_management_app/database/local/app_database.dart';
import 'package:rent_management_app/models/building_model.dart';
import 'package:rent_management_app/models/floor_model.dart';
import 'package:rent_management_app/models/property_model.dart';
import 'package:rent_management_app/models/room_model.dart';
import 'package:sqflite_common/sqlite_api.dart';
import 'package:uuid/uuid.dart';

enum PropertyErrorCode {
  notFound,
  cannotArchiveActiveTenants,
  cannotDeleteHasDependencies,
  capacityBelowOccupancy,
  duplicateRoomNumber,
}

class PropertyException implements Exception {
  const PropertyException(this.code);
  final PropertyErrorCode code;

  @override
  String toString() => 'PropertyException($code)';
}

/// Property paired with live aggregate room and occupancy counts.
class PropertySummary {
  const PropertySummary({
    required this.property,
    required this.actualBuildingsCount,
    required this.actualFloorsCount,
    required this.totalRooms,
    required this.totalCapacity,
    required this.occupiedSlots,
    required this.occupiedRooms,
    required this.vacantRooms,
  });

  final PropertyModel property;
  final int actualBuildingsCount;
  final int actualFloorsCount;
  final int totalRooms;
  final int totalCapacity;
  final int occupiedSlots;
  final int occupiedRooms;
  final int vacantRooms;
}

/// Lightweight active occupant view for a room's allocation list.
class RoomOccupantSummary {
  const RoomOccupantSummary({
    required this.tenancyId,
    required this.tenantId,
    required this.fullName,
    required this.mobileNumber,
    required this.rentPaise,
    required this.startDate,
  });

  final String tenancyId;
  final String tenantId;
  final String fullName;
  final String mobileNumber;
  final int rentPaise;
  final int startDate;
}

/// Owner-isolated repository for properties, buildings, floors, and rooms.
class PropertyRepository {
  PropertyRepository({required this.database});

  final AppDatabase database;
  static const Uuid _uuid = Uuid();

  Future<List<PropertySummary>> listPropertySummaries({
    required String ownerId,
    bool includeArchived = false,
  }) async {
    final db = await database.database;
    final whereClause = includeArchived
        ? 'p.owner_id = ?'
        : "p.owner_id = ? AND p.status = 'active'";
    final rows = await db.rawQuery('''
      SELECT
        p.*,
        (SELECT COUNT(*) FROM buildings b WHERE b.property_id = p.property_id AND b.owner_id = p.owner_id AND b.archived_at IS NULL) AS actual_buildings_count,
        (SELECT COUNT(*) FROM floors f WHERE f.property_id = p.property_id AND f.owner_id = p.owner_id AND f.archived_at IS NULL) AS actual_floors_count,
        (SELECT COUNT(*) FROM rooms r WHERE r.property_id = p.property_id AND r.owner_id = p.owner_id AND r.archived_at IS NULL) AS total_rooms,
        (SELECT COALESCE(SUM(r.max_capacity), 0) FROM rooms r WHERE r.property_id = p.property_id AND r.owner_id = p.owner_id AND r.archived_at IS NULL) AS total_capacity,
        (SELECT COUNT(*) FROM room_allocations ra WHERE ra.property_id = p.property_id AND ra.owner_id = p.owner_id AND ra.is_active = 1) AS occupied_slots,
        (SELECT COUNT(DISTINCT ra.room_id) FROM room_allocations ra WHERE ra.property_id = p.property_id AND ra.owner_id = p.owner_id AND ra.is_active = 1) AS occupied_rooms
      FROM properties p
      WHERE $whereClause
      ORDER BY p.created_at DESC
    ''', <Object?>[ownerId]);

    return rows.map((row) {
      final totalRooms = (row['total_rooms'] as int?) ?? 0;
      final occupiedRooms = (row['occupied_rooms'] as int?) ?? 0;
      return PropertySummary(
        property: PropertyModel.fromMap(row),
        actualBuildingsCount: (row['actual_buildings_count'] as int?) ?? 0,
        actualFloorsCount: (row['actual_floors_count'] as int?) ?? 0,
        totalRooms: totalRooms,
        totalCapacity: (row['total_capacity'] as int?) ?? 0,
        occupiedSlots: (row['occupied_slots'] as int?) ?? 0,
        occupiedRooms: occupiedRooms,
        vacantRooms: (totalRooms - occupiedRooms).clamp(0, totalRooms),
      );
    }).toList();
  }

  Future<PropertyModel?> getPropertyById({
    required String ownerId,
    required String propertyId,
  }) async {
    final db = await database.database;
    final rows = await db.query(
      'properties',
      where: 'owner_id = ? AND property_id = ?',
      whereArgs: <Object?>[ownerId, propertyId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return PropertyModel.fromMap(rows.first);
  }

  Future<PropertyModel> createProperty({
    required String ownerId,
    required String name,
    required PropertyType propertyType,
    required String address,
    required String city,
    required String state,
    required String pinCode,
    String? description,
    int buildingsCount = 1,
    int floorsCount = 1,
    String? contactDetails,
    bool autoCreateDefaultFloor = true,
    String defaultFloorName = 'Ground Floor',
  }) async {
    final db = await database.database;
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    final property = PropertyModel(
      propertyId: _uuid.v4(),
      ownerId: ownerId,
      name: name.trim(),
      propertyType: propertyType,
      address: address.trim(),
      city: city.trim(),
      state: state.trim(),
      pinCode: pinCode.trim(),
      description: _nullIfBlank(description),
      buildingsCount: buildingsCount < 1 ? 1 : buildingsCount,
      floorsCount: floorsCount < 1 ? 1 : floorsCount,
      contactDetails: _nullIfBlank(contactDetails),
      createdAt: now,
      updatedAt: now,
    );

    await db.transaction((txn) async {
      await txn.insert('properties', property.toMap());
      await AppDatabase.enqueueSync(
        txn,
        ownerId: ownerId,
        entityType: 'property',
        entityId: property.propertyId,
        operation: 'upsert',
        payload: property.toMap(),
      );

      if (autoCreateDefaultFloor) {
        final floor = FloorModel(
          floorId: _uuid.v4(),
          propertyId: property.propertyId,
          ownerId: ownerId,
          floorName: defaultFloorName,
          floorNumber: 0,
          createdAt: now,
          updatedAt: now,
        );
        await txn.insert('floors', floor.toMap());
        await AppDatabase.enqueueSync(
          txn,
          ownerId: ownerId,
          entityType: 'floor',
          entityId: floor.floorId,
          operation: 'upsert',
          payload: floor.toMap(),
        );
      }
    });

    return property;
  }

  Future<PropertyModel> updateProperty({
    required String ownerId,
    required PropertyModel updated,
  }) async {
    final db = await database.database;
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    final model = updated.copyWith(updatedAt: now);

    await db.transaction((txn) async {
      final count = await txn.update(
        'properties',
        model.toMap(),
        where: 'owner_id = ? AND property_id = ?',
        whereArgs: <Object?>[ownerId, model.propertyId],
      );
      if (count == 0) {
        throw const PropertyException(PropertyErrorCode.notFound);
      }
      await AppDatabase.enqueueSync(
        txn,
        ownerId: ownerId,
        entityType: 'property',
        entityId: model.propertyId,
        operation: 'upsert',
        payload: model.toMap(),
      );
    });
    return model;
  }

  Future<void> archiveProperty({
    required String ownerId,
    required String propertyId,
  }) async {
    final db = await database.database;
    final activeRows = await db.rawQuery(
      'SELECT COUNT(*) AS cnt FROM room_allocations WHERE owner_id = ? AND property_id = ? AND is_active = 1',
      <Object?>[ownerId, propertyId],
    );
    final activeCount = (activeRows.first['cnt'] as int?) ?? 0;
    if (activeCount > 0) {
      throw const PropertyException(PropertyErrorCode.cannotArchiveActiveTenants);
    }

    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    await db.transaction((txn) async {
      final count = await txn.update(
        'properties',
        <String, Object?>{
          'status': 'archived',
          'archived_at': now,
          'updated_at': now,
        },
        where: 'owner_id = ? AND property_id = ?',
        whereArgs: <Object?>[ownerId, propertyId],
      );
      if (count == 0) {
        throw const PropertyException(PropertyErrorCode.notFound);
      }
      await AppDatabase.enqueueSync(
        txn,
        ownerId: ownerId,
        entityType: 'property',
        entityId: propertyId,
        operation: 'archive',
        payload: <String, Object?>{'property_id': propertyId, 'archived_at': now},
      );
    });
  }

  Future<void> unarchiveProperty({
    required String ownerId,
    required String propertyId,
  }) async {
    final db = await database.database;
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    await db.transaction((txn) async {
      final count = await txn.update(
        'properties',
        <String, Object?>{
          'status': 'active',
          'archived_at': null,
          'updated_at': now,
        },
        where: 'owner_id = ? AND property_id = ?',
        whereArgs: <Object?>[ownerId, propertyId],
      );
      if (count == 0) {
        throw const PropertyException(PropertyErrorCode.notFound);
      }
      await AppDatabase.enqueueSync(
        txn,
        ownerId: ownerId,
        entityType: 'property',
        entityId: propertyId,
        operation: 'upsert',
        payload: <String, Object?>{'property_id': propertyId, 'status': 'active'},
      );
    });
  }

  /// Permanently deletes a property ONLY if no rooms, tenancies, or financial records depend on it.
  Future<void> deletePropertySafely({
    required String ownerId,
    required String propertyId,
  }) async {
    final db = await database.database;
    final checks = await Future.wait<int>(<Future<int>>[
      _countForProperty(db, 'rooms', ownerId, propertyId),
      _countForProperty(db, 'tenancies', ownerId, propertyId),
      _countForProperty(db, 'expenses', ownerId, propertyId),
      _countForProperty(db, 'payments', ownerId, propertyId),
      _countForProperty(db, 'deposits', ownerId, propertyId),
    ]);
    if (checks.any((c) => c > 0)) {
      throw const PropertyException(
        PropertyErrorCode.cannotDeleteHasDependencies,
      );
    }

    await db.transaction((txn) async {
      await txn.delete(
        'floors',
        where: 'owner_id = ? AND property_id = ?',
        whereArgs: <Object?>[ownerId, propertyId],
      );
      await txn.delete(
        'buildings',
        where: 'owner_id = ? AND property_id = ?',
        whereArgs: <Object?>[ownerId, propertyId],
      );
      final deleted = await txn.delete(
        'properties',
        where: 'owner_id = ? AND property_id = ?',
        whereArgs: <Object?>[ownerId, propertyId],
      );
      if (deleted == 0) {
        throw const PropertyException(PropertyErrorCode.notFound);
      }
    });
  }

  // ---- Buildings ----

  Future<List<BuildingModel>> listBuildings({
    required String ownerId,
    required String propertyId,
  }) async {
    final db = await database.database;
    final rows = await db.query(
      'buildings',
      where: 'owner_id = ? AND property_id = ? AND archived_at IS NULL',
      whereArgs: <Object?>[ownerId, propertyId],
      orderBy: 'created_at ASC',
    );
    return rows.map(BuildingModel.fromMap).toList();
  }

  Future<BuildingModel> createBuilding({
    required String ownerId,
    required String propertyId,
    required String name,
    int totalFloors = 1,
    String? description,
  }) async {
    final db = await database.database;
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    final building = BuildingModel(
      buildingId: _uuid.v4(),
      propertyId: propertyId,
      ownerId: ownerId,
      name: name.trim(),
      totalFloors: totalFloors < 1 ? 1 : totalFloors,
      description: _nullIfBlank(description),
      createdAt: now,
      updatedAt: now,
    );

    await db.transaction((txn) async {
      await txn.insert('buildings', building.toMap());
      await AppDatabase.enqueueSync(
        txn,
        ownerId: ownerId,
        entityType: 'building',
        entityId: building.buildingId,
        operation: 'upsert',
        payload: building.toMap(),
      );
    });
    return building;
  }

  Future<BuildingModel> updateBuilding({
    required String ownerId,
    required BuildingModel updated,
  }) async {
    final db = await database.database;
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    final model = updated.copyWith(updatedAt: now);

    await db.transaction((txn) async {
      final count = await txn.update(
        'buildings',
        model.toMap(),
        where: 'owner_id = ? AND building_id = ?',
        whereArgs: <Object?>[ownerId, model.buildingId],
      );
      if (count == 0) {
        throw const PropertyException(PropertyErrorCode.notFound);
      }
      await AppDatabase.enqueueSync(
        txn,
        ownerId: ownerId,
        entityType: 'building',
        entityId: model.buildingId,
        operation: 'upsert',
        payload: model.toMap(),
      );
    });
    return model;
  }

  // ---- Floors ----

  Future<List<FloorModel>> listFloors({
    required String ownerId,
    required String propertyId,
  }) async {
    final db = await database.database;
    final rows = await db.rawQuery('''
      SELECT
        f.*,
        (SELECT COUNT(*) FROM rooms r WHERE r.floor_id = f.floor_id AND r.owner_id = f.owner_id AND r.archived_at IS NULL) AS computed_rooms
      FROM floors f
      WHERE f.owner_id = ? AND f.property_id = ? AND f.archived_at IS NULL
      ORDER BY f.floor_number ASC, f.created_at ASC
    ''', <Object?>[ownerId, propertyId]);

    return rows.map((row) {
      final base = FloorModel.fromMap(row);
      return base.copyWith(totalRooms: (row['computed_rooms'] as int?) ?? 0);
    }).toList();
  }

  Future<FloorModel> createFloor({
    required String ownerId,
    required String propertyId,
    String? buildingId,
    required String floorName,
    required int floorNumber,
    String? description,
  }) async {
    final db = await database.database;
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    final floor = FloorModel(
      floorId: _uuid.v4(),
      propertyId: propertyId,
      buildingId: buildingId,
      ownerId: ownerId,
      floorName: floorName.trim(),
      floorNumber: floorNumber,
      description: _nullIfBlank(description),
      createdAt: now,
      updatedAt: now,
    );

    await db.transaction((txn) async {
      await txn.insert('floors', floor.toMap());
      await AppDatabase.enqueueSync(
        txn,
        ownerId: ownerId,
        entityType: 'floor',
        entityId: floor.floorId,
        operation: 'upsert',
        payload: floor.toMap(),
      );
    });
    return floor;
  }

  Future<FloorModel> updateFloor({
    required String ownerId,
    required FloorModel updated,
  }) async {
    final db = await database.database;
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    final model = updated.copyWith(updatedAt: now);

    await db.transaction((txn) async {
      final count = await txn.update(
        'floors',
        model.toMap(),
        where: 'owner_id = ? AND floor_id = ?',
        whereArgs: <Object?>[ownerId, model.floorId],
      );
      if (count == 0) {
        throw const PropertyException(PropertyErrorCode.notFound);
      }
      await AppDatabase.enqueueSync(
        txn,
        ownerId: ownerId,
        entityType: 'floor',
        entityId: model.floorId,
        operation: 'upsert',
        payload: model.toMap(),
      );
    });
    return model;
  }

  Future<void> deleteFloorSafely({
    required String ownerId,
    required String floorId,
  }) async {
    final db = await database.database;
    final roomCountRows = await db.rawQuery(
      'SELECT COUNT(*) AS cnt FROM rooms WHERE owner_id = ? AND floor_id = ?',
      <Object?>[ownerId, floorId],
    );
    if (((roomCountRows.first['cnt'] as int?) ?? 0) > 0) {
      throw const PropertyException(
        PropertyErrorCode.cannotDeleteHasDependencies,
      );
    }

    final deleted = await db.delete(
      'floors',
      where: 'owner_id = ? AND floor_id = ?',
      whereArgs: <Object?>[ownerId, floorId],
    );
    if (deleted == 0) {
      throw const PropertyException(PropertyErrorCode.notFound);
    }
  }

  // ---- Rooms ----

  Future<List<RoomModel>> listRooms({
    required String ownerId,
    String? propertyId,
    String? floorId,
  }) async {
    final db = await database.database;
    final whereParts = <String>['r.owner_id = ?', 'r.archived_at IS NULL'];
    final args = <Object?>[ownerId];
    if (propertyId != null) {
      whereParts.add('r.property_id = ?');
      args.add(propertyId);
    }
    if (floorId != null) {
      whereParts.add('r.floor_id = ?');
      args.add(floorId);
    }

    final rows = await db.rawQuery('''
      SELECT
        r.*,
        (SELECT COUNT(*) FROM room_allocations ra
          WHERE ra.room_id = r.room_id AND ra.owner_id = r.owner_id AND ra.is_active = 1) AS active_occupancy_count
      FROM rooms r
      WHERE ${whereParts.join(' AND ')}
      ORDER BY r.room_number ASC, r.created_at ASC
    ''', args);

    return rows.map(RoomModel.fromMap).toList();
  }

  Future<RoomModel?> getRoomById({
    required String ownerId,
    required String roomId,
  }) async {
    final db = await database.database;
    final rows = await db.rawQuery('''
      SELECT
        r.*,
        (SELECT COUNT(*) FROM room_allocations ra
          WHERE ra.room_id = r.room_id AND ra.owner_id = r.owner_id AND ra.is_active = 1) AS active_occupancy_count
      FROM rooms r
      WHERE r.owner_id = ? AND r.room_id = ?
      LIMIT 1
    ''', <Object?>[ownerId, roomId]);
    if (rows.isEmpty) return null;
    return RoomModel.fromMap(rows.first);
  }

  Future<RoomModel> createRoom({
    required String ownerId,
    required String propertyId,
    required String floorId,
    required String roomNumber,
    String? roomName,
    required RoomType roomType,
    required int maxCapacity,
    required int defaultRentPaise,
    int defaultDepositPaise = 0,
    int defaultDueDay = 5,
    String manualStatus = 'normal',
    String? description,
  }) async {
    final db = await database.database;
    final normalizedNum = roomNumber.trim();
    final duplicate = await db.query(
      'rooms',
      columns: <String>['room_id'],
      where:
          'owner_id = ? AND property_id = ? AND LOWER(room_number) = ? AND archived_at IS NULL',
      whereArgs: <Object?>[ownerId, propertyId, normalizedNum.toLowerCase()],
      limit: 1,
    );
    if (duplicate.isNotEmpty) {
      throw const PropertyException(PropertyErrorCode.duplicateRoomNumber);
    }

    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    final room = RoomModel(
      roomId: _uuid.v4(),
      propertyId: propertyId,
      floorId: floorId,
      ownerId: ownerId,
      roomNumber: normalizedNum,
      roomName: _nullIfBlank(roomName),
      roomType: roomType,
      maxCapacity: maxCapacity < 1 ? 1 : maxCapacity,
      defaultRentPaise: defaultRentPaise < 0 ? 0 : defaultRentPaise,
      defaultDepositPaise: defaultDepositPaise < 0 ? 0 : defaultDepositPaise,
      defaultDueDay: defaultDueDay.clamp(1, 28),
      manualStatus: manualStatus,
      description: _nullIfBlank(description),
      createdAt: now,
      updatedAt: now,
    );

    await db.transaction((txn) async {
      await txn.insert('rooms', room.toMap());
      await AppDatabase.enqueueSync(
        txn,
        ownerId: ownerId,
        entityType: 'room',
        entityId: room.roomId,
        operation: 'upsert',
        payload: room.toMap(),
      );
    });
    return room;
  }

  Future<RoomModel> updateRoom({
    required String ownerId,
    required RoomModel updated,
  }) async {
    final db = await database.database;
    final existing = await getRoomById(ownerId: ownerId, roomId: updated.roomId);
    if (existing == null) {
      throw const PropertyException(PropertyErrorCode.notFound);
    }

    if (updated.maxCapacity < existing.activeOccupancyCount) {
      throw const PropertyException(PropertyErrorCode.capacityBelowOccupancy);
    }

    final duplicate = await db.query(
      'rooms',
      columns: <String>['room_id'],
      where:
          'owner_id = ? AND property_id = ? AND LOWER(room_number) = ? AND room_id != ? AND archived_at IS NULL',
      whereArgs: <Object?>[
        ownerId,
        updated.propertyId,
        updated.roomNumber.trim().toLowerCase(),
        updated.roomId,
      ],
      limit: 1,
    );
    if (duplicate.isNotEmpty) {
      throw const PropertyException(PropertyErrorCode.duplicateRoomNumber);
    }

    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    final model = updated.copyWith(
      roomNumber: updated.roomNumber.trim(),
      updatedAt: now,
      activeOccupancyCount: existing.activeOccupancyCount,
    );

    await db.transaction((txn) async {
      await txn.update(
        'rooms',
        model.toMap(),
        where: 'owner_id = ? AND room_id = ?',
        whereArgs: <Object?>[ownerId, model.roomId],
      );
      await AppDatabase.enqueueSync(
        txn,
        ownerId: ownerId,
        entityType: 'room',
        entityId: model.roomId,
        operation: 'upsert',
        payload: model.toMap(),
      );
    });
    return model;
  }

  Future<void> deleteRoomSafely({
    required String ownerId,
    required String roomId,
  }) async {
    final db = await database.database;
    final checks = await Future.wait<int>(<Future<int>>[
      _countForRoom(db, 'room_allocations', ownerId, roomId),
      _countForRoom(db, 'tenancies', ownerId, roomId),
      _countForRoom(db, 'rent_records', ownerId, roomId),
      _countForRoom(db, 'payments', ownerId, roomId),
      _countForRoom(db, 'expenses', ownerId, roomId),
    ]);
    if (checks.any((c) => c > 0)) {
      throw const PropertyException(
        PropertyErrorCode.cannotDeleteHasDependencies,
      );
    }

    final deleted = await db.delete(
      'rooms',
      where: 'owner_id = ? AND room_id = ?',
      whereArgs: <Object?>[ownerId, roomId],
    );
    if (deleted == 0) {
      throw const PropertyException(PropertyErrorCode.notFound);
    }
  }

  Future<List<RoomOccupantSummary>> listActiveTenantsInRoom({
    required String ownerId,
    required String roomId,
  }) async {
    final db = await database.database;
    final rows = await db.rawQuery('''
      SELECT
        ra.tenancy_id,
        ra.tenant_id,
        t.full_name,
        t.mobile_number,
        ra.rent_paise,
        ra.start_date
      FROM room_allocations ra
      INNER JOIN tenants t ON t.tenant_id = ra.tenant_id
      WHERE ra.owner_id = ? AND ra.room_id = ? AND ra.is_active = 1
      ORDER BY ra.start_date ASC
    ''', <Object?>[ownerId, roomId]);

    return rows
        .map(
          (r) => RoomOccupantSummary(
            tenancyId: r['tenancy_id']! as String,
            tenantId: r['tenant_id']! as String,
            fullName: r['full_name']! as String,
            mobileNumber: r['mobile_number']! as String,
            rentPaise: r['rent_paise']! as int,
            startDate: r['start_date']! as int,
          ),
        )
        .toList();
  }

  Future<int> _countForProperty(
    Database db,
    String table,
    String ownerId,
    String propertyId,
  ) async {
    final rows = await db.rawQuery(
      'SELECT COUNT(*) AS cnt FROM $table WHERE owner_id = ? AND property_id = ?',
      <Object?>[ownerId, propertyId],
    );
    return (rows.first['cnt'] as int?) ?? 0;
  }

  Future<int> _countForRoom(
    Database db,
    String table,
    String ownerId,
    String roomId,
  ) async {
    final rows = await db.rawQuery(
      'SELECT COUNT(*) AS cnt FROM $table WHERE owner_id = ? AND room_id = ?',
      <Object?>[ownerId, roomId],
    );
    return (rows.first['cnt'] as int?) ?? 0;
  }

  static String? _nullIfBlank(String? value) {
    final trimmed = value?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }
}

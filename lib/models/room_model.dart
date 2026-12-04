import 'package:rent_management_app/core/constants/app_enums.dart';

/// Represents a rentable room on a floor with multi-tenant capacity and live occupancy.
class RoomModel {
  const RoomModel({
    required this.roomId,
    required this.propertyId,
    required this.floorId,
    required this.ownerId,
    required this.roomNumber,
    this.roomName,
    required this.roomType,
    required this.maxCapacity,
    required this.defaultRentPaise,
    this.defaultDepositPaise = 0,
    this.defaultDueDay = 5,
    this.manualStatus = 'normal',
    this.description,
    required this.createdAt,
    required this.updatedAt,
    this.archivedAt,
    this.activeOccupancyCount = 0,
  });

  final String roomId;
  final String propertyId;
  final String floorId;
  final String ownerId;
  final String roomNumber;
  final String? roomName;
  final RoomType roomType;
  final int maxCapacity;
  final int defaultRentPaise;
  final int defaultDepositPaise;
  final int defaultDueDay;
  final String manualStatus; // 'normal' | 'maintenance'
  final String? description;
  final int createdAt;
  final int updatedAt;
  final int? archivedAt;

  /// Derived exclusively from active `room_allocations` rows (`is_active = 1`).
  final int activeOccupancyCount;

  bool get isUnderMaintenance => manualStatus == 'maintenance';
  int get availableCapacity =>
      (maxCapacity - activeOccupancyCount).clamp(0, maxCapacity);
  bool get canAcceptOccupant =>
      !isUnderMaintenance && activeOccupancyCount < maxCapacity;

  /// Computes occupancy status from active allocations, capacity, and maintenance flag.
  RoomOccupancyStatus get occupancyStatus {
    if (isUnderMaintenance) return RoomOccupancyStatus.maintenance;
    if (activeOccupancyCount <= 0) return RoomOccupancyStatus.vacant;
    if (activeOccupancyCount < maxCapacity) {
      return RoomOccupancyStatus.partiallyOccupied;
    }
    return RoomOccupancyStatus.fullyOccupied;
  }

  factory RoomModel.fromMap(Map<String, Object?> map) {
    return RoomModel(
      roomId: map['room_id']! as String,
      propertyId: map['property_id']! as String,
      floorId: map['floor_id']! as String,
      ownerId: map['owner_id']! as String,
      roomNumber: map['room_number']! as String,
      roomName: map['room_name'] as String?,
      roomType: RoomType.fromDb(map['room_type']! as String),
      maxCapacity: (map['max_capacity'] as int?) ?? 1,
      defaultRentPaise: (map['default_rent_paise'] as int?) ?? 0,
      defaultDepositPaise: (map['default_deposit_paise'] as int?) ?? 0,
      defaultDueDay: (map['default_due_day'] as int?) ?? 5,
      manualStatus: (map['manual_status'] as String?) ?? 'normal',
      description: map['description'] as String?,
      createdAt: map['created_at']! as int,
      updatedAt: map['updated_at']! as int,
      archivedAt: map['archived_at'] as int?,
      activeOccupancyCount: (map['active_occupancy_count'] as int?) ?? 0,
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'room_id': roomId,
      'property_id': propertyId,
      'floor_id': floorId,
      'owner_id': ownerId,
      'room_number': roomNumber,
      'room_name': roomName,
      'room_type': roomType.dbValue,
      'max_capacity': maxCapacity,
      'default_rent_paise': defaultRentPaise,
      'default_deposit_paise': defaultDepositPaise,
      'default_due_day': defaultDueDay,
      'manual_status': manualStatus,
      'description': description,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'archived_at': archivedAt,
    };
  }

  RoomModel copyWith({
    String? floorId,
    String? roomNumber,
    String? roomName,
    RoomType? roomType,
    int? maxCapacity,
    int? defaultRentPaise,
    int? defaultDepositPaise,
    int? defaultDueDay,
    String? manualStatus,
    String? description,
    int? updatedAt,
    int? archivedAt,
    int? activeOccupancyCount,
  }) {
    return RoomModel(
      roomId: roomId,
      propertyId: propertyId,
      floorId: floorId ?? this.floorId,
      ownerId: ownerId,
      roomNumber: roomNumber ?? this.roomNumber,
      roomName: roomName ?? this.roomName,
      roomType: roomType ?? this.roomType,
      maxCapacity: maxCapacity ?? this.maxCapacity,
      defaultRentPaise: defaultRentPaise ?? this.defaultRentPaise,
      defaultDepositPaise: defaultDepositPaise ?? this.defaultDepositPaise,
      defaultDueDay: defaultDueDay ?? this.defaultDueDay,
      manualStatus: manualStatus ?? this.manualStatus,
      description: description ?? this.description,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      archivedAt: archivedAt ?? this.archivedAt,
      activeOccupancyCount: activeOccupancyCount ?? this.activeOccupancyCount,
    );
  }
}

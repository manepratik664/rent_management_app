/// Represents a floor within a property (and optionally a specific building).
class FloorModel {
  const FloorModel({
    required this.floorId,
    required this.propertyId,
    this.buildingId,
    required this.ownerId,
    required this.floorName,
    this.floorNumber = 0,
    this.description,
    this.totalRooms = 0,
    this.status = 'active',
    required this.createdAt,
    required this.updatedAt,
    this.archivedAt,
  });

  final String floorId;
  final String propertyId;
  final String? buildingId;
  final String ownerId;
  final String floorName;
  final int floorNumber;
  final String? description;
  final int totalRooms;
  final String status;
  final int createdAt;
  final int updatedAt;
  final int? archivedAt;

  factory FloorModel.fromMap(Map<String, Object?> map) {
    return FloorModel(
      floorId: map['floor_id']! as String,
      propertyId: map['property_id']! as String,
      buildingId: map['building_id'] as String?,
      ownerId: map['owner_id']! as String,
      floorName: map['floor_name']! as String,
      floorNumber: (map['floor_number'] as int?) ?? 0,
      description: map['description'] as String?,
      totalRooms: (map['total_rooms'] as int?) ?? 0,
      status: (map['status'] as String?) ?? 'active',
      createdAt: map['created_at']! as int,
      updatedAt: map['updated_at']! as int,
      archivedAt: map['archived_at'] as int?,
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'floor_id': floorId,
      'property_id': propertyId,
      'building_id': buildingId,
      'owner_id': ownerId,
      'floor_name': floorName,
      'floor_number': floorNumber,
      'description': description,
      'total_rooms': totalRooms,
      'status': status,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'archived_at': archivedAt,
    };
  }

  FloorModel copyWith({
    String? buildingId,
    String? floorName,
    int? floorNumber,
    String? description,
    int? totalRooms,
    String? status,
    int? updatedAt,
    int? archivedAt,
  }) {
    return FloorModel(
      floorId: floorId,
      propertyId: propertyId,
      buildingId: buildingId ?? this.buildingId,
      ownerId: ownerId,
      floorName: floorName ?? this.floorName,
      floorNumber: floorNumber ?? this.floorNumber,
      description: description ?? this.description,
      totalRooms: totalRooms ?? this.totalRooms,
      status: status ?? this.status,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      archivedAt: archivedAt ?? this.archivedAt,
    );
  }
}

/// Represents a building block within a property.
class BuildingModel {
  const BuildingModel({
    required this.buildingId,
    required this.propertyId,
    required this.ownerId,
    required this.name,
    this.totalFloors = 1,
    this.description,
    this.status = 'active',
    required this.createdAt,
    required this.updatedAt,
    this.archivedAt,
  });

  final String buildingId;
  final String propertyId;
  final String ownerId;
  final String name;
  final int totalFloors;
  final String? description;
  final String status;
  final int createdAt;
  final int updatedAt;
  final int? archivedAt;

  factory BuildingModel.fromMap(Map<String, Object?> map) {
    return BuildingModel(
      buildingId: map['building_id']! as String,
      propertyId: map['property_id']! as String,
      ownerId: map['owner_id']! as String,
      name: map['name']! as String,
      totalFloors: (map['total_floors'] as int?) ?? 1,
      description: map['description'] as String?,
      status: (map['status'] as String?) ?? 'active',
      createdAt: map['created_at']! as int,
      updatedAt: map['updated_at']! as int,
      archivedAt: map['archived_at'] as int?,
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'building_id': buildingId,
      'property_id': propertyId,
      'owner_id': ownerId,
      'name': name,
      'total_floors': totalFloors,
      'description': description,
      'status': status,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'archived_at': archivedAt,
    };
  }

  BuildingModel copyWith({
    String? name,
    int? totalFloors,
    String? description,
    String? status,
    int? updatedAt,
    int? archivedAt,
  }) {
    return BuildingModel(
      buildingId: buildingId,
      propertyId: propertyId,
      ownerId: ownerId,
      name: name ?? this.name,
      totalFloors: totalFloors ?? this.totalFloors,
      description: description ?? this.description,
      status: status ?? this.status,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      archivedAt: archivedAt ?? this.archivedAt,
    );
  }
}

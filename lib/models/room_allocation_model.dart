/// Historical and active room allocation entry (source of truth for room occupancy).
class RoomAllocationModel {
  const RoomAllocationModel({
    required this.allocationId,
    required this.tenancyId,
    required this.tenantId,
    required this.propertyId,
    required this.roomId,
    required this.ownerId,
    required this.startDate,
    this.endDate,
    required this.rentPaise,
    this.transferReason,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  final String allocationId;
  final String tenancyId;
  final String tenantId;
  final String propertyId;
  final String roomId;
  final String ownerId;
  final int startDate;
  final int? endDate;
  final int rentPaise;
  final String? transferReason;
  final bool isActive;
  final int createdAt;
  final int updatedAt;

  factory RoomAllocationModel.fromMap(Map<String, Object?> map) {
    return RoomAllocationModel(
      allocationId: map['allocation_id']! as String,
      tenancyId: map['tenancy_id']! as String,
      tenantId: map['tenant_id']! as String,
      propertyId: map['property_id']! as String,
      roomId: map['room_id']! as String,
      ownerId: map['owner_id']! as String,
      startDate: map['start_date']! as int,
      endDate: map['end_date'] as int?,
      rentPaise: map['rent_paise']! as int,
      transferReason: map['transfer_reason'] as String?,
      isActive: ((map['is_active'] as int?) ?? 0) == 1,
      createdAt: map['created_at']! as int,
      updatedAt: map['updated_at']! as int,
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'allocation_id': allocationId,
      'tenancy_id': tenancyId,
      'tenant_id': tenantId,
      'property_id': propertyId,
      'room_id': roomId,
      'owner_id': ownerId,
      'start_date': startDate,
      'end_date': endDate,
      'rent_paise': rentPaise,
      'transfer_reason': transferReason,
      'is_active': isActive ? 1 : 0,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}

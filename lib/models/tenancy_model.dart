/// Represents a single tenancy period (allows past tenancies and future rejoining).
class TenancyModel {
  const TenancyModel({
    required this.tenancyId,
    required this.ownerId,
    required this.tenantId,
    required this.propertyId,
    this.buildingId,
    required this.floorId,
    required this.roomId,
    required this.joiningDate,
    this.checkoutDate,
    required this.agreedRentPaise,
    this.agreedDepositPaise = 0,
    this.rentDueDay = 5,
    this.agreementNotes,
    this.agreementExpiryDate,
    this.status = 'active',
    required this.createdAt,
    required this.updatedAt,
  });

  final String tenancyId;
  final String ownerId;
  final String tenantId;
  final String propertyId;
  final String? buildingId;
  final String floorId;
  final String roomId;
  final int joiningDate;
  final int? checkoutDate;
  final int agreedRentPaise;
  final int agreedDepositPaise;
  final int rentDueDay;
  final String? agreementNotes;
  final int? agreementExpiryDate;
  final String status; // 'active' | 'closed'
  final int createdAt;
  final int updatedAt;

  bool get isActive => status == 'active';

  factory TenancyModel.fromMap(Map<String, Object?> map) {
    return TenancyModel(
      tenancyId: map['tenancy_id']! as String,
      ownerId: map['owner_id']! as String,
      tenantId: map['tenant_id']! as String,
      propertyId: map['property_id']! as String,
      buildingId: map['building_id'] as String?,
      floorId: map['floor_id']! as String,
      roomId: map['room_id']! as String,
      joiningDate: map['joining_date']! as int,
      checkoutDate: map['checkout_date'] as int?,
      agreedRentPaise: (map['agreed_rent_paise'] as int?) ?? 0,
      agreedDepositPaise: (map['agreed_deposit_paise'] as int?) ?? 0,
      rentDueDay: (map['rent_due_day'] as int?) ?? 5,
      agreementNotes: map['agreement_notes'] as String?,
      agreementExpiryDate: map['agreement_expiry_date'] as int?,
      status: (map['status'] as String?) ?? 'active',
      createdAt: map['created_at']! as int,
      updatedAt: map['updated_at']! as int,
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'tenancy_id': tenancyId,
      'owner_id': ownerId,
      'tenant_id': tenantId,
      'property_id': propertyId,
      'building_id': buildingId,
      'floor_id': floorId,
      'room_id': roomId,
      'joining_date': joiningDate,
      'checkout_date': checkoutDate,
      'agreed_rent_paise': agreedRentPaise,
      'agreed_deposit_paise': agreedDepositPaise,
      'rent_due_day': rentDueDay,
      'agreement_notes': agreementNotes,
      'agreement_expiry_date': agreementExpiryDate,
      'status': status,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}

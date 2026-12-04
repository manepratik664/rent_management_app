/// Persistent tenant profile stored in the `tenants` table (never deleted on checkout).
class TenantModel {
  const TenantModel({
    required this.tenantId,
    required this.ownerId,
    required this.fullName,
    required this.mobileNumber,
    this.alternateMobile,
    this.emergencyContact,
    this.dob,
    this.gender,
    this.photoPath,
    this.consentRecordedAt,
    required this.residentialAddress,
    required this.city,
    required this.state,
    required this.pinCode,
    required this.createdAt,
    required this.updatedAt,
    this.archivedAt,
  });

  final String tenantId;
  final String ownerId;
  final String fullName;
  final String mobileNumber;
  final String? alternateMobile;
  final String? emergencyContact;
  final String? dob;
  final String? gender;
  final String? photoPath;
  final int? consentRecordedAt;
  final String residentialAddress;
  final String city;
  final String state;
  final String pinCode;
  final int createdAt;
  final int updatedAt;
  final int? archivedAt;

  factory TenantModel.fromMap(Map<String, Object?> map) {
    return TenantModel(
      tenantId: map['tenant_id']! as String,
      ownerId: map['owner_id']! as String,
      fullName: map['full_name']! as String,
      mobileNumber: map['mobile_number']! as String,
      alternateMobile: map['alternate_mobile'] as String?,
      emergencyContact: map['emergency_contact'] as String?,
      dob: map['dob'] as String?,
      gender: map['gender'] as String?,
      photoPath: map['photo_path'] as String?,
      consentRecordedAt: map['consent_recorded_at'] as int?,
      residentialAddress: map['residential_address']! as String,
      city: map['city']! as String,
      state: map['state']! as String,
      pinCode: map['pin_code']! as String,
      createdAt: map['created_at']! as int,
      updatedAt: map['updated_at']! as int,
      archivedAt: map['archived_at'] as int?,
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'tenant_id': tenantId,
      'owner_id': ownerId,
      'full_name': fullName,
      'mobile_number': mobileNumber,
      'alternate_mobile': alternateMobile,
      'emergency_contact': emergencyContact,
      'dob': dob,
      'gender': gender,
      'photo_path': photoPath,
      'consent_recorded_at': consentRecordedAt,
      'residential_address': residentialAddress,
      'city': city,
      'state': state,
      'pin_code': pinCode,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'archived_at': archivedAt,
    };
  }

  TenantModel copyWith({
    String? fullName,
    String? mobileNumber,
    String? alternateMobile,
    String? emergencyContact,
    String? dob,
    String? gender,
    String? photoPath,
    bool clearPhotoPath = false,
    int? consentRecordedAt,
    String? residentialAddress,
    String? city,
    String? state,
    String? pinCode,
    int? updatedAt,
    int? archivedAt,
  }) {
    return TenantModel(
      tenantId: tenantId,
      ownerId: ownerId,
      fullName: fullName ?? this.fullName,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      alternateMobile: alternateMobile ?? this.alternateMobile,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      dob: dob ?? this.dob,
      gender: gender ?? this.gender,
      photoPath: clearPhotoPath ? null : (photoPath ?? this.photoPath),
      consentRecordedAt: consentRecordedAt ?? this.consentRecordedAt,
      residentialAddress: residentialAddress ?? this.residentialAddress,
      city: city ?? this.city,
      state: state ?? this.state,
      pinCode: pinCode ?? this.pinCode,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      archivedAt: archivedAt ?? this.archivedAt,
    );
  }
}

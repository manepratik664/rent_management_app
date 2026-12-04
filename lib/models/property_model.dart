import 'package:rent_management_app/core/constants/app_enums.dart';

/// Represents a landlord's property (House, Apartment, Building, PG, Hostel, etc.).
class PropertyModel {
  const PropertyModel({
    required this.propertyId,
    required this.ownerId,
    required this.name,
    required this.propertyType,
    required this.address,
    required this.city,
    required this.state,
    required this.pinCode,
    this.description,
    this.buildingsCount = 1,
    this.floorsCount = 1,
    this.contactDetails,
    this.status = 'active',
    required this.createdAt,
    required this.updatedAt,
    this.archivedAt,
  });

  final String propertyId;
  final String ownerId;
  final String name;
  final PropertyType propertyType;
  final String address;
  final String city;
  final String state;
  final String pinCode;
  final String? description;
  final int buildingsCount;
  final int floorsCount;
  final String? contactDetails;
  final String status;
  final int createdAt;
  final int updatedAt;
  final int? archivedAt;

  bool get isArchived => status == 'archived' || archivedAt != null;

  factory PropertyModel.fromMap(Map<String, Object?> map) {
    return PropertyModel(
      propertyId: map['property_id']! as String,
      ownerId: map['owner_id']! as String,
      name: map['name']! as String,
      propertyType: PropertyType.fromDb(map['property_type']! as String),
      address: map['address']! as String,
      city: map['city']! as String,
      state: map['state']! as String,
      pinCode: map['pin_code']! as String,
      description: map['description'] as String?,
      buildingsCount: (map['buildings_count'] as int?) ?? 1,
      floorsCount: (map['floors_count'] as int?) ?? 1,
      contactDetails: map['contact_details'] as String?,
      status: (map['status'] as String?) ?? 'active',
      createdAt: map['created_at']! as int,
      updatedAt: map['updated_at']! as int,
      archivedAt: map['archived_at'] as int?,
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'property_id': propertyId,
      'owner_id': ownerId,
      'name': name,
      'property_type': propertyType.dbValue,
      'address': address,
      'city': city,
      'state': state,
      'pin_code': pinCode,
      'description': description,
      'buildings_count': buildingsCount,
      'floors_count': floorsCount,
      'contact_details': contactDetails,
      'status': status,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'archived_at': archivedAt,
    };
  }

  PropertyModel copyWith({
    String? name,
    PropertyType? propertyType,
    String? address,
    String? city,
    String? state,
    String? pinCode,
    String? description,
    int? buildingsCount,
    int? floorsCount,
    String? contactDetails,
    String? status,
    int? updatedAt,
    int? archivedAt,
  }) {
    return PropertyModel(
      propertyId: propertyId,
      ownerId: ownerId,
      name: name ?? this.name,
      propertyType: propertyType ?? this.propertyType,
      address: address ?? this.address,
      city: city ?? this.city,
      state: state ?? this.state,
      pinCode: pinCode ?? this.pinCode,
      description: description ?? this.description,
      buildingsCount: buildingsCount ?? this.buildingsCount,
      floorsCount: floorsCount ?? this.floorsCount,
      contactDetails: contactDetails ?? this.contactDetails,
      status: status ?? this.status,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      archivedAt: archivedAt ?? this.archivedAt,
    );
  }
}

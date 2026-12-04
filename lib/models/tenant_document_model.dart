import 'package:rent_management_app/core/constants/app_enums.dart';

/// Text-only tenant identification metadata (never stores scanned ID document files or full Aadhaar).
class TenantDocumentModel {
  const TenantDocumentModel({
    required this.docId,
    required this.tenantId,
    required this.ownerId,
    required this.idType,
    this.encryptedIdNumber,
    required this.maskedIdNumber,
    this.verificationStatus = 'unverified',
    required this.createdAt,
    required this.updatedAt,
  });

  final String docId;
  final String tenantId;
  final String ownerId;
  final IdType idType;
  final String? encryptedIdNumber;
  final String maskedIdNumber;
  final String verificationStatus;
  final int createdAt;
  final int updatedAt;

  factory TenantDocumentModel.fromMap(Map<String, Object?> map) {
    return TenantDocumentModel(
      docId: map['doc_id']! as String,
      tenantId: map['tenant_id']! as String,
      ownerId: map['owner_id']! as String,
      idType: IdType.fromDb(map['id_type']! as String),
      encryptedIdNumber: map['encrypted_id_number'] as String?,
      maskedIdNumber: map['masked_id_number']! as String,
      verificationStatus: (map['verification_status'] as String?) ?? 'unverified',
      createdAt: map['created_at']! as int,
      updatedAt: map['updated_at']! as int,
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'doc_id': docId,
      'tenant_id': tenantId,
      'owner_id': ownerId,
      'id_type': idType.dbValue,
      'encrypted_id_number': encryptedIdNumber,
      'masked_id_number': maskedIdNumber,
      'verification_status': verificationStatus,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}

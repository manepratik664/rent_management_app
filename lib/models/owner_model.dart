/// Authenticated property owner record stored in the `owners` table.
class OwnerModel {
  const OwnerModel({
    required this.ownerId,
    required this.fullName,
    required this.email,
    required this.passwordHash,
    required this.passwordSalt,
    this.recoveryQuestion,
    this.recoveryAnswerHash,
    this.recoveryAnswerSalt,
    this.firebaseUid,
    this.phone,
    this.preferredLocale = 'en',
    this.currencyCode = 'INR',
    this.defaultDueDay = 5,
    required this.createdAt,
    required this.updatedAt,
  });

  final String ownerId;
  final String fullName;
  final String email;
  final String passwordHash;
  final String passwordSalt;
  final String? recoveryQuestion;
  final String? recoveryAnswerHash;
  final String? recoveryAnswerSalt;
  final String? firebaseUid;
  final String? phone;
  final String preferredLocale;
  final String currencyCode;
  final int defaultDueDay;
  final int createdAt;
  final int updatedAt;

  factory OwnerModel.fromMap(Map<String, Object?> map) {
    return OwnerModel(
      ownerId: map['owner_id']! as String,
      fullName: map['full_name']! as String,
      email: map['email']! as String,
      passwordHash: map['password_hash']! as String,
      passwordSalt: map['password_salt']! as String,
      recoveryQuestion: map['recovery_question'] as String?,
      recoveryAnswerHash: map['recovery_answer_hash'] as String?,
      recoveryAnswerSalt: map['recovery_answer_salt'] as String?,
      firebaseUid: map['firebase_uid'] as String?,
      phone: map['phone'] as String?,
      preferredLocale: (map['preferred_locale'] as String?) ?? 'en',
      currencyCode: (map['currency_code'] as String?) ?? 'INR',
      defaultDueDay: (map['default_due_day'] as int?) ?? 5,
      createdAt: map['created_at']! as int,
      updatedAt: map['updated_at']! as int,
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'owner_id': ownerId,
      'full_name': fullName,
      'email': email,
      'password_hash': passwordHash,
      'password_salt': passwordSalt,
      'recovery_question': recoveryQuestion,
      'recovery_answer_hash': recoveryAnswerHash,
      'recovery_answer_salt': recoveryAnswerSalt,
      'firebase_uid': firebaseUid,
      'phone': phone,
      'preferred_locale': preferredLocale,
      'currency_code': currencyCode,
      'default_due_day': defaultDueDay,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  /// Sync-safe map excluding local password hashes/salts.
  Map<String, Object?> toSyncPayload() {
    return <String, Object?>{
      'owner_id': ownerId,
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'preferred_locale': preferredLocale,
      'currency_code': currencyCode,
      'default_due_day': defaultDueDay,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  OwnerModel copyWith({
    String? fullName,
    String? email,
    String? passwordHash,
    String? passwordSalt,
    String? recoveryQuestion,
    String? recoveryAnswerHash,
    String? recoveryAnswerSalt,
    String? firebaseUid,
    String? phone,
    String? preferredLocale,
    String? currencyCode,
    int? defaultDueDay,
    int? updatedAt,
  }) {
    return OwnerModel(
      ownerId: ownerId,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      passwordHash: passwordHash ?? this.passwordHash,
      passwordSalt: passwordSalt ?? this.passwordSalt,
      recoveryQuestion: recoveryQuestion ?? this.recoveryQuestion,
      recoveryAnswerHash: recoveryAnswerHash ?? this.recoveryAnswerHash,
      recoveryAnswerSalt: recoveryAnswerSalt ?? this.recoveryAnswerSalt,
      firebaseUid: firebaseUid ?? this.firebaseUid,
      phone: phone ?? this.phone,
      preferredLocale: preferredLocale ?? this.preferredLocale,
      currencyCode: currencyCode ?? this.currencyCode,
      defaultDueDay: defaultDueDay ?? this.defaultDueDay,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

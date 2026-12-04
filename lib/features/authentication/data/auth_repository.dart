import 'package:rent_management_app/core/security/crypto_service.dart';
import 'package:rent_management_app/core/security/password_hasher.dart';
import 'package:rent_management_app/database/local/app_database.dart';
import 'package:rent_management_app/models/owner_model.dart';
import 'package:sqflite_common/sqlite_api.dart';
import 'package:uuid/uuid.dart';

enum AuthErrorCode {
  emailAlreadyExists,
  invalidCredentials,
  ownerNotFound,
  recoveryNotConfigured,
  invalidRecoveryAnswer,
  wrongCurrentPassword,
}

class AuthException implements Exception {
  const AuthException(this.code);
  final AuthErrorCode code;

  @override
  String toString() => 'AuthException($code)';
}

/// Offline-first owner authentication and profile repository.
class AuthRepository {
  AuthRepository({
    required AppDatabase database,
    required this.hasher,
    required this.sessionStore,
  }) : _db = database;

  static const String _sessionOwnerIdKey = 'rms_active_owner_id';
  static const Uuid _uuid = Uuid();

  final AppDatabase _db;
  final PasswordHasher hasher;
  final SecureKeyValueStore sessionStore;

  Future<OwnerModel?> restoreSession() async {
    final ownerId = await sessionStore.read(_sessionOwnerIdKey);
    if (ownerId == null || ownerId.isEmpty) return null;
    final db = await _db.database;
    final rows = await db.query(
      'owners',
      where: 'owner_id = ?',
      whereArgs: <Object?>[ownerId],
      limit: 1,
    );
    if (rows.isEmpty) {
      await sessionStore.delete(_sessionOwnerIdKey);
      return null;
    }
    return OwnerModel.fromMap(rows.first);
  }

  Future<OwnerModel> registerOwner({
    required String fullName,
    required String email,
    required String password,
    String? phone,
    String? recoveryQuestion,
    String? recoveryAnswer,
    String preferredLocale = 'en',
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final db = await _db.database;

    final existing = await db.query(
      'owners',
      columns: <String>['owner_id'],
      where: 'LOWER(email) = ?',
      whereArgs: <Object?>[normalizedEmail],
      limit: 1,
    );
    if (existing.isNotEmpty) {
      throw const AuthException(AuthErrorCode.emailAlreadyExists);
    }

    final salt = hasher.generateSalt();
    final passwordHash = await hasher.hashSecret(password, salt);

    String? trimmedQuestion;
    String? recoverySalt;
    String? recoveryHash;
    if (recoveryQuestion != null &&
        recoveryQuestion.trim().isNotEmpty &&
        recoveryAnswer != null &&
        recoveryAnswer.trim().isNotEmpty) {
      trimmedQuestion = recoveryQuestion.trim();
      recoverySalt = hasher.generateSalt();
      recoveryHash = await hasher.hashSecret(
        recoveryAnswer.trim().toLowerCase(),
        recoverySalt,
      );
    }

    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    final owner = OwnerModel(
      ownerId: _uuid.v4(),
      fullName: fullName.trim(),
      email: normalizedEmail,
      passwordHash: passwordHash,
      passwordSalt: salt,
      recoveryQuestion: trimmedQuestion,
      recoveryAnswerHash: recoveryHash,
      recoveryAnswerSalt: recoverySalt,
      phone: phone?.trim().isEmpty ?? true ? null : phone!.trim(),
      preferredLocale: preferredLocale,
      createdAt: now,
      updatedAt: now,
    );

    await db.transaction((txn) async {
      await txn.insert(
        'owners',
        owner.toMap(),
        conflictAlgorithm: ConflictAlgorithm.abort,
      );
      await AppDatabase.enqueueSync(
        txn,
        ownerId: owner.ownerId,
        entityType: 'owner',
        entityId: owner.ownerId,
        operation: 'upsert',
        payload: owner.toSyncPayload(),
      );
    });

    await sessionStore.write(_sessionOwnerIdKey, owner.ownerId);
    return owner;
  }

  Future<OwnerModel> login({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final db = await _db.database;
    final rows = await db.query(
      'owners',
      where: 'LOWER(email) = ?',
      whereArgs: <Object?>[normalizedEmail],
      limit: 1,
    );
    if (rows.isEmpty) {
      throw const AuthException(AuthErrorCode.invalidCredentials);
    }

    final owner = OwnerModel.fromMap(rows.first);
    final isValid = await hasher.verifySecret(
      secret: password,
      base64Salt: owner.passwordSalt,
      expectedBase64Hash: owner.passwordHash,
    );
    if (!isValid) {
      throw const AuthException(AuthErrorCode.invalidCredentials);
    }

    await sessionStore.write(_sessionOwnerIdKey, owner.ownerId);
    return owner;
  }

  Future<String> getRecoveryQuestionForEmail(String email) async {
    final normalizedEmail = email.trim().toLowerCase();
    final db = await _db.database;
    final rows = await db.query(
      'owners',
      columns: <String>['recovery_question', 'recovery_answer_hash'],
      where: 'LOWER(email) = ?',
      whereArgs: <Object?>[normalizedEmail],
      limit: 1,
    );
    if (rows.isEmpty) {
      throw const AuthException(AuthErrorCode.ownerNotFound);
    }
    final question = rows.first['recovery_question'] as String?;
    final hash = rows.first['recovery_answer_hash'] as String?;
    if (question == null || question.isEmpty || hash == null || hash.isEmpty) {
      throw const AuthException(AuthErrorCode.recoveryNotConfigured);
    }
    return question;
  }

  Future<void> resetPasswordWithRecovery({
    required String email,
    required String recoveryAnswer,
    required String newPassword,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final db = await _db.database;
    final rows = await db.query(
      'owners',
      where: 'LOWER(email) = ?',
      whereArgs: <Object?>[normalizedEmail],
      limit: 1,
    );
    if (rows.isEmpty) {
      throw const AuthException(AuthErrorCode.ownerNotFound);
    }

    final owner = OwnerModel.fromMap(rows.first);
    if (owner.recoveryAnswerHash == null || owner.recoveryAnswerSalt == null) {
      throw const AuthException(AuthErrorCode.recoveryNotConfigured);
    }

    final isMatch = await hasher.verifySecret(
      secret: recoveryAnswer.trim().toLowerCase(),
      base64Salt: owner.recoveryAnswerSalt!,
      expectedBase64Hash: owner.recoveryAnswerHash!,
    );
    if (!isMatch) {
      throw const AuthException(AuthErrorCode.invalidRecoveryAnswer);
    }

    final newSalt = hasher.generateSalt();
    final newHash = await hasher.hashSecret(newPassword, newSalt);
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;

    await db.update(
      'owners',
      <String, Object?>{
        'password_hash': newHash,
        'password_salt': newSalt,
        'updated_at': now,
      },
      where: 'owner_id = ?',
      whereArgs: <Object?>[owner.ownerId],
    );
  }

  Future<OwnerModel> changePassword({
    required String ownerId,
    required String currentPassword,
    required String newPassword,
  }) async {
    final db = await _db.database;
    final rows = await db.query(
      'owners',
      where: 'owner_id = ?',
      whereArgs: <Object?>[ownerId],
      limit: 1,
    );
    if (rows.isEmpty) {
      throw const AuthException(AuthErrorCode.ownerNotFound);
    }

    final owner = OwnerModel.fromMap(rows.first);
    final isValid = await hasher.verifySecret(
      secret: currentPassword,
      base64Salt: owner.passwordSalt,
      expectedBase64Hash: owner.passwordHash,
    );
    if (!isValid) {
      throw const AuthException(AuthErrorCode.wrongCurrentPassword);
    }

    final newSalt = hasher.generateSalt();
    final newHash = await hasher.hashSecret(newPassword, newSalt);
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    final updated = owner.copyWith(
      passwordHash: newHash,
      passwordSalt: newSalt,
      updatedAt: now,
    );

    await db.update(
      'owners',
      <String, Object?>{
        'password_hash': newHash,
        'password_salt': newSalt,
        'updated_at': now,
      },
      where: 'owner_id = ?',
      whereArgs: <Object?>[ownerId],
    );
    return updated;
  }

  Future<OwnerModel> updateProfile({
    required String ownerId,
    required String fullName,
    String? phone,
    int? defaultDueDay,
    String? preferredLocale,
  }) async {
    final db = await _db.database;
    final rows = await db.query(
      'owners',
      where: 'owner_id = ?',
      whereArgs: <Object?>[ownerId],
      limit: 1,
    );
    if (rows.isEmpty) {
      throw const AuthException(AuthErrorCode.ownerNotFound);
    }

    final owner = OwnerModel.fromMap(rows.first);
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    final updated = owner.copyWith(
      fullName: fullName.trim(),
      phone: phone?.trim().isEmpty ?? true ? null : phone!.trim(),
      defaultDueDay: defaultDueDay ?? owner.defaultDueDay,
      preferredLocale: preferredLocale ?? owner.preferredLocale,
      updatedAt: now,
    );

    await db.transaction((txn) async {
      await txn.update(
        'owners',
        <String, Object?>{
          'full_name': updated.fullName,
          'phone': updated.phone,
          'default_due_day': updated.defaultDueDay,
          'preferred_locale': updated.preferredLocale,
          'updated_at': now,
        },
        where: 'owner_id = ?',
        whereArgs: <Object?>[ownerId],
      );
      await AppDatabase.enqueueSync(
        txn,
        ownerId: ownerId,
        entityType: 'owner',
        entityId: ownerId,
        operation: 'upsert',
        payload: updated.toSyncPayload(),
      );
    });
    return updated;
  }

  Future<void> logout() async {
    await sessionStore.delete(_sessionOwnerIdKey);
  }
}

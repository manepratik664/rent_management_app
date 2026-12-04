import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:rent_management_app/database/local/app_database.dart';
import 'package:sqflite_common/sqlite_api.dart';

enum BackupErrorCode {
  weakPassphrase,
  corruptBackupFile,
  invalidPassphrase,
  unsupportedVersion,
}

class BackupException implements Exception {
  const BackupException(this.code);
  final BackupErrorCode code;

  @override
  String toString() => 'BackupException($code)';
}

class BackupRestoreSummary {
  const BackupRestoreSummary({
    required this.restoredRecordsCount,
    required this.exportedAtEpochMs,
  });

  final int restoredRecordsCount;
  final int exportedAtEpochMs;
}

/// Password-encrypted (PBKDF2 + AES-GCM-256) offline backup & restore service.
///
/// Unencrypted tenant identification numbers (`tenant_documents`) are excluded
/// by design so sensitive ID numbers are never exposed in backup archives.
class BackupService {
  BackupService({required this.database, this.pbkdf2Iterations = 50000});

  final AppDatabase database;
  final int pbkdf2Iterations;

  static final AesGcm _aesGcm = AesGcm.with256bits();
  static final Random _random = Random.secure();
  static const int _backupSchemaVersion = 1;

  /// Ordered by foreign-key parent -> child dependencies for safe restore.
  static const List<String> _backupTables = <String>[
    'properties',
    'buildings',
    'floors',
    'rooms',
    'tenants',
    'tenancies',
    'room_allocations',
    'rent_records',
    'payments',
    'payment_allocations',
    'deposits',
    'deposit_transactions',
    'settlements',
    'expenses',
    'notifications',
  ];

  /// Exports all owner-scoped rental data into an encrypted `.rmsbackup` JSON envelope.
  Future<String> createEncryptedBackupJson({
    required String ownerId,
    required String passphrase,
  }) async {
    if (passphrase.trim().length < 6) {
      throw const BackupException(BackupErrorCode.weakPassphrase);
    }

    final db = await database.database;
    final dataMap = <String, List<Map<String, Object?>>>{};
    for (final table in _backupTables) {
      final rows = await db.query(
        table,
        where: 'owner_id = ?',
        whereArgs: <Object?>[ownerId],
      );
      dataMap[table] = rows;
    }

    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    final plainPayload = jsonEncode(<String, Object?>{
      'version': _backupSchemaVersion,
      'exported_at': now,
      'source_owner_id': ownerId,
      'tables': dataMap,
    });

    final salt = List<int>.generate(16, (_) => _random.nextInt(256));
    final key = await _deriveKey(passphrase, salt);
    final nonce = _aesGcm.newNonce();
    final box = await _aesGcm.encrypt(
      utf8.encode(plainPayload),
      secretKey: key,
      nonce: nonce,
    );

    return jsonEncode(<String, Object?>{
      'format': 'RMS_ENCRYPTED_BACKUP',
      'version': _backupSchemaVersion,
      'iterations': pbkdf2Iterations,
      'salt': base64Encode(salt),
      'nonce': base64Encode(box.nonce),
      'ciphertext': base64Encode(box.cipherText),
      'mac': base64Encode(box.mac.bytes),
    });
  }

  /// Decrypts [encryptedEnvelopeJson] with [passphrase] and restores records idempotently for [targetOwnerId].
  Future<BackupRestoreSummary> restoreEncryptedBackupJson({
    required String targetOwnerId,
    required String encryptedEnvelopeJson,
    required String passphrase,
  }) async {
    Map<String, dynamic> envelope;
    try {
      envelope = jsonDecode(encryptedEnvelopeJson) as Map<String, dynamic>;
      if (envelope['format'] != 'RMS_ENCRYPTED_BACKUP') {
        throw const FormatException('Unexpected backup format.');
      }
    } catch (_) {
      throw const BackupException(BackupErrorCode.corruptBackupFile);
    }

    final version = envelope['version'] as int?;
    if (version != _backupSchemaVersion) {
      throw const BackupException(BackupErrorCode.unsupportedVersion);
    }

    final iterations = (envelope['iterations'] as int?) ?? pbkdf2Iterations;
    final salt = base64Decode(envelope['salt']! as String);
    final nonce = base64Decode(envelope['nonce']! as String);
    final cipherText = base64Decode(envelope['ciphertext']! as String);
    final macBytes = base64Decode(envelope['mac']! as String);

    String plainJson;
    try {
      final key = await _deriveKey(passphrase, salt, iterations: iterations);
      final clear = await _aesGcm.decrypt(
        SecretBox(cipherText, nonce: nonce, mac: Mac(macBytes)),
        secretKey: key,
      );
      plainJson = utf8.decode(clear);
    } catch (_) {
      throw const BackupException(BackupErrorCode.invalidPassphrase);
    }

    final decoded = jsonDecode(plainJson) as Map<String, dynamic>;
    final exportedAt = (decoded['exported_at'] as int?) ?? 0;
    final tables = decoded['tables'] as Map<String, dynamic>;

    final db = await database.database;
    var restoredCount = 0;

    await db.transaction((txn) async {
      for (final table in _backupTables) {
        final rawRows = tables[table] as List<dynamic>?;
        if (rawRows == null) continue;
        for (final item in rawRows) {
          final row = Map<String, Object?>.from(item as Map<String, dynamic>);
          row['owner_id'] = targetOwnerId;
          await txn.insert(
            table,
            row,
            conflictAlgorithm: ConflictAlgorithm.ignore,
          );
          restoredCount++;
        }
      }
    });

    return BackupRestoreSummary(
      restoredRecordsCount: restoredCount,
      exportedAtEpochMs: exportedAt,
    );
  }

  Future<SecretKey> _deriveKey(
    String passphrase,
    List<int> salt, {
    int? iterations,
  }) {
    final pbkdf2 = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: iterations ?? pbkdf2Iterations,
      bits: 256,
    );
    return pbkdf2.deriveKey(
      secretKey: SecretKey(utf8.encode(passphrase)),
      nonce: salt,
    );
  }
}

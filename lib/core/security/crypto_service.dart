import 'dart:convert';
import 'dart:math';
import 'package:cryptography/cryptography.dart';
import 'package:rent_management_app/core/constants/app_enums.dart';

/// Abstraction for secure key-value storage (Android Keystore in prod or in-memory in tests).
abstract class SecureKeyValueStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

class InMemorySecureKeyValueStore implements SecureKeyValueStore {
  final Map<String, String> _store = <String, String>{};

  @override
  Future<String?> read(String key) async => _store[key];

  @override
  Future<void> write(String key, String value) async {
    _store[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    _store.remove(key);
  }
}

/// Result of sanitizing/encrypting a tenant identification number.
class PreparedTenantIdData {
  const PreparedTenantIdData({
    required this.maskedNumber,
    required this.encryptedNumber,
  });

  final String maskedNumber;
  final String? encryptedNumber;
}

/// AES-GCM-256 encryption service for permitted tenant IDs and sensitive local data.
class CryptoService {
  CryptoService(this._keyStore);

  final SecureKeyValueStore _keyStore;
  static const String _masterKeyStorageKey = 'rms_local_aes256_master_key_v1';
  static final AesGcm _aesGcm = AesGcm.with256bits();
  static final Random _secureRandom = Random.secure();

  Future<SecretKey> _getOrCreateMasterKey() async {
    final existing = await _keyStore.read(_masterKeyStorageKey);
    if (existing != null && existing.isNotEmpty) {
      return SecretKey(base64Decode(existing));
    }
    final randomBytes = List<int>.generate(32, (_) => _secureRandom.nextInt(256));
    await _keyStore.write(_masterKeyStorageKey, base64Encode(randomBytes));
    return SecretKey(randomBytes);
  }

  /// Encrypts [plaintext] using AES-GCM-256 and returns `nonce:ciphertext:mac` in Base64.
  Future<String> encryptString(String plaintext) async {
    final key = await _getOrCreateMasterKey();
    final nonce = _aesGcm.newNonce();
    final box = await _aesGcm.encrypt(
      utf8.encode(plaintext),
      secretKey: key,
      nonce: nonce,
    );
    return '${base64Encode(box.nonce)}:${base64Encode(box.cipherText)}:${base64Encode(box.mac.bytes)}';
  }

  /// Decrypts a payload produced by [encryptString].
  Future<String> decryptString(String payload) async {
    final parts = payload.split(':');
    if (parts.length != 3) {
      throw const FormatException('Invalid encrypted payload format.');
    }
    final key = await _getOrCreateMasterKey();
    final box = SecretBox(
      base64Decode(parts[1]),
      nonce: base64Decode(parts[0]),
      mac: Mac(base64Decode(parts[2])),
    );
    final clearBytes = await _aesGcm.decrypt(box, secretKey: key);
    return utf8.decode(clearBytes);
  }

  /// Masks any ID string leaving only the trailing [visibleDigits] characters exposed.
  static String maskNumber(String raw, {int visibleDigits = 4}) {
    final trimmed = raw.trim().replaceAll(RegExp(r'\s+'), '');
    if (trimmed.isEmpty) return '';
    if (trimmed.length <= visibleDigits) {
      return '*' * trimmed.length;
    }
    final hiddenLength = trimmed.length - visibleDigits;
    return '${'X' * hiddenLength}${trimmed.substring(hiddenLength)}';
  }

  /// Prepares ID metadata for persistence.
  ///
  /// UIDAI compliance rule: Full Aadhaar numbers are NEVER encrypted or stored.
  /// Only the masked trailing 4 digits (`XXXX-XXXX-1234`) are kept for Aadhaar.
  Future<PreparedTenantIdData> prepareTenantIdForStorage({
    required IdType idType,
    required String rawIdNumber,
  }) async {
    final cleaned = rawIdNumber.trim().replaceAll(RegExp(r'[\s\-]'), '');
    if (cleaned.isEmpty) {
      throw ArgumentError('Identification number cannot be empty.');
    }

    if (idType == IdType.aadhaar) {
      final last4 = cleaned.length >= 4
          ? cleaned.substring(cleaned.length - 4)
          : cleaned;
      return PreparedTenantIdData(
        maskedNumber: 'XXXX-XXXX-$last4',
        encryptedNumber: null,
      );
    }

    final masked = maskNumber(cleaned);
    final encrypted = await encryptString(cleaned);
    return PreparedTenantIdData(
      maskedNumber: masked,
      encryptedNumber: encrypted,
    );
  }
}

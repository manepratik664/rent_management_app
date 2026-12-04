import 'dart:convert';
import 'dart:math';
import 'package:cryptography/cryptography.dart';

/// Salted PBKDF2-HMAC-SHA256 password and recovery-answer hasher.
class PasswordHasher {
  PasswordHasher({this.iterations = 100000});

  final int iterations;
  static final Random _secureRandom = Random.secure();

  /// Generates a cryptographically secure random 16-byte salt encoded in Base64.
  String generateSalt() {
    final bytes = List<int>.generate(16, (_) => _secureRandom.nextInt(256));
    return base64Encode(bytes);
  }

  /// Derives a 256-bit PBKDF2-HMAC-SHA256 hash encoded in Base64.
  Future<String> hashSecret(String secret, String base64Salt) async {
    final pbkdf2 = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: iterations,
      bits: 256,
    );
    final secretKey = SecretKey(utf8.encode(secret));
    final derived = await pbkdf2.deriveKey(
      secretKey: secretKey,
      nonce: base64Decode(base64Salt),
    );
    final bytes = await derived.extractBytes();
    return base64Encode(bytes);
  }

  /// Verifies [secret] against [expectedBase64Hash] and [base64Salt] in constant time.
  Future<bool> verifySecret({
    required String secret,
    required String base64Salt,
    required String expectedBase64Hash,
  }) async {
    final actualBase64 = await hashSecret(secret, base64Salt);
    final actualBytes = base64Decode(actualBase64);
    final expectedBytes = base64Decode(expectedBase64Hash);
    if (actualBytes.length != expectedBytes.length) return false;
    var diff = 0;
    for (var i = 0; i < actualBytes.length; i++) {
      diff |= actualBytes[i] ^ expectedBytes[i];
    }
    return diff == 0;
  }
}

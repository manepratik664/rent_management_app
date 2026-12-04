import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rent_management_app/core/security/crypto_service.dart';
import 'package:rent_management_app/core/security/flutter_secure_key_value_store.dart';
import 'package:rent_management_app/core/security/password_hasher.dart';
import 'package:rent_management_app/database/local/app_database.dart';
import 'package:sqflite/sqflite.dart' show databaseFactory;

/// Provides the singleton local SQLite database manager.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase(factory: databaseFactory);
  ref.onDispose(db.close);
  return db;
});

/// Provides encrypted secure storage backed by Android Keystore.
final secureKeyValueStoreProvider = Provider<SecureKeyValueStore>((ref) {
  return FlutterSecureKeyValueStore();
});

/// Provides AES-GCM encryption & UIDAI-safe ID masking utilities.
final cryptoServiceProvider = Provider<CryptoService>((ref) {
  return CryptoService(ref.watch(secureKeyValueStoreProvider));
});

/// Provides salted PBKDF2-HMAC-SHA256 password hashing.
final passwordHasherProvider = Provider<PasswordHasher>((ref) {
  return PasswordHasher();
});

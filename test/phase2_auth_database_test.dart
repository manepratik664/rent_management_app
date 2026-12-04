import 'package:rent_management_app/core/security/crypto_service.dart';
import 'package:rent_management_app/core/security/password_hasher.dart';
import 'package:rent_management_app/database/local/app_database.dart';
import 'package:rent_management_app/features/authentication/data/auth_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:test/test.dart';

void main() {
  sqfliteFfiInit();

  group('AppDatabase (18 Tables) & AuthRepository', () {
    late AppDatabase appDb;
    late AuthRepository authRepo;

    setUp(() async {
      appDb = AppDatabase(
        factory: databaseFactoryFfi,
        customPath: inMemoryDatabasePath,
      );
      authRepo = AuthRepository(
        database: appDb,
        hasher: PasswordHasher(iterations: 1000),
        sessionStore: InMemorySecureKeyValueStore(),
      );
    });

    tearDown(() async {
      await appDb.close();
    });

    test('creates all 18 normalized relational tables with foreign keys ON', () async {
      final db = await appDb.database;
      final tables = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%'",
      );
      final tableNames = tables.map((r) => r['name'] as String).toSet();

      const expectedTables = <String>{
        'owners',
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
        'tenant_documents',
        'notifications',
        'sync_queue',
      };

      expect(tableNames, containsAll(expectedTables));
      expect(tableNames.length, 18);

      final fkStatus = await db.rawQuery('PRAGMA foreign_keys');
      expect(fkStatus.first.values.first, 1);
    });

    test('registers owner, isolates duplicate emails, logs safe sync queue, and supports password lifecycle', () async {
      final owner = await authRepo.registerOwner(
        fullName: 'Ramesh Kulkarni',
        email: 'Ramesh@Example.com',
        password: 'Password@123',
        phone: '9876543210',
        recoveryQuestion: 'First school?',
        recoveryAnswer: 'Saraswati Vidyalaya',
      );

      expect(owner.email, 'ramesh@example.com');
      expect((await authRepo.restoreSession())?.ownerId, owner.ownerId);

      // Sync queue must contain owner upsert WITHOUT password_hash.
      final db = await appDb.database;
      final queueRows = await db.query('sync_queue');
      expect(queueRows.length, 1);
      final payloadJson = queueRows.first['payload_json'] as String;
      expect(payloadJson.contains('password_hash'), isFalse);
      expect(payloadJson.contains('ramesh@example.com'), isTrue);

      // Duplicate email rejected.
      await expectLater(
        () => authRepo.registerOwner(
          fullName: 'Another',
          email: 'ramesh@example.com',
          password: 'Password@123',
        ),
        throwsA(
          isA<AuthException>().having(
            (e) => e.code,
            'code',
            AuthErrorCode.emailAlreadyExists,
          ),
        ),
      );

      // Logout clears session.
      await authRepo.logout();
      expect(await authRepo.restoreSession(), isNull);

      // Wrong password rejected.
      await expectLater(
        () => authRepo.login(email: 'ramesh@example.com', password: 'Wrong'),
        throwsA(
          isA<AuthException>().having(
            (e) => e.code,
            'code',
            AuthErrorCode.invalidCredentials,
          ),
        ),
      );

      // Valid login succeeds.
      final loggedIn = await authRepo.login(
        email: 'ramesh@example.com',
        password: 'Password@123',
      );
      expect(loggedIn.ownerId, owner.ownerId);

      // Change password verifies current password.
      await expectLater(
        () => authRepo.changePassword(
          ownerId: owner.ownerId,
          currentPassword: 'WrongCurrent',
          newPassword: 'NewPassword@456',
        ),
        throwsA(
          isA<AuthException>().having(
            (e) => e.code,
            'code',
            AuthErrorCode.wrongCurrentPassword,
          ),
        ),
      );

      await authRepo.changePassword(
        ownerId: owner.ownerId,
        currentPassword: 'Password@123',
        newPassword: 'NewPassword@456',
      );
      await authRepo.logout();
      await authRepo.login(
        email: 'ramesh@example.com',
        password: 'NewPassword@456',
      );

      // Offline forgot-password recovery flow.
      final q = await authRepo.getRecoveryQuestionForEmail('ramesh@example.com');
      expect(q, 'First school?');
      await authRepo.resetPasswordWithRecovery(
        email: 'ramesh@example.com',
        recoveryAnswer: '  saraswati vidyalaya  ',
        newPassword: 'Recovered@789',
      );
      await authRepo.logout();
      final recovered = await authRepo.login(
        email: 'ramesh@example.com',
        password: 'Recovered@789',
      );
      expect(recovered.ownerId, owner.ownerId);
    });
  });
}

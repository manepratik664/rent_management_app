import 'package:rent_management_app/core/constants/app_enums.dart';
import 'package:rent_management_app/core/security/crypto_service.dart';
import 'package:rent_management_app/core/security/password_hasher.dart';
import 'package:rent_management_app/database/local/app_database.dart';
import 'package:rent_management_app/features/authentication/data/auth_repository.dart';
import 'package:rent_management_app/features/properties/data/property_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:test/test.dart';

void main() {
  sqfliteFfiInit();

  group('PropertyRepository SQLite Integration', () {
    late AppDatabase appDb;
    late AuthRepository authRepo;
    late PropertyRepository propRepo;
    late String ownerAId;
    late String ownerBId;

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
      propRepo = PropertyRepository(database: appDb);

      ownerAId = (await authRepo.registerOwner(
        fullName: 'Owner A',
        email: 'a@example.com',
        password: 'Password@123',
      ))
          .ownerId;
      ownerBId = (await authRepo.registerOwner(
        fullName: 'Owner B',
        email: 'b@example.com',
        password: 'Password@123',
      ))
          .ownerId;
    });

    tearDown(() async {
      await appDb.close();
    });

    test('enforces owner isolation, floors/rooms CRUD, duplicate guard, and safe delete', () async {
      final p1 = await propRepo.createProperty(
        ownerId: ownerAId,
        name: 'Shanti Bhavan',
        propertyType: PropertyType.pg,
        address: 'Plot 4, Kothrud',
        city: 'Pune',
        state: 'Maharashtra',
        pinCode: '411038',
      );
      await propRepo.createProperty(
        ownerId: ownerBId,
        name: 'Owner B Hostel',
        propertyType: PropertyType.hostel,
        address: 'Plot 9',
        city: 'Nashik',
        state: 'Maharashtra',
        pinCode: '422001',
      );

      final ownerAProps = await propRepo.listPropertySummaries(ownerId: ownerAId);
      expect(ownerAProps.length, 1);
      expect(ownerAProps.first.property.name, 'Shanti Bhavan');
      expect(ownerAProps.first.actualFloorsCount, 1); // auto Ground Floor

      final floors = await propRepo.listFloors(
        ownerId: ownerAId,
        propertyId: p1.propertyId,
      );
      final firstFloor = await propRepo.createFloor(
        ownerId: ownerAId,
        propertyId: p1.propertyId,
        floorName: 'First Floor',
        floorNumber: 1,
      );

      final r101 = await propRepo.createRoom(
        ownerId: ownerAId,
        propertyId: p1.propertyId,
        floorId: firstFloor.floorId,
        roomNumber: '101',
        roomType: RoomType.tripleSharing,
        maxCapacity: 3,
        defaultRentPaise: 300000,
      );

      // Duplicate room number in same property rejected.
      await expectLater(
        () => propRepo.createRoom(
          ownerId: ownerAId,
          propertyId: p1.propertyId,
          floorId: floors.first.floorId,
          roomNumber: '101',
          roomType: RoomType.singleOccupancy,
          maxCapacity: 1,
          defaultRentPaise: 500000,
        ),
        throwsA(
          isA<PropertyException>().having(
            (e) => e.code,
            'code',
            PropertyErrorCode.duplicateRoomNumber,
          ),
        ),
      );

      // Safe delete blocked while property has rooms.
      await expectLater(
        () => propRepo.deletePropertySafely(
          ownerId: ownerAId,
          propertyId: p1.propertyId,
        ),
        throwsA(
          isA<PropertyException>().having(
            (e) => e.code,
            'code',
            PropertyErrorCode.cannotDeleteHasDependencies,
          ),
        ),
      );

      // Deleting unused room succeeds, then safe property delete succeeds.
      await propRepo.deleteRoomSafely(ownerId: ownerAId, roomId: r101.roomId);
      await propRepo.deletePropertySafely(
        ownerId: ownerAId,
        propertyId: p1.propertyId,
      );
      expect(
        await propRepo.listPropertySummaries(ownerId: ownerAId),
        isEmpty,
      );
    });
  });
}

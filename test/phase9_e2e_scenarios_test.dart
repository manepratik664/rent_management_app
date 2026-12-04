import 'package:rent_management_app/core/constants/app_enums.dart';
import 'package:rent_management_app/core/security/crypto_service.dart';
import 'package:rent_management_app/core/security/password_hasher.dart';
import 'package:rent_management_app/database/local/app_database.dart';
import 'package:rent_management_app/database/sync/sync_service.dart';
import 'package:rent_management_app/features/authentication/data/auth_repository.dart';
import 'package:rent_management_app/features/deposits/data/deposit_repository.dart';
import 'package:rent_management_app/features/expenses/data/expense_repository.dart';
import 'package:rent_management_app/features/occupancy/data/occupancy_repository.dart';
import 'package:rent_management_app/features/payments/data/rent_payment_repository.dart';
import 'package:rent_management_app/features/properties/data/property_repository.dart';
import 'package:rent_management_app/features/reports/data/reports_repository.dart';
import 'package:rent_management_app/features/tenants/data/tenant_repository.dart';
import 'package:rent_management_app/models/sync_queue_item.dart';
import 'package:rent_management_app/services/backup_service.dart';
import 'package:rent_management_app/services/excel_export_service.dart';
import 'package:rent_management_app/services/pdf_export_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:test/test.dart';

class _InMemoryCloudSyncBackend implements SyncBackend {
  final List<SyncQueueItem> pushed = <SyncQueueItem>[];

  @override
  bool get isConfigured => true;

  @override
  Future<void> pushQueueItem(SyncQueueItem item) async {
    pushed.add(item);
  }
}

/// Covers all 25 real-life end-to-end scenarios from Section 29 of the specification.
void main() {
  sqfliteFfiInit();

  test('executes all 25 real-world rental management scenarios end-to-end', () async {
    final appDb = AppDatabase(
      factory: databaseFactoryFfi,
      customPath: inMemoryDatabasePath,
    );
    final keyStore = InMemorySecureKeyValueStore();
    final crypto = CryptoService(keyStore);
    final hasher = PasswordHasher(iterations: 1000);

    final authRepo = AuthRepository(
      database: appDb,
      hasher: hasher,
      sessionStore: keyStore,
    );
    final propRepo = PropertyRepository(database: appDb);
    final tenantRepo = TenantRepository(database: appDb, cryptoService: crypto);
    final occupancyRepo = OccupancyRepository(database: appDb);
    final rentRepo = RentPaymentRepository(database: appDb);
    final depositRepo = DepositRepository(database: appDb);
    final expenseRepo = ExpenseRepository(database: appDb);
    final reportsRepo = ReportsRepository(database: appDb);
    final backupService = BackupService(database: appDb, pbkdf2Iterations: 1000);

    // 1. Register an owner (+ second owner for isolation test #25)
    final owner1 = await authRepo.registerOwner(
      fullName: 'Vikram Joshi',
      email: 'vikram@example.com',
      password: 'Password@123',
      preferredLocale: 'mr',
    );
    final owner2 = await authRepo.registerOwner(
      fullName: 'Other Owner',
      email: 'other@example.com',
      password: 'Password@123',
    );

    // 2. Add two properties
    final p1 = await propRepo.createProperty(
      ownerId: owner1.ownerId,
      name: 'Sai Krupa PG',
      propertyType: PropertyType.pg,
      address: '10 FC Road',
      city: 'Pune',
      state: 'Maharashtra',
      pinCode: '411004',
    );
    final p2 = await propRepo.createProperty(
      ownerId: owner1.ownerId,
      name: 'Shanti Apartments',
      propertyType: PropertyType.apartment,
      address: '22 Baner Road',
      city: 'Pune',
      state: 'Maharashtra',
      pinCode: '411045',
    );
    expect((await propRepo.listPropertySummaries(ownerId: owner1.ownerId)).length, 2);

    // 3. Add multiple floors
    final p1Floors = await propRepo.listFloors(
      ownerId: owner1.ownerId,
      propertyId: p1.propertyId,
    );
    final p1Floor1 = await propRepo.createFloor(
      ownerId: owner1.ownerId,
      propertyId: p1.propertyId,
      floorName: 'First Floor',
      floorNumber: 1,
    );
    final p2Floors = await propRepo.listFloors(
      ownerId: owner1.ownerId,
      propertyId: p2.propertyId,
    );

    // 4. Add multiple rooms
    final room101 = await propRepo.createRoom(
      ownerId: owner1.ownerId,
      propertyId: p1.propertyId,
      floorId: p1Floor1.floorId,
      roomNumber: '101',
      roomType: RoomType.tripleSharing,
      maxCapacity: 3,
      defaultRentPaise: 300000,
      defaultDepositPaise: 600000,
    );
    final room201 = await propRepo.createRoom(
      ownerId: owner1.ownerId,
      propertyId: p2.propertyId,
      floorId: p2Floors.first.floorId,
      roomNumber: '201',
      roomType: RoomType.singleOccupancy,
      maxCapacity: 1,
      defaultRentPaise: 700000,
      defaultDepositPaise: 1400000,
    );

    // 5, 6, 7. Add three tenants in Room 101 with photos & metadata-only IDs
    final joinMs = DateTime.utc(2026, 1, 1).millisecondsSinceEpoch;
    final tA = await tenantRepo.registerTenant(
      ownerId: owner1.ownerId,
      fullName: 'Tenant A',
      mobileNumber: '9800000001',
      photoPath: '/local/private/tenant_a.jpg',
      consentGiven: true,
      residentialAddress: 'Addr A',
      city: 'Pune',
      state: 'MH',
      pinCode: '411001',
      idType: IdType.aadhaar,
      rawIdNumber: '123456789012',
      initialCheckIn: InitialCheckInRequest(
        propertyId: p1.propertyId,
        floorId: p1Floor1.floorId,
        roomId: room101.roomId,
        joiningDate: joinMs,
        agreedRentPaise: 300000,
        agreedDepositPaise: 600000,
      ),
    );
    final tB = await tenantRepo.registerTenant(
      ownerId: owner1.ownerId,
      fullName: 'Tenant B',
      mobileNumber: '9800000002',
      photoPath: '/local/private/tenant_b.jpg',
      consentGiven: true,
      residentialAddress: 'Addr B',
      city: 'Pune',
      state: 'MH',
      pinCode: '411001',
      idType: IdType.panCard,
      rawIdNumber: 'ABCDE1234F',
      initialCheckIn: InitialCheckInRequest(
        propertyId: p1.propertyId,
        floorId: p1Floor1.floorId,
        roomId: room101.roomId,
        joiningDate: joinMs,
        agreedRentPaise: 300000,
        agreedDepositPaise: 600000,
      ),
    );
    final tC = await tenantRepo.registerTenant(
      ownerId: owner1.ownerId,
      fullName: 'Tenant C',
      mobileNumber: '9800000003',
      consentGiven: true,
      residentialAddress: 'Addr C',
      city: 'Pune',
      state: 'MH',
      pinCode: '411001',
      initialCheckIn: InitialCheckInRequest(
        propertyId: p1.propertyId,
        floorId: p1Floor1.floorId,
        roomId: room101.roomId,
        joiningDate: joinMs,
        agreedRentPaise: 350000,
        agreedDepositPaise: 600000,
      ),
    );

    final room101Loaded =
        await propRepo.getRoomById(ownerId: owner1.ownerId, roomId: room101.roomId);
    expect(room101Loaded!.activeOccupancyCount, 3);
    expect(room101Loaded.occupancyStatus, RoomOccupancyStatus.fullyOccupied);
    expect(p1Floors.length, 1);

    // Verify UIDAI Aadhaar masking & PAN encryption
    final detailA =
        await tenantRepo.getTenantDetail(ownerId: owner1.ownerId, tenantId: tA.tenantId);
    expect(detailA!.documents.single.maskedIdNumber, 'XXXX-XXXX-9012');
    expect(detailA.documents.single.encryptedIdNumber, isNull);
    final detailB =
        await tenantRepo.getTenantDetail(ownerId: owner1.ownerId, tenantId: tB.tenantId);
    expect(
      await crypto.decryptString(detailB!.documents.single.encryptedIdNumber!),
      'ABCDE1234F',
    );

    // Record deposit for Tenant C
    final deposits = await depositRepo.listDeposits(ownerId: owner1.ownerId);
    final depositC = deposits.firstWhere((d) => d.deposit.tenantId == tC.tenantId);
    await depositRepo.recordTransaction(
      ownerId: owner1.ownerId,
      depositId: depositC.deposit.depositId,
      txnType: 'received',
      amountPaise: 600000,
      txnDateEpochMs: joinMs,
      paymentMethod: PaymentMethod.upi,
    );

    // 8. Generate monthly rent for Jan 2026 (idempotent check)
    final generated1 = await rentRepo.generateMonthlyRent(
      ownerId: owner1.ownerId,
      billingMonth: 1,
      billingYear: 2026,
      prorateMidMonth: false,
    );
    expect(generated1, 3);
    final generatedDuplicate = await rentRepo.generateMonthlyRent(
      ownerId: owner1.ownerId,
      billingMonth: 1,
      billingYear: 2026,
      prorateMidMonth: false,
    );
    expect(generatedDuplicate, 0);

    // 9, 10, 11, 12, 13. Full payment (Tenant A), multi/partial payment (Tenant B), unpaid/overdue (Tenant C)
    final janRents = await rentRepo.listRentRecords(
      ownerId: owner1.ownerId,
      billingMonth: 1,
      billingYear: 2026,
    );
    final rentA = janRents.firstWhere((r) => r.rentRecord.tenantId == tA.tenantId);
    final rentB = janRents.firstWhere((r) => r.rentRecord.tenantId == tB.tenantId);

    // Full payment for A
    await rentRepo.recordPayment(
      ownerId: owner1.ownerId,
      tenancyId: rentA.rentRecord.tenancyId,
      targetRentId: rentA.rentRecord.rentId,
      amountPaise: 300000,
      paymentDateEpochMs: DateTime.utc(2026, 1, 4).millisecondsSinceEpoch,
      paymentMethod: PaymentMethod.upi,
    );

    // Multiple payments for B: ₹2,000 + ₹1,000 = ₹3,000
    await rentRepo.recordPayment(
      ownerId: owner1.ownerId,
      tenancyId: rentB.rentRecord.tenancyId,
      targetRentId: rentB.rentRecord.rentId,
      amountPaise: 200000,
      paymentDateEpochMs: DateTime.utc(2026, 1, 3).millisecondsSinceEpoch,
      paymentMethod: PaymentMethod.cash,
    );
    await rentRepo.recordPayment(
      ownerId: owner1.ownerId,
      tenancyId: rentB.rentRecord.tenancyId,
      targetRentId: rentB.rentRecord.rentId,
      amountPaise: 100000,
      paymentDateEpochMs: DateTime.utc(2026, 1, 5).millisecondsSinceEpoch,
      paymentMethod: PaymentMethod.bankTransfer,
    );

    final janRentsAfter = await rentRepo.listRentRecords(
      ownerId: owner1.ownerId,
      billingMonth: 1,
      billingYear: 2026,
    );
    expect(
      janRentsAfter.firstWhere((r) => r.rentRecord.tenantId == tA.tenantId).status,
      RentPaymentStatus.paid,
    );
    expect(
      janRentsAfter.firstWhere((r) => r.rentRecord.tenantId == tB.tenantId).status,
      RentPaymentStatus.paid,
    );
    // Tenant C's Jan 2026 bill is past due date => Overdue
    expect(
      janRentsAfter.firstWhere((r) => r.rentRecord.tenantId == tC.tenantId).status,
      RentPaymentStatus.overdue,
    );

    // 14. Transfer Tenant A to Room 201
    await occupancyRepo.transferTenantRoom(
      ownerId: owner1.ownerId,
      tenancyId: rentA.rentRecord.tenancyId,
      newPropertyId: p2.propertyId,
      newFloorId: p2Floors.first.floorId,
      newRoomId: room201.roomId,
      transferDate: DateTime.utc(2026, 2, 1).millisecondsSinceEpoch,
      newRentPaise: 700000,
      reason: 'Upgraded to single room',
    );
    expect(
      (await propRepo.getRoomById(ownerId: owner1.ownerId, roomId: room101.roomId))!
          .activeOccupancyCount,
      2,
    );
    expect(
      (await propRepo.getRoomById(ownerId: owner1.ownerId, roomId: room201.roomId))!
          .activeOccupancyCount,
      1,
    );

    // 15 & 16. Check out Tenant C & verify deposit refund = 6000 - 1500 = 4500
    final tenancyCId = (await occupancyRepo.listActiveTenancies(ownerId: owner1.ownerId))
        .firstWhere((s) => s.tenancy.tenantId == tC.tenantId)
        .tenancy
        .tenancyId;
    final settlement = await occupancyRepo.checkOutTenant(
      ownerId: owner1.ownerId,
      tenancyId: tenancyCId,
      checkoutDate: DateTime.utc(2026, 2, 15).millisecondsSinceEpoch,
      leaveReason: 'Job relocation',
      validDeductionsPaise: 150000,
      deductionReason: 'Painting & cleaning',
      refundDate: DateTime.utc(2026, 2, 15).millisecondsSinceEpoch,
      refundMethod: PaymentMethod.upi,
    );
    expect(settlement.refundAmountPaise, 450000);

    // 17. Rejoin Tenant C
    await occupancyRepo.checkInTenant(
      ownerId: owner1.ownerId,
      tenantId: tC.tenantId,
      request: InitialCheckInRequest(
        propertyId: p1.propertyId,
        floorId: p1Floor1.floorId,
        roomId: room101.roomId,
        joiningDate: DateTime.utc(2026, 3, 1).millisecondsSinceEpoch,
        agreedRentPaise: 320000,
      ),
    );
    final detailCAfter =
        await tenantRepo.getTenantDetail(ownerId: owner1.ownerId, tenantId: tC.tenantId);
    expect(detailCAfter!.tenancies.length, 2);

    // Add expense & verify 18, 19, 20 (Monthly/Yearly reports + PDF/Excel export)
    await expenseRepo.addExpense(
      ownerId: owner1.ownerId,
      propertyId: p1.propertyId,
      title: 'Plumbing',
      category: ExpenseCategory.plumbing,
      amountPaise: 50000,
      expenseDateEpochMs: DateTime.utc(2026, 1, 10).millisecondsSinceEpoch,
      paymentMethod: PaymentMethod.cash,
    );

    final monthlyReport = await reportsRepo.generateReport(
      ownerId: owner1.ownerId,
      type: ReportType.monthlyRentCollection,
      filter: const ReportFilter(month: 1, year: 2026),
    );
    expect(monthlyReport.rows.length, 3);
    final yearlyReport = await reportsRepo.generateReport(
      ownerId: owner1.ownerId,
      type: ReportType.yearlyRentCollection,
      filter: const ReportFilter(year: 2026),
    );
    expect(yearlyReport.rows.length, 3);
    expect(
      ExcelExportService.buildReportExcelBytes(
        sheetTitle: 'Annual',
        data: yearlyReport,
      ),
      isNotEmpty,
    );
    expect(
      await PdfExportService.buildReportPdfBytes(
        title: 'Annual Report',
        data: yearlyReport,
      ),
      isNotEmpty,
    );

    // 21. Language update preserves all data
    final updatedOwner = await authRepo.updateProfile(
      ownerId: owner1.ownerId,
      fullName: owner1.fullName,
      preferredLocale: 'hi',
    );
    expect(updatedOwner.preferredLocale, 'hi');
    expect((await propRepo.listPropertySummaries(ownerId: owner1.ownerId)).length, 2);

    // 22 & 23. Offline queue & Cloud sync after reconnecting
    final backend = _InMemoryCloudSyncBackend();
    final syncService = SyncService(database: appDb, backend: backend);
    final preStats = await syncService.getStats(ownerId: owner1.ownerId);
    expect(preStats.pendingCount, greaterThan(0));
    final syncResult = await syncService.processQueue(ownerId: owner1.ownerId);
    expect(syncResult.pushedCount, greaterThan(0));
    expect(backend.pushed.length, syncResult.pushedCount);

    // 24. Encrypted Backup & Restore
    final encryptedBackup = await backupService.createEncryptedBackupJson(
      ownerId: owner1.ownerId,
      passphrase: 'StrongBackupPassword1',
    );
    // Ensure plain Aadhaar/PAN numbers are NOT exposed in backup JSON.
    expect(encryptedBackup.contains('123456789012'), isFalse);
    expect(encryptedBackup.contains('ABCDE1234F'), isFalse);
    final restored = await backupService.restoreEncryptedBackupJson(
      targetOwnerId: owner2.ownerId,
      encryptedEnvelopeJson: encryptedBackup,
      passphrase: 'StrongBackupPassword1',
    );
    expect(restored.restoredRecordsCount, greaterThan(0));

    // 25. Verify owner isolation BEFORE backup restore (owner2 had 0 properties of owner1)
    // Check fresh owner3 cannot see owner1's records
    final owner3 = await authRepo.registerOwner(
      fullName: 'Isolated Owner 3',
      email: 'owner3@example.com',
      password: 'Password@123',
    );
    expect(await propRepo.listPropertySummaries(ownerId: owner3.ownerId), isEmpty);
    expect(await tenantRepo.listTenants(ownerId: owner3.ownerId), isEmpty);
    expect(await rentRepo.listPayments(ownerId: owner3.ownerId), isEmpty);

    await appDb.close();
  });
}

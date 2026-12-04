import 'package:rent_management_app/core/constants/app_enums.dart';
import 'package:rent_management_app/core/security/crypto_service.dart';
import 'package:rent_management_app/database/local/app_database.dart';
import 'package:rent_management_app/models/tenancy_model.dart';
import 'package:rent_management_app/models/tenant_document_model.dart';
import 'package:rent_management_app/models/tenant_model.dart';
import 'package:sqflite_common/sqlite_api.dart';
import 'package:uuid/uuid.dart';

enum TenantErrorCode {
  notFound,
  roomNotFound,
  roomUnderMaintenance,
  roomCapacityFull,
  tenantAlreadyActiveInRoom,
}

class TenantException implements Exception {
  const TenantException(this.code);
  final TenantErrorCode code;

  @override
  String toString() => 'TenantException($code)';
}

/// Summary projection for the Tenants list card.
class TenantListItem {
  const TenantListItem({
    required this.tenant,
    this.activeTenancyId,
    this.propertyId,
    this.propertyName,
    this.floorName,
    this.roomId,
    this.roomNumber,
    required this.monthlyRentPaise,
    required this.expectedRentPaise,
    required this.receivedPaise,
    required this.pendingPaise,
    required this.paymentStatus,
    required this.isActive,
  });

  final TenantModel tenant;
  final String? activeTenancyId;
  final String? propertyId;
  final String? propertyName;
  final String? floorName;
  final String? roomId;
  final String? roomNumber;
  final int monthlyRentPaise;
  final int expectedRentPaise;
  final int receivedPaise;
  final int pendingPaise;
  final RentPaymentStatus paymentStatus;
  final bool isActive;
}

class TenancyHistoryItem {
  const TenancyHistoryItem({
    required this.tenancy,
    required this.propertyName,
    required this.floorName,
    required this.roomNumber,
    required this.totalExpectedPaise,
    required this.totalReceivedPaise,
  });

  final TenancyModel tenancy;
  final String propertyName;
  final String floorName;
  final String roomNumber;
  final int totalExpectedPaise;
  final int totalReceivedPaise;

  int get pendingPaise =>
      (totalExpectedPaise - totalReceivedPaise).clamp(0, totalExpectedPaise);
}

class TenantDetailData {
  const TenantDetailData({
    required this.tenant,
    required this.documents,
    required this.tenancies,
  });

  final TenantModel tenant;
  final List<TenantDocumentModel> documents;
  final List<TenancyHistoryItem> tenancies;

  TenancyHistoryItem? get activeTenancy =>
      tenancies.where((t) => t.tenancy.isActive).firstOrNull;
}

/// Input bundle for optional immediate room check-in during tenant registration.
class InitialCheckInRequest {
  const InitialCheckInRequest({
    required this.propertyId,
    this.buildingId,
    required this.floorId,
    required this.roomId,
    required this.joiningDate,
    required this.agreedRentPaise,
    this.agreedDepositPaise = 0,
    this.rentDueDay = 5,
    this.agreementNotes,
  });

  final String propertyId;
  final String? buildingId;
  final String floorId;
  final String roomId;
  final int joiningDate;
  final int agreedRentPaise;
  final int agreedDepositPaise;
  final int rentDueDay;
  final String? agreementNotes;
}

/// Owner-isolated repository for tenant profiles, metadata-only IDs, and history.
class TenantRepository {
  TenantRepository({
    required this.database,
    required this.cryptoService,
  });

  final AppDatabase database;
  final CryptoService cryptoService;
  static const Uuid _uuid = Uuid();

  /// Computes payment status from expected rent, allocated payments, and earliest unpaid due date.
  static RentPaymentStatus computePaymentStatus({
    required int expectedPaise,
    required int receivedPaise,
    required int? earliestUnpaidDueDate,
    required int nowEpochMs,
  }) {
    final pending = expectedPaise - receivedPaise;
    if (expectedPaise <= 0 || pending <= 0) {
      return RentPaymentStatus.paid;
    }
    if (earliestUnpaidDueDate != null && nowEpochMs > earliestUnpaidDueDate) {
      return RentPaymentStatus.overdue;
    }
    if (receivedPaise > 0) {
      return RentPaymentStatus.partial;
    }
    return RentPaymentStatus.unpaid;
  }

  Future<List<TenantListItem>> listTenants({
    required String ownerId,
    String? searchQuery,
    String? propertyId,
    String? roomId,
    bool? activeOnly,
  }) async {
    final db = await database.database;
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;

    final whereParts = <String>['t.owner_id = ?'];
    final args = <Object?>[ownerId];

    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final like = '%${searchQuery.trim().toLowerCase()}%';
      whereParts.add(
        '(LOWER(t.full_name) LIKE ? OR t.mobile_number LIKE ?)',
      );
      args.add(like);
      args.add(like);
    }

    if (activeOnly == true) {
      whereParts.add('active_tenancy.tenancy_id IS NOT NULL');
    } else if (activeOnly == false) {
      whereParts.add('active_tenancy.tenancy_id IS NULL');
    }

    if (propertyId != null) {
      whereParts.add('active_tenancy.property_id = ?');
      args.add(propertyId);
    }
    if (roomId != null) {
      whereParts.add('active_tenancy.room_id = ?');
      args.add(roomId);
    }

    final rows = await db.rawQuery('''
      SELECT
        t.*,
        active_tenancy.tenancy_id AS active_tenancy_id,
        active_tenancy.property_id AS active_property_id,
        active_tenancy.room_id AS active_room_id,
        active_tenancy.agreed_rent_paise AS active_rent_paise,
        p.name AS property_name,
        f.floor_name AS floor_name,
        r.room_number AS room_number,
        COALESCE((
          SELECT SUM(rr.expected_amount_paise)
          FROM rent_records rr
          WHERE rr.tenant_id = t.tenant_id AND rr.owner_id = t.owner_id
        ), 0) AS total_expected_paise,
        COALESCE((
          SELECT SUM(pa.allocated_amount_paise)
          FROM payment_allocations pa
          INNER JOIN rent_records rr ON rr.rent_id = pa.rent_id
          WHERE rr.tenant_id = t.tenant_id AND rr.owner_id = t.owner_id
        ), 0) AS total_received_paise,
        (
          SELECT MIN(rr.due_date)
          FROM rent_records rr
          WHERE rr.tenant_id = t.tenant_id
            AND rr.owner_id = t.owner_id
            AND rr.expected_amount_paise > COALESCE((
              SELECT SUM(pa.allocated_amount_paise)
              FROM payment_allocations pa
              WHERE pa.rent_id = rr.rent_id
            ), 0)
        ) AS earliest_unpaid_due_date
      FROM tenants t
      LEFT JOIN tenancies active_tenancy
        ON active_tenancy.tenant_id = t.tenant_id
        AND active_tenancy.owner_id = t.owner_id
        AND active_tenancy.status = 'active'
      LEFT JOIN properties p ON p.property_id = active_tenancy.property_id
      LEFT JOIN floors f ON f.floor_id = active_tenancy.floor_id
      LEFT JOIN rooms r ON r.room_id = active_tenancy.room_id
      WHERE ${whereParts.join(' AND ')}
      ORDER BY t.full_name ASC
    ''', args);

    return rows.map((row) {
      final tenant = TenantModel.fromMap(row);
      final activeTenancyId = row['active_tenancy_id'] as String?;
      final expected = (row['total_expected_paise'] as int?) ?? 0;
      final received = (row['total_received_paise'] as int?) ?? 0;
      final pending = (expected - received).clamp(0, expected);
      final earliestDue = row['earliest_unpaid_due_date'] as int?;

      return TenantListItem(
        tenant: tenant,
        activeTenancyId: activeTenancyId,
        propertyId: row['active_property_id'] as String?,
        propertyName: row['property_name'] as String?,
        floorName: row['floor_name'] as String?,
        roomId: row['active_room_id'] as String?,
        roomNumber: row['room_number'] as String?,
        monthlyRentPaise: (row['active_rent_paise'] as int?) ?? 0,
        expectedRentPaise: expected,
        receivedPaise: received,
        pendingPaise: pending,
        paymentStatus: computePaymentStatus(
          expectedPaise: expected,
          receivedPaise: received,
          earliestUnpaidDueDate: earliestDue,
          nowEpochMs: now,
        ),
        isActive: activeTenancyId != null,
      );
    }).toList();
  }

  Future<TenantDetailData?> getTenantDetail({
    required String ownerId,
    required String tenantId,
  }) async {
    final db = await database.database;
    final tenantRows = await db.query(
      'tenants',
      where: 'owner_id = ? AND tenant_id = ?',
      whereArgs: <Object?>[ownerId, tenantId],
      limit: 1,
    );
    if (tenantRows.isEmpty) return null;

    final docRows = await db.query(
      'tenant_documents',
      where: 'owner_id = ? AND tenant_id = ?',
      whereArgs: <Object?>[ownerId, tenantId],
      orderBy: 'created_at DESC',
    );

    final tenancyRows = await db.rawQuery('''
      SELECT
        tn.*,
        p.name AS property_name,
        f.floor_name AS floor_name,
        r.room_number AS room_number,
        COALESCE((
          SELECT SUM(rr.expected_amount_paise)
          FROM rent_records rr
          WHERE rr.tenancy_id = tn.tenancy_id
        ), 0) AS total_expected_paise,
        COALESCE((
          SELECT SUM(pa.allocated_amount_paise)
          FROM payment_allocations pa
          INNER JOIN rent_records rr ON rr.rent_id = pa.rent_id
          WHERE rr.tenancy_id = tn.tenancy_id
        ), 0) AS total_received_paise
      FROM tenancies tn
      INNER JOIN properties p ON p.property_id = tn.property_id
      INNER JOIN floors f ON f.floor_id = tn.floor_id
      INNER JOIN rooms r ON r.room_id = tn.room_id
      WHERE tn.owner_id = ? AND tn.tenant_id = ?
      ORDER BY tn.joining_date DESC
    ''', <Object?>[ownerId, tenantId]);

    return TenantDetailData(
      tenant: TenantModel.fromMap(tenantRows.first),
      documents: docRows.map(TenantDocumentModel.fromMap).toList(),
      tenancies: tenancyRows
          .map(
            (r) => TenancyHistoryItem(
              tenancy: TenancyModel.fromMap(r),
              propertyName: r['property_name']! as String,
              floorName: r['floor_name']! as String,
              roomNumber: r['room_number']! as String,
              totalExpectedPaise: (r['total_expected_paise'] as int?) ?? 0,
              totalReceivedPaise: (r['total_received_paise'] as int?) ?? 0,
            ),
          )
          .toList(),
    );
  }

  Future<TenantModel> registerTenant({
    required String ownerId,
    required String fullName,
    required String mobileNumber,
    String? alternateMobile,
    String? emergencyContact,
    String? dob,
    String? gender,
    String? photoPath,
    required bool consentGiven,
    required String residentialAddress,
    required String city,
    required String state,
    required String pinCode,
    IdType? idType,
    String? rawIdNumber,
    String verificationStatus = 'unverified',
    InitialCheckInRequest? initialCheckIn,
  }) async {
    final db = await database.database;
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    final tenant = TenantModel(
      tenantId: _uuid.v4(),
      ownerId: ownerId,
      fullName: fullName.trim(),
      mobileNumber: mobileNumber.trim(),
      alternateMobile: _nullIfBlank(alternateMobile),
      emergencyContact: _nullIfBlank(emergencyContact),
      dob: _nullIfBlank(dob),
      gender: _nullIfBlank(gender),
      photoPath: _nullIfBlank(photoPath),
      consentRecordedAt: consentGiven ? now : null,
      residentialAddress: residentialAddress.trim(),
      city: city.trim(),
      state: state.trim(),
      pinCode: pinCode.trim(),
      createdAt: now,
      updatedAt: now,
    );

    TenantDocumentModel? document;
    if (idType != null &&
        rawIdNumber != null &&
        rawIdNumber.trim().isNotEmpty) {
      final prepared = await cryptoService.prepareTenantIdForStorage(
        idType: idType,
        rawIdNumber: rawIdNumber,
      );
      document = TenantDocumentModel(
        docId: _uuid.v4(),
        tenantId: tenant.tenantId,
        ownerId: ownerId,
        idType: idType,
        encryptedIdNumber: prepared.encryptedNumber,
        maskedIdNumber: prepared.maskedNumber,
        verificationStatus: verificationStatus,
        createdAt: now,
        updatedAt: now,
      );
    }

    await db.transaction((txn) async {
      await txn.insert('tenants', tenant.toMap());
      await AppDatabase.enqueueSync(
        txn,
        ownerId: ownerId,
        entityType: 'tenant',
        entityId: tenant.tenantId,
        operation: 'upsert',
        payload: tenant.toMap(),
      );

      if (document != null) {
        await txn.insert('tenant_documents', document.toMap());
      }

      if (initialCheckIn != null) {
        await createTenancyAndAllocationTxn(
          txn,
          ownerId: ownerId,
          tenantId: tenant.tenantId,
          request: initialCheckIn,
          now: now,
        );
      }
    });

    return tenant;
  }

  Future<TenantModel> updateTenant({
    required String ownerId,
    required TenantModel updated,
    IdType? idType,
    String? rawIdNumber,
    String verificationStatus = 'unverified',
  }) async {
    final db = await database.database;
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    final model = updated.copyWith(updatedAt: now);

    TenantDocumentModel? newDoc;
    if (idType != null &&
        rawIdNumber != null &&
        rawIdNumber.trim().isNotEmpty) {
      final prepared = await cryptoService.prepareTenantIdForStorage(
        idType: idType,
        rawIdNumber: rawIdNumber,
      );
      newDoc = TenantDocumentModel(
        docId: _uuid.v4(),
        tenantId: model.tenantId,
        ownerId: ownerId,
        idType: idType,
        encryptedIdNumber: prepared.encryptedNumber,
        maskedIdNumber: prepared.maskedNumber,
        verificationStatus: verificationStatus,
        createdAt: now,
        updatedAt: now,
      );
    }

    await db.transaction((txn) async {
      final count = await txn.update(
        'tenants',
        model.toMap(),
        where: 'owner_id = ? AND tenant_id = ?',
        whereArgs: <Object?>[ownerId, model.tenantId],
      );
      if (count == 0) {
        throw const TenantException(TenantErrorCode.notFound);
      }
      await AppDatabase.enqueueSync(
        txn,
        ownerId: ownerId,
        entityType: 'tenant',
        entityId: model.tenantId,
        operation: 'upsert',
        payload: model.toMap(),
      );

      final docToSave = newDoc;
      if (docToSave != null) {
        await txn.delete(
          'tenant_documents',
          where: 'owner_id = ? AND tenant_id = ? AND id_type = ?',
          whereArgs: <Object?>[ownerId, model.tenantId, docToSave.idType.dbValue],
        );
        await txn.insert('tenant_documents', docToSave.toMap());
      } else if (idType != null) {
        await txn.update(
          'tenant_documents',
          <String, Object?>{
            'verification_status': verificationStatus,
            'updated_at': now,
          },
          where: 'owner_id = ? AND tenant_id = ? AND id_type = ?',
          whereArgs: <Object?>[ownerId, model.tenantId, idType.dbValue],
        );
      }
    });

    return model;
  }

  /// Shared atomic helper verifying room capacity and creating tenancy + allocation + deposit.
  static Future<String> createTenancyAndAllocationTxn(
    Transaction txn, {
    required String ownerId,
    required String tenantId,
    required InitialCheckInRequest request,
    required int now,
  }) async {
    final roomRows = await txn.query(
      'rooms',
      where: 'owner_id = ? AND room_id = ? AND archived_at IS NULL',
      whereArgs: <Object?>[ownerId, request.roomId],
      limit: 1,
    );
    if (roomRows.isEmpty) {
      throw const TenantException(TenantErrorCode.roomNotFound);
    }

    final room = roomRows.first;
    if ((room['manual_status'] as String?) == 'maintenance') {
      throw const TenantException(TenantErrorCode.roomUnderMaintenance);
    }

    final maxCapacity = (room['max_capacity'] as int?) ?? 1;
    final activeAllocRows = await txn.rawQuery(
      'SELECT COUNT(*) AS cnt FROM room_allocations WHERE owner_id = ? AND room_id = ? AND is_active = 1',
      <Object?>[ownerId, request.roomId],
    );
    final occupied = (activeAllocRows.first['cnt'] as int?) ?? 0;
    if (occupied >= maxCapacity) {
      throw const TenantException(TenantErrorCode.roomCapacityFull);
    }

    final dupTenantActive = await txn.rawQuery(
      "SELECT COUNT(*) AS cnt FROM tenancies WHERE owner_id = ? AND tenant_id = ? AND status = 'active'",
      <Object?>[ownerId, tenantId],
    );
    if (((dupTenantActive.first['cnt'] as int?) ?? 0) > 0) {
      throw const TenantException(TenantErrorCode.tenantAlreadyActiveInRoom);
    }

    final tenancyId = _uuid.v4();
    final tenancy = TenancyModel(
      tenancyId: tenancyId,
      ownerId: ownerId,
      tenantId: tenantId,
      propertyId: request.propertyId,
      buildingId: request.buildingId,
      floorId: request.floorId,
      roomId: request.roomId,
      joiningDate: request.joiningDate,
      agreedRentPaise: request.agreedRentPaise,
      agreedDepositPaise: request.agreedDepositPaise,
      rentDueDay: request.rentDueDay.clamp(1, 28),
      agreementNotes: _nullIfBlank(request.agreementNotes),
      createdAt: now,
      updatedAt: now,
    );

    await txn.insert('tenancies', tenancy.toMap());
    await AppDatabase.enqueueSync(
      txn,
      ownerId: ownerId,
      entityType: 'tenancy',
      entityId: tenancyId,
      operation: 'upsert',
      payload: tenancy.toMap(),
    );

    final allocationId = _uuid.v4();
    final allocationMap = <String, Object?>{
      'allocation_id': allocationId,
      'tenancy_id': tenancyId,
      'tenant_id': tenantId,
      'property_id': request.propertyId,
      'room_id': request.roomId,
      'owner_id': ownerId,
      'start_date': request.joiningDate,
      'end_date': null,
      'rent_paise': request.agreedRentPaise,
      'transfer_reason': null,
      'is_active': 1,
      'created_at': now,
      'updated_at': now,
    };
    await txn.insert('room_allocations', allocationMap);
    await AppDatabase.enqueueSync(
      txn,
      ownerId: ownerId,
      entityType: 'room_allocation',
      entityId: allocationId,
      operation: 'upsert',
      payload: allocationMap,
    );

    final depositId = _uuid.v4();
    final depositMap = <String, Object?>{
      'deposit_id': depositId,
      'tenancy_id': tenancyId,
      'tenant_id': tenantId,
      'property_id': request.propertyId,
      'room_id': request.roomId,
      'owner_id': ownerId,
      'expected_amount_paise': request.agreedDepositPaise,
      'received_amount_paise': 0,
      'refunded_amount_paise': 0,
      'deducted_amount_paise': 0,
      'status': request.agreedDepositPaise > 0 ? 'pending' : 'settled',
      'created_at': now,
      'updated_at': now,
    };
    await txn.insert('deposits', depositMap);
    await AppDatabase.enqueueSync(
      txn,
      ownerId: ownerId,
      entityType: 'deposit',
      entityId: depositId,
      operation: 'upsert',
      payload: depositMap,
    );

    return tenancyId;
  }

  static String? _nullIfBlank(String? value) {
    final trimmed = value?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }
}

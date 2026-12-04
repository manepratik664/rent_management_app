import 'package:rent_management_app/core/constants/app_enums.dart';
import 'package:rent_management_app/database/local/app_database.dart';
import 'package:rent_management_app/features/tenants/data/tenant_repository.dart';
import 'package:rent_management_app/models/settlement_model.dart';
import 'package:rent_management_app/models/tenancy_model.dart';
import 'package:rent_management_app/models/tenant_model.dart';
import 'package:uuid/uuid.dart';

enum OccupancyErrorCode {
  tenancyNotFound,
  sameRoomTransfer,
  roomNotFound,
  roomUnderMaintenance,
  roomCapacityFull,
  alreadyCheckedOut,
}

class OccupancyException implements Exception {
  const OccupancyException(this.code);
  final OccupancyErrorCode code;

  @override
  String toString() => 'OccupancyException($code)';
}

/// Active tenancy summary used for Check-Out and Room Transfer selection.
class ActiveTenancySummary {
  const ActiveTenancySummary({
    required this.tenancy,
    required this.tenantName,
    required this.tenantMobile,
    required this.propertyName,
    required this.floorName,
    required this.roomNumber,
    required this.pendingRentPaise,
    required this.depositReceivedPaise,
  });

  final TenancyModel tenancy;
  final String tenantName;
  final String tenantMobile;
  final String propertyName;
  final String floorName;
  final String roomNumber;
  final int pendingRentPaise;
  final int depositReceivedPaise;
}

/// Atomic repository for Check-In, Check-Out + Final Settlement, Room Transfer, and Rejoining.
class OccupancyRepository {
  OccupancyRepository({required this.database});

  final AppDatabase database;
  static const Uuid _uuid = Uuid();

  /// Lists owner's tenants who currently do NOT have an active tenancy (new or past tenants eligible to check in / rejoin).
  Future<List<TenantModel>> listCheckInEligibleTenants({
    required String ownerId,
  }) async {
    final db = await database.database;
    final rows = await db.rawQuery('''
      SELECT t.*
      FROM tenants t
      WHERE t.owner_id = ?
        AND t.archived_at IS NULL
        AND NOT EXISTS (
          SELECT 1 FROM tenancies tn
          WHERE tn.tenant_id = t.tenant_id
            AND tn.owner_id = t.owner_id
            AND tn.status = 'active'
        )
      ORDER BY t.full_name ASC
    ''', <Object?>[ownerId]);
    return rows.map(TenantModel.fromMap).toList();
  }

  Future<List<ActiveTenancySummary>> listActiveTenancies({
    required String ownerId,
  }) async {
    final db = await database.database;
    final rows = await db.rawQuery('''
      SELECT
        tn.*,
        t.full_name AS tenant_name,
        t.mobile_number AS tenant_mobile,
        p.name AS property_name,
        f.floor_name AS floor_name,
        r.room_number AS room_number,
        COALESCE((
          SELECT SUM(rr.expected_amount_paise)
          FROM rent_records rr
          WHERE rr.tenancy_id = tn.tenancy_id
        ), 0) AS total_billed_paise,
        COALESCE((
          SELECT SUM(pa.allocated_amount_paise)
          FROM payment_allocations pa
          INNER JOIN rent_records rr ON rr.rent_id = pa.rent_id
          WHERE rr.tenancy_id = tn.tenancy_id
        ), 0) AS total_paid_paise,
        COALESCE((
          SELECT d.received_amount_paise
          FROM deposits d
          WHERE d.tenancy_id = tn.tenancy_id
          LIMIT 1
        ), 0) AS deposit_received_paise
      FROM tenancies tn
      INNER JOIN tenants t ON t.tenant_id = tn.tenant_id
      INNER JOIN properties p ON p.property_id = tn.property_id
      INNER JOIN floors f ON f.floor_id = tn.floor_id
      INNER JOIN rooms r ON r.room_id = tn.room_id
      WHERE tn.owner_id = ? AND tn.status = 'active'
      ORDER BY t.full_name ASC
    ''', <Object?>[ownerId]);

    return rows.map((row) {
      final billed = (row['total_billed_paise'] as int?) ?? 0;
      final paid = (row['total_paid_paise'] as int?) ?? 0;
      return ActiveTenancySummary(
        tenancy: TenancyModel.fromMap(row),
        tenantName: row['tenant_name']! as String,
        tenantMobile: row['tenant_mobile']! as String,
        propertyName: row['property_name']! as String,
        floorName: row['floor_name']! as String,
        roomNumber: row['room_number']! as String,
        pendingRentPaise: (billed - paid).clamp(0, billed),
        depositReceivedPaise: (row['deposit_received_paise'] as int?) ?? 0,
      );
    }).toList();
  }

  /// Checks a new or previous (rejoining) tenant into a room atomically.
  Future<String> checkInTenant({
    required String ownerId,
    required String tenantId,
    required InitialCheckInRequest request,
    int initialDepositReceivedPaise = 0,
    PaymentMethod depositPaymentMethod = PaymentMethod.cash,
  }) async {
    final db = await database.database;
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    late String tenancyId;

    await db.transaction((txn) async {
      tenancyId = await TenantRepository.createTenancyAndAllocationTxn(
        txn,
        ownerId: ownerId,
        tenantId: tenantId,
        request: request,
        now: now,
      );

      if (initialDepositReceivedPaise > 0) {
        final depositRows = await txn.query(
          'deposits',
          where: 'owner_id = ? AND tenancy_id = ?',
          whereArgs: <Object?>[ownerId, tenancyId],
          limit: 1,
        );
        if (depositRows.isNotEmpty) {
          final depositId = depositRows.first['deposit_id']! as String;
          await txn.update(
            'deposits',
            <String, Object?>{
              'received_amount_paise': initialDepositReceivedPaise,
              'status': 'held',
              'updated_at': now,
            },
            where: 'deposit_id = ?',
            whereArgs: <Object?>[depositId],
          );
          final txnId = _uuid.v4();
          await txn.insert('deposit_transactions', <String, Object?>{
            'txn_id': txnId,
            'deposit_id': depositId,
            'owner_id': ownerId,
            'txn_type': 'received',
            'amount_paise': initialDepositReceivedPaise,
            'txn_date': request.joiningDate,
            'payment_method': depositPaymentMethod.dbValue,
            'reason': 'Initial security deposit on check-in',
            'notes': null,
            'created_at': now,
          });
        }
      }
    });

    return tenancyId;
  }

  /// Transfers an active tenant to another room/property while preserving allocation history.
  Future<void> transferTenantRoom({
    required String ownerId,
    required String tenancyId,
    required String newPropertyId,
    required String newFloorId,
    required String newRoomId,
    required int transferDate,
    required int newRentPaise,
    String? reason,
  }) async {
    final db = await database.database;
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;

    await db.transaction((txn) async {
      final tenancyRows = await txn.query(
        'tenancies',
        where: "owner_id = ? AND tenancy_id = ? AND status = 'active'",
        whereArgs: <Object?>[ownerId, tenancyId],
        limit: 1,
      );
      if (tenancyRows.isEmpty) {
        throw const OccupancyException(OccupancyErrorCode.tenancyNotFound);
      }

      final tenancy = TenancyModel.fromMap(tenancyRows.first);
      if (tenancy.roomId == newRoomId) {
        throw const OccupancyException(OccupancyErrorCode.sameRoomTransfer);
      }

      final roomRows = await txn.query(
        'rooms',
        where: 'owner_id = ? AND room_id = ? AND archived_at IS NULL',
        whereArgs: <Object?>[ownerId, newRoomId],
        limit: 1,
      );
      if (roomRows.isEmpty) {
        throw const OccupancyException(OccupancyErrorCode.roomNotFound);
      }
      final newRoom = roomRows.first;
      if ((newRoom['manual_status'] as String?) == 'maintenance') {
        throw const OccupancyException(
          OccupancyErrorCode.roomUnderMaintenance,
        );
      }
      final maxCapacity = (newRoom['max_capacity'] as int?) ?? 1;
      final activeCountRows = await txn.rawQuery(
        'SELECT COUNT(*) AS cnt FROM room_allocations WHERE owner_id = ? AND room_id = ? AND is_active = 1',
        <Object?>[ownerId, newRoomId],
      );
      if (((activeCountRows.first['cnt'] as int?) ?? 0) >= maxCapacity) {
        throw const OccupancyException(OccupancyErrorCode.roomCapacityFull);
      }

      // Close previous room allocation cleanly (preserve history).
      await txn.update(
        'room_allocations',
        <String, Object?>{
          'is_active': 0,
          'end_date': transferDate,
          'transfer_reason': _nullIfBlank(reason),
          'updated_at': now,
        },
        where: 'owner_id = ? AND tenancy_id = ? AND is_active = 1',
        whereArgs: <Object?>[ownerId, tenancyId],
      );

      // Open new active room allocation.
      final newAllocationId = _uuid.v4();
      final newAllocMap = <String, Object?>{
        'allocation_id': newAllocationId,
        'tenancy_id': tenancyId,
        'tenant_id': tenancy.tenantId,
        'property_id': newPropertyId,
        'room_id': newRoomId,
        'owner_id': ownerId,
        'start_date': transferDate,
        'end_date': null,
        'rent_paise': newRentPaise,
        'transfer_reason': _nullIfBlank(reason),
        'is_active': 1,
        'created_at': now,
        'updated_at': now,
      };
      await txn.insert('room_allocations', newAllocMap);
      await AppDatabase.enqueueSync(
        txn,
        ownerId: ownerId,
        entityType: 'room_allocation',
        entityId: newAllocationId,
        operation: 'upsert',
        payload: newAllocMap,
      );

      // Update active tenancy pointer & agreed rent for future billing months.
      await txn.update(
        'tenancies',
        <String, Object?>{
          'property_id': newPropertyId,
          'floor_id': newFloorId,
          'room_id': newRoomId,
          'agreed_rent_paise': newRentPaise,
          'updated_at': now,
        },
        where: 'owner_id = ? AND tenancy_id = ?',
        whereArgs: <Object?>[ownerId, tenancyId],
      );
      await AppDatabase.enqueueSync(
        txn,
        ownerId: ownerId,
        entityType: 'tenancy',
        entityId: tenancyId,
        operation: 'upsert',
        payload: <String, Object?>{
          'tenancy_id': tenancyId,
          'property_id': newPropertyId,
          'floor_id': newFloorId,
          'room_id': newRoomId,
          'agreed_rent_paise': newRentPaise,
          'updated_at': now,
        },
      );
    });
  }

  /// Checks out an active tenant, settles deposit & deductions, and preserves all financial history.
  Future<SettlementModel> checkOutTenant({
    required String ownerId,
    required String tenancyId,
    required int checkoutDate,
    String? leaveReason,
    required int validDeductionsPaise,
    String? deductionReason,
    required int refundDate,
    required PaymentMethod refundMethod,
    String settlementStatus = 'settled',
  }) async {
    final db = await database.database;
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    late SettlementModel settlement;

    await db.transaction((txn) async {
      final tenancyRows = await txn.query(
        'tenancies',
        where: 'owner_id = ? AND tenancy_id = ?',
        whereArgs: <Object?>[ownerId, tenancyId],
        limit: 1,
      );
      if (tenancyRows.isEmpty) {
        throw const OccupancyException(OccupancyErrorCode.tenancyNotFound);
      }
      final tenancy = TenancyModel.fromMap(tenancyRows.first);
      if (!tenancy.isActive) {
        throw const OccupancyException(OccupancyErrorCode.alreadyCheckedOut);
      }

      // Compute pending rent without modifying/deleting any rent or payment records.
      final rentSumRows = await txn.rawQuery('''
        SELECT
          COALESCE((SELECT SUM(expected_amount_paise) FROM rent_records WHERE tenancy_id = ?), 0) AS billed,
          COALESCE((
            SELECT SUM(pa.allocated_amount_paise)
            FROM payment_allocations pa
            INNER JOIN rent_records rr ON rr.rent_id = pa.rent_id
            WHERE rr.tenancy_id = ?
          ), 0) AS paid
      ''', <Object?>[tenancyId, tenancyId]);
      final billed = (rentSumRows.first['billed'] as int?) ?? 0;
      final paid = (rentSumRows.first['paid'] as int?) ?? 0;
      final pendingRent = (billed - paid).clamp(0, billed);

      final depositRows = await txn.query(
        'deposits',
        where: 'owner_id = ? AND tenancy_id = ?',
        whereArgs: <Object?>[ownerId, tenancyId],
        limit: 1,
      );
      final depositReceived = depositRows.isEmpty
          ? 0
          : ((depositRows.first['received_amount_paise'] as int?) ?? 0);

      final breakdown = SettlementModel.calculate(
        depositReceivedPaise: depositReceived,
        validDeductionsPaise: validDeductionsPaise,
      );

      // 1. Close active room allocations.
      await txn.update(
        'room_allocations',
        <String, Object?>{
          'is_active': 0,
          'end_date': checkoutDate,
          'updated_at': now,
        },
        where: 'owner_id = ? AND tenancy_id = ? AND is_active = 1',
        whereArgs: <Object?>[ownerId, tenancyId],
      );

      // 2. Close tenancy (preserving tenant profile & all transactions).
      await txn.update(
        'tenancies',
        <String, Object?>{
          'status': 'closed',
          'checkout_date': checkoutDate,
          'updated_at': now,
        },
        where: 'owner_id = ? AND tenancy_id = ?',
        whereArgs: <Object?>[ownerId, tenancyId],
      );

      // 3. Update deposit ledger & record deduction/refund transactions.
      if (depositRows.isNotEmpty) {
        final depositId = depositRows.first['deposit_id']! as String;
        await txn.update(
          'deposits',
          <String, Object?>{
            'deducted_amount_paise': breakdown.deductionPaise,
            'refunded_amount_paise': breakdown.refundAmountPaise,
            'status': 'settled',
            'updated_at': now,
          },
          where: 'deposit_id = ?',
          whereArgs: <Object?>[depositId],
        );

        if (breakdown.deductionPaise > 0) {
          await txn.insert('deposit_transactions', <String, Object?>{
            'txn_id': _uuid.v4(),
            'deposit_id': depositId,
            'owner_id': ownerId,
            'txn_type': 'deduction',
            'amount_paise': breakdown.deductionPaise,
            'txn_date': checkoutDate,
            'payment_method': refundMethod.dbValue,
            'reason': _nullIfBlank(deductionReason) ?? 'Checkout deduction',
            'notes': null,
            'created_at': now,
          });
        }

        if (breakdown.refundAmountPaise > 0) {
          await txn.insert('deposit_transactions', <String, Object?>{
            'txn_id': _uuid.v4(),
            'deposit_id': depositId,
            'owner_id': ownerId,
            'txn_type': 'refund',
            'amount_paise': breakdown.refundAmountPaise,
            'txn_date': refundDate,
            'payment_method': refundMethod.dbValue,
            'reason': 'Security deposit refund on checkout',
            'notes': null,
            'created_at': now,
          });
        }
      }

      // 4. Insert final settlement statement.
      settlement = SettlementModel(
        settlementId: _uuid.v4(),
        tenancyId: tenancyId,
        tenantId: tenancy.tenantId,
        propertyId: tenancy.propertyId,
        roomId: tenancy.roomId,
        ownerId: ownerId,
        checkoutDate: checkoutDate,
        leaveReason: _nullIfBlank(leaveReason),
        pendingRentPaise: pendingRent,
        depositReceivedPaise: breakdown.depositReceivedPaise,
        deductionPaise: breakdown.deductionPaise,
        deductionReason: _nullIfBlank(deductionReason),
        refundAmountPaise: breakdown.refundAmountPaise,
        refundDate: refundDate,
        refundMethod: refundMethod,
        status: settlementStatus,
        createdAt: now,
      );
      await txn.insert('settlements', settlement.toMap());
      await AppDatabase.enqueueSync(
        txn,
        ownerId: ownerId,
        entityType: 'settlement',
        entityId: settlement.settlementId,
        operation: 'upsert',
        payload: settlement.toMap(),
      );
    });

    return settlement;
  }

  static String? _nullIfBlank(String? value) {
    final trimmed = value?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }
}

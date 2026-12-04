import 'package:rent_management_app/core/constants/app_enums.dart';
import 'package:rent_management_app/database/local/app_database.dart';
import 'package:rent_management_app/features/tenants/data/tenant_repository.dart';
import 'package:rent_management_app/models/payment_model.dart';
import 'package:rent_management_app/models/rent_record_model.dart';
import 'package:rent_management_app/models/tenancy_model.dart';
import 'package:uuid/uuid.dart';

enum PaymentErrorCode {
  invalidAmount,
  tenancyNotFound,
  noPendingRentToAllocate,
  exceedsPendingRent,
  paymentNotFound,
  cannotReverseReversal,
  alreadyReversed,
}

class PaymentException implements Exception {
  const PaymentException(this.code);
  final PaymentErrorCode code;

  @override
  String toString() => 'PaymentException($code)';
}

class RentRecordSummary {
  const RentRecordSummary({
    required this.rentRecord,
    required this.tenantName,
    required this.tenantMobile,
    required this.propertyName,
    required this.roomNumber,
    required this.allocatedPaidPaise,
    required this.pendingPaise,
    required this.status,
  });

  final RentRecordModel rentRecord;
  final String tenantName;
  final String tenantMobile;
  final String propertyName;
  final String roomNumber;
  final int allocatedPaidPaise;
  final int pendingPaise;
  final RentPaymentStatus status;
}

class PaymentListItem {
  const PaymentListItem({
    required this.payment,
    required this.tenantName,
    required this.tenantMobile,
    required this.propertyName,
    required this.propertyAddress,
    required this.roomNumber,
    required this.isAlreadyReversed,
  });

  final PaymentModel payment;
  final String tenantName;
  final String tenantMobile;
  final String propertyName;
  final String propertyAddress;
  final String roomNumber;
  final bool isAlreadyReversed;
}

/// Financial breakdown strictly separating current-month figures from previous balances.
class PeriodRentSummary {
  const PeriodRentSummary({
    required this.currentMonthExpectedPaise,
    required this.currentMonthCollectedPaise,
    required this.currentMonthPendingPaise,
    required this.previousOutstandingPaise,
  });

  final int currentMonthExpectedPaise;
  final int currentMonthCollectedPaise;
  final int currentMonthPendingPaise;
  final int previousOutstandingPaise;

  int get totalOutstandingPaise =>
      currentMonthPendingPaise + previousOutstandingPaise;
}

/// Pure-Dart FIFO allocation planner for testing and transactional writes.
abstract final class PaymentAllocator {
  /// Plans allocations from [amountPaise] across [unpaidRentsOldestFirst].
  /// Each entry in [unpaidRentsOldestFirst] provides `(rentId, pendingPaise)`.
  static List<({String rentId, int allocatedPaise})> planAllocations({
    required int amountPaise,
    required List<({String rentId, int pendingPaise})> unpaidRentsOldestFirst,
  }) {
    if (amountPaise <= 0) {
      throw const PaymentException(PaymentErrorCode.invalidAmount);
    }
    final totalPending = unpaidRentsOldestFirst.fold<int>(
      0,
      (sum, item) => sum + (item.pendingPaise > 0 ? item.pendingPaise : 0),
    );
    if (totalPending <= 0) {
      throw const PaymentException(PaymentErrorCode.noPendingRentToAllocate);
    }
    if (amountPaise > totalPending) {
      throw const PaymentException(PaymentErrorCode.exceedsPendingRent);
    }

    var remaining = amountPaise;
    final allocations = <({String rentId, int allocatedPaise})>[];
    for (final item in unpaidRentsOldestFirst) {
      if (remaining <= 0) break;
      if (item.pendingPaise <= 0) continue;
      final chunk =
          remaining < item.pendingPaise ? remaining : item.pendingPaise;
      allocations.add((rentId: item.rentId, allocatedPaise: chunk));
      remaining -= chunk;
    }
    return allocations;
  }
}

/// Owner-isolated repository for monthly rent generation, payments, allocations, and reversals.
class RentPaymentRepository {
  RentPaymentRepository({required this.database});

  final AppDatabase database;
  static const Uuid _uuid = Uuid();

  /// Idempotently generates monthly rent records for tenancies overlapping [billingYear]/[billingMonth].
  /// Returns the count of newly created rent records (duplicates are skipped).
  Future<int> generateMonthlyRent({
    required String ownerId,
    required int billingMonth,
    required int billingYear,
    bool prorateMidMonth = true,
  }) async {
    final db = await database.database;
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    final monthStart = DateTime.utc(billingYear, billingMonth, 1)
        .millisecondsSinceEpoch;
    final daysInTarget = RentCalculator.daysInMonth(billingYear, billingMonth);
    final monthEnd = DateTime.utc(
      billingYear,
      billingMonth,
      daysInTarget,
      23,
      59,
      59,
    ).millisecondsSinceEpoch;

    // Fetch all tenancies for this owner that overlap the target month.
    final tenancyRows = await db.query(
      'tenancies',
      where:
          'owner_id = ? AND joining_date <= ? AND (checkout_date IS NULL OR checkout_date >= ?)',
      whereArgs: <Object?>[ownerId, monthEnd, monthStart],
    );

    var createdCount = 0;

    await db.transaction((txn) async {
      for (final row in tenancyRows) {
        final tenancy = TenancyModel.fromMap(row);
        final existing = await txn.query(
          'rent_records',
          columns: <String>['rent_id'],
          where:
              'tenancy_id = ? AND billing_month = ? AND billing_year = ?',
          whereArgs: <Object?>[tenancy.tenancyId, billingMonth, billingYear],
          limit: 1,
        );
        if (existing.isNotEmpty) continue;

        final calc = RentCalculator.calculateMonthlyRent(
          monthlyRentPaise: tenancy.agreedRentPaise,
          billingYear: billingYear,
          billingMonth: billingMonth,
          joiningDateEpochMs: tenancy.joiningDate,
          checkoutDateEpochMs: tenancy.checkoutDate,
          prorateMidMonth: prorateMidMonth,
        );

        final dueDate = RentCalculator.computeDueDateEpochMs(
          billingYear: billingYear,
          billingMonth: billingMonth,
          dueDay: tenancy.rentDueDay,
        );

        final record = RentRecordModel(
          rentId: _uuid.v4(),
          tenancyId: tenancy.tenancyId,
          tenantId: tenancy.tenantId,
          propertyId: tenancy.propertyId,
          roomId: tenancy.roomId,
          ownerId: ownerId,
          billingMonth: billingMonth,
          billingYear: billingYear,
          expectedAmountPaise: calc.expectedPaise,
          dueDate: dueDate,
          isProrated: calc.isProrated,
          createdAt: now,
          updatedAt: now,
        );

        await txn.insert('rent_records', record.toMap());
        await AppDatabase.enqueueSync(
          txn,
          ownerId: ownerId,
          entityType: 'rent_record',
          entityId: record.rentId,
          operation: 'upsert',
          payload: record.toMap(),
        );
        createdCount++;
      }
    });

    return createdCount;
  }

  /// Updates an active tenancy's agreed monthly rent WITHOUT altering historical rent records.
  Future<void> updateTenancyAgreedRent({
    required String ownerId,
    required String tenancyId,
    required int newMonthlyRentPaise,
  }) async {
    if (newMonthlyRentPaise < 0) {
      throw const PaymentException(PaymentErrorCode.invalidAmount);
    }
    final db = await database.database;
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    await db.transaction((txn) async {
      final count = await txn.update(
        'tenancies',
        <String, Object?>{
          'agreed_rent_paise': newMonthlyRentPaise,
          'updated_at': now,
        },
        where: "owner_id = ? AND tenancy_id = ? AND status = 'active'",
        whereArgs: <Object?>[ownerId, tenancyId],
      );
      if (count == 0) {
        throw const PaymentException(PaymentErrorCode.tenancyNotFound);
      }
      await txn.update(
        'room_allocations',
        <String, Object?>{
          'rent_paise': newMonthlyRentPaise,
          'updated_at': now,
        },
        where: 'owner_id = ? AND tenancy_id = ? AND is_active = 1',
        whereArgs: <Object?>[ownerId, tenancyId],
      );
    });
  }

  Future<List<RentRecordSummary>> listRentRecords({
    required String ownerId,
    int? billingMonth,
    int? billingYear,
    String? propertyId,
    String? tenancyId,
    RentPaymentStatus? statusFilter,
  }) async {
    final db = await database.database;
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    final whereParts = <String>['rr.owner_id = ?'];
    final args = <Object?>[ownerId];

    if (billingMonth != null) {
      whereParts.add('rr.billing_month = ?');
      args.add(billingMonth);
    }
    if (billingYear != null) {
      whereParts.add('rr.billing_year = ?');
      args.add(billingYear);
    }
    if (propertyId != null) {
      whereParts.add('rr.property_id = ?');
      args.add(propertyId);
    }
    if (tenancyId != null) {
      whereParts.add('rr.tenancy_id = ?');
      args.add(tenancyId);
    }

    final rows = await db.rawQuery('''
      SELECT
        rr.*,
        t.full_name AS tenant_name,
        t.mobile_number AS tenant_mobile,
        p.name AS property_name,
        r.room_number AS room_number,
        COALESCE((
          SELECT SUM(pa.allocated_amount_paise)
          FROM payment_allocations pa
          WHERE pa.rent_id = rr.rent_id
        ), 0) AS allocated_paid_paise
      FROM rent_records rr
      INNER JOIN tenants t ON t.tenant_id = rr.tenant_id
      INNER JOIN properties p ON p.property_id = rr.property_id
      INNER JOIN rooms r ON r.room_id = rr.room_id
      WHERE ${whereParts.join(' AND ')}
      ORDER BY rr.billing_year DESC, rr.billing_month DESC, t.full_name ASC
    ''', args);

    final summaries = rows.map((row) {
      final record = RentRecordModel.fromMap(row);
      final paid = (row['allocated_paid_paise'] as int?) ?? 0;
      final clampedPaid = paid < 0 ? 0 : paid;
      final pending = (record.expectedAmountPaise - clampedPaid)
          .clamp(0, record.expectedAmountPaise);
      final status = TenantRepository.computePaymentStatus(
        expectedPaise: record.expectedAmountPaise,
        receivedPaise: clampedPaid,
        earliestUnpaidDueDate: pending > 0 ? record.dueDate : null,
        nowEpochMs: now,
      );

      return RentRecordSummary(
        rentRecord: record,
        tenantName: row['tenant_name']! as String,
        tenantMobile: row['tenant_mobile']! as String,
        propertyName: row['property_name']! as String,
        roomNumber: row['room_number']! as String,
        allocatedPaidPaise: clampedPaid,
        pendingPaise: pending,
        status: status,
      );
    }).toList();

    if (statusFilter == null) return summaries;
    return summaries.where((s) => s.status == statusFilter).toList();
  }

  /// Computes separated current-month vs previous-months outstanding totals.
  Future<PeriodRentSummary> getPeriodSummary({
    required String ownerId,
    required int billingMonth,
    required int billingYear,
    String? propertyId,
  }) async {
    final db = await database.database;
    final propFilter = propertyId != null ? ' AND rr.property_id = ?' : '';
    final args = <Object?>[ownerId, ?propertyId];

    final rows = await db.rawQuery('''
      SELECT
        rr.billing_month,
        rr.billing_year,
        rr.expected_amount_paise,
        COALESCE((
          SELECT SUM(pa.allocated_amount_paise)
          FROM payment_allocations pa
          WHERE pa.rent_id = rr.rent_id
        ), 0) AS paid_paise
      FROM rent_records rr
      WHERE rr.owner_id = ? $propFilter
    ''', args);

    var curExpected = 0;
    var curCollected = 0;
    var curPending = 0;
    var prevOutstanding = 0;

    for (final row in rows) {
      final y = row['billing_year']! as int;
      final m = row['billing_month']! as int;
      final exp = (row['expected_amount_paise'] as int?) ?? 0;
      final paidRaw = (row['paid_paise'] as int?) ?? 0;
      final paid = paidRaw < 0 ? 0 : (paidRaw > exp ? exp : paidRaw);
      final pending = (exp - paid).clamp(0, exp);

      if (y == billingYear && m == billingMonth) {
        curExpected += exp;
        curCollected += paid;
        curPending += pending;
      } else if (y < billingYear || (y == billingYear && m < billingMonth)) {
        prevOutstanding += pending;
      }
    }

    return PeriodRentSummary(
      currentMonthExpectedPaise: curExpected,
      currentMonthCollectedPaise: curCollected,
      currentMonthPendingPaise: curPending,
      previousOutstandingPaise: prevOutstanding,
    );
  }

  /// Records a payment transaction and allocates it to [targetRentId] or FIFO oldest unpaid rents.
  Future<PaymentModel> recordPayment({
    required String ownerId,
    required String tenancyId,
    required int amountPaise,
    required int paymentDateEpochMs,
    required PaymentMethod paymentMethod,
    String? targetRentId,
    String? transactionRef,
    String? notes,
  }) async {
    if (amountPaise <= 0) {
      throw const PaymentException(PaymentErrorCode.invalidAmount);
    }

    final db = await database.database;
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    final paymentDt = DateTime.fromMillisecondsSinceEpoch(
      paymentDateEpochMs,
      isUtc: true,
    );

    late PaymentModel createdPayment;

    await db.transaction((txn) async {
      final tenancyRows = await txn.query(
        'tenancies',
        where: 'owner_id = ? AND tenancy_id = ?',
        whereArgs: <Object?>[ownerId, tenancyId],
        limit: 1,
      );
      if (tenancyRows.isEmpty) {
        throw const PaymentException(PaymentErrorCode.tenancyNotFound);
      }
      final tenancy = TenancyModel.fromMap(tenancyRows.first);

      final rentWhere = targetRentId != null
          ? 'rr.owner_id = ? AND rr.tenancy_id = ? AND rr.rent_id = ?'
          : 'rr.owner_id = ? AND rr.tenancy_id = ?';
      final rentArgs = targetRentId != null
          ? <Object?>[ownerId, tenancyId, targetRentId]
          : <Object?>[ownerId, tenancyId];

      final rentRows = await txn.rawQuery('''
        SELECT
          rr.rent_id,
          rr.expected_amount_paise,
          COALESCE((
            SELECT SUM(pa.allocated_amount_paise)
            FROM payment_allocations pa
            WHERE pa.rent_id = rr.rent_id
          ), 0) AS paid_paise
        FROM rent_records rr
        WHERE $rentWhere
        ORDER BY rr.billing_year ASC, rr.billing_month ASC
      ''', rentArgs);

      final unpaidQueue = rentRows.map((r) {
        final exp = (r['expected_amount_paise'] as int?) ?? 0;
        final paid = (r['paid_paise'] as int?) ?? 0;
        return (
          rentId: r['rent_id']! as String,
          pendingPaise: (exp - paid).clamp(0, exp),
        );
      }).where((item) => item.pendingPaise > 0).toList();

      final plan = PaymentAllocator.planAllocations(
        amountPaise: amountPaise,
        unpaidRentsOldestFirst: unpaidQueue,
      );

      final paymentId = _uuid.v4();
      final ym =
          '${paymentDt.year}${paymentDt.month.toString().padLeft(2, '0')}';
      final shortCode = paymentId.substring(0, 6).toUpperCase();
      final receiptNumber = 'RCP-$ym-$shortCode';

      createdPayment = PaymentModel(
        paymentId: paymentId,
        tenancyId: tenancyId,
        tenantId: tenancy.tenantId,
        propertyId: tenancy.propertyId,
        roomId: tenancy.roomId,
        ownerId: ownerId,
        amountPaise: amountPaise,
        paymentDate: paymentDateEpochMs,
        paymentMonth: paymentDt.month,
        paymentYear: paymentDt.year,
        paymentMethod: paymentMethod,
        transactionRef: _nullIfBlank(transactionRef),
        entryType: 'payment',
        receiptNumber: receiptNumber,
        notes: _nullIfBlank(notes),
        createdAt: now,
      );

      await txn.insert('payments', createdPayment.toMap());
      await AppDatabase.enqueueSync(
        txn,
        ownerId: ownerId,
        entityType: 'payment',
        entityId: paymentId,
        operation: 'upsert',
        payload: createdPayment.toMap(),
      );

      for (final item in plan) {
        final alloc = PaymentAllocationModel(
          allocationId: _uuid.v4(),
          paymentId: paymentId,
          rentId: item.rentId,
          ownerId: ownerId,
          allocatedAmountPaise: item.allocatedPaise,
          createdAt: now,
        );
        await txn.insert('payment_allocations', alloc.toMap());
        await AppDatabase.enqueueSync(
          txn,
          ownerId: ownerId,
          entityType: 'payment_allocation',
          entityId: alloc.allocationId,
          operation: 'upsert',
          payload: alloc.toMap(),
        );
      }
    });

    return createdPayment;
  }

  /// Appends a reversal transaction & negative allocations without altering the original payment row.
  Future<PaymentModel> reversePayment({
    required String ownerId,
    required String originalPaymentId,
    String? reason,
  }) async {
    final db = await database.database;
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    final dt = DateTime.fromMillisecondsSinceEpoch(now, isUtc: true);
    late PaymentModel reversal;

    await db.transaction((txn) async {
      final origRows = await txn.query(
        'payments',
        where: 'owner_id = ? AND payment_id = ?',
        whereArgs: <Object?>[ownerId, originalPaymentId],
        limit: 1,
      );
      if (origRows.isEmpty) {
        throw const PaymentException(PaymentErrorCode.paymentNotFound);
      }
      final original = PaymentModel.fromMap(origRows.first);
      if (original.isReversal) {
        throw const PaymentException(PaymentErrorCode.cannotReverseReversal);
      }

      final existingRev = await txn.query(
        'payments',
        columns: <String>['payment_id'],
        where:
            "owner_id = ? AND related_payment_id = ? AND entry_type = 'reversal'",
        whereArgs: <Object?>[ownerId, originalPaymentId],
        limit: 1,
      );
      if (existingRev.isNotEmpty) {
        throw const PaymentException(PaymentErrorCode.alreadyReversed);
      }

      final revId = _uuid.v4();
      reversal = PaymentModel(
        paymentId: revId,
        tenancyId: original.tenancyId,
        tenantId: original.tenantId,
        propertyId: original.propertyId,
        roomId: original.roomId,
        ownerId: ownerId,
        amountPaise: -original.amountPaise,
        paymentDate: now,
        paymentMonth: dt.month,
        paymentYear: dt.year,
        paymentMethod: original.paymentMethod,
        transactionRef: original.receiptNumber,
        entryType: 'reversal',
        relatedPaymentId: original.paymentId,
        receiptNumber: 'REV-${original.receiptNumber}',
        notes: _nullIfBlank(reason) ?? 'Payment reversal',
        createdAt: now,
      );

      await txn.insert('payments', reversal.toMap());
      await AppDatabase.enqueueSync(
        txn,
        ownerId: ownerId,
        entityType: 'payment',
        entityId: revId,
        operation: 'upsert',
        payload: reversal.toMap(),
      );

      final origAllocs = await txn.query(
        'payment_allocations',
        where: 'owner_id = ? AND payment_id = ?',
        whereArgs: <Object?>[ownerId, originalPaymentId],
      );
      for (final row in origAllocs) {
        final origAlloc = PaymentAllocationModel.fromMap(row);
        final revAlloc = PaymentAllocationModel(
          allocationId: _uuid.v4(),
          paymentId: revId,
          rentId: origAlloc.rentId,
          ownerId: ownerId,
          allocatedAmountPaise: -origAlloc.allocatedAmountPaise,
          createdAt: now,
        );
        await txn.insert('payment_allocations', revAlloc.toMap());
        await AppDatabase.enqueueSync(
          txn,
          ownerId: ownerId,
          entityType: 'payment_allocation',
          entityId: revAlloc.allocationId,
          operation: 'upsert',
          payload: revAlloc.toMap(),
        );
      }
    });

    return reversal;
  }

  Future<List<PaymentListItem>> listPayments({
    required String ownerId,
    String? propertyId,
    String? tenancyId,
    int? paymentMonth,
    int? paymentYear,
  }) async {
    final db = await database.database;
    final whereParts = <String>['py.owner_id = ?'];
    final args = <Object?>[ownerId];

    if (propertyId != null) {
      whereParts.add('py.property_id = ?');
      args.add(propertyId);
    }
    if (tenancyId != null) {
      whereParts.add('py.tenancy_id = ?');
      args.add(tenancyId);
    }
    if (paymentMonth != null) {
      whereParts.add('py.payment_month = ?');
      args.add(paymentMonth);
    }
    if (paymentYear != null) {
      whereParts.add('py.payment_year = ?');
      args.add(paymentYear);
    }

    final rows = await db.rawQuery('''
      SELECT
        py.*,
        t.full_name AS tenant_name,
        t.mobile_number AS tenant_mobile,
        p.name AS property_name,
        p.address || ', ' || p.city AS property_address,
        r.room_number AS room_number,
        EXISTS(
          SELECT 1 FROM payments rev
          WHERE rev.related_payment_id = py.payment_id AND rev.entry_type = 'reversal'
        ) AS is_reversed
      FROM payments py
      INNER JOIN tenants t ON t.tenant_id = py.tenant_id
      INNER JOIN properties p ON p.property_id = py.property_id
      INNER JOIN rooms r ON r.room_id = py.room_id
      WHERE ${whereParts.join(' AND ')}
      ORDER BY py.payment_date DESC, py.created_at DESC
    ''', args);

    return rows
        .map(
          (r) => PaymentListItem(
            payment: PaymentModel.fromMap(r),
            tenantName: r['tenant_name']! as String,
            tenantMobile: r['tenant_mobile']! as String,
            propertyName: r['property_name']! as String,
            propertyAddress: r['property_address']! as String,
            roomNumber: r['room_number']! as String,
            isAlreadyReversed: ((r['is_reversed'] as int?) ?? 0) == 1,
          ),
        )
        .toList();
  }

  static String? _nullIfBlank(String? value) {
    final trimmed = value?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }
}

import 'package:intl/intl.dart';
import 'package:rent_management_app/core/constants/app_enums.dart';
import 'package:rent_management_app/core/utils/money_utils.dart';
import 'package:rent_management_app/database/local/app_database.dart';
import 'package:rent_management_app/features/tenants/data/tenant_repository.dart';

/// All 16 required business reports.
enum ReportType {
  monthlyRentCollection,
  yearlyRentCollection,
  paidRent,
  unpaidRent,
  partialPayment,
  overdueRent,
  tenantWiseRent,
  propertyWiseCollection,
  roomWiseCollection,
  outstandingBalance,
  securityDeposit,
  expense,
  checkIn,
  checkOut,
  tenantHistory,
  finalSettlement,
}

class ReportFilter {
  const ReportFilter({
    this.propertyId,
    this.buildingId,
    this.floorId,
    this.roomId,
    this.tenantId,
    this.month,
    this.year,
    this.startDateEpochMs,
    this.endDateEpochMs,
    this.paymentStatus,
  });

  final String? propertyId;
  final String? buildingId;
  final String? floorId;
  final String? roomId;
  final String? tenantId;
  final int? month;
  final int? year;
  final int? startDateEpochMs;
  final int? endDateEpochMs;
  final RentPaymentStatus? paymentStatus;

  ReportFilter copyWith({
    String? propertyId,
    bool clearProperty = false,
    String? buildingId,
    bool clearBuilding = false,
    String? floorId,
    bool clearFloor = false,
    String? roomId,
    bool clearRoom = false,
    String? tenantId,
    bool clearTenant = false,
    int? month,
    bool clearMonth = false,
    int? year,
    bool clearYear = false,
    int? startDateEpochMs,
    bool clearStartDate = false,
    int? endDateEpochMs,
    bool clearEndDate = false,
    RentPaymentStatus? paymentStatus,
    bool clearPaymentStatus = false,
  }) {
    return ReportFilter(
      propertyId: clearProperty ? null : (propertyId ?? this.propertyId),
      buildingId: clearBuilding ? null : (buildingId ?? this.buildingId),
      floorId: clearFloor ? null : (floorId ?? this.floorId),
      roomId: clearRoom ? null : (roomId ?? this.roomId),
      tenantId: clearTenant ? null : (tenantId ?? this.tenantId),
      month: clearMonth ? null : (month ?? this.month),
      year: clearYear ? null : (year ?? this.year),
      startDateEpochMs: clearStartDate
          ? null
          : (startDateEpochMs ?? this.startDateEpochMs),
      endDateEpochMs:
          clearEndDate ? null : (endDateEpochMs ?? this.endDateEpochMs),
      paymentStatus:
          clearPaymentStatus ? null : (paymentStatus ?? this.paymentStatus),
    );
  }
}

class ReportTableData {
  const ReportTableData({
    required this.reportType,
    required this.columns,
    required this.rows,
    required this.summaryTotals,
  });

  final ReportType reportType;
  final List<String> columns;
  final List<List<String>> rows;
  final Map<String, String> summaryTotals;
}

/// Owner-isolated query engine producing all 16 filterable reports.
class ReportsRepository {
  ReportsRepository({required this.database});

  final AppDatabase database;

  Future<ReportTableData> generateReport({
    required String ownerId,
    required ReportType type,
    required ReportFilter filter,
  }) async {
    switch (type) {
      case ReportType.monthlyRentCollection:
      case ReportType.yearlyRentCollection:
      case ReportType.paidRent:
      case ReportType.unpaidRent:
      case ReportType.partialPayment:
      case ReportType.overdueRent:
      case ReportType.outstandingBalance:
        return _buildRentStatusReport(
          ownerId: ownerId,
          type: type,
          filter: filter,
        );
      case ReportType.tenantWiseRent:
        return _buildTenantWiseReport(ownerId: ownerId, filter: filter);
      case ReportType.propertyWiseCollection:
        return _buildPropertyWiseReport(ownerId: ownerId, filter: filter);
      case ReportType.roomWiseCollection:
        return _buildRoomWiseReport(ownerId: ownerId, filter: filter);
      case ReportType.securityDeposit:
        return _buildDepositReport(ownerId: ownerId, filter: filter);
      case ReportType.expense:
        return _buildExpenseReport(ownerId: ownerId, filter: filter);
      case ReportType.checkIn:
      case ReportType.checkOut:
      case ReportType.tenantHistory:
        return _buildTenancyLifecycleReport(
          ownerId: ownerId,
          type: type,
          filter: filter,
        );
      case ReportType.finalSettlement:
        return _buildSettlementReport(ownerId: ownerId, filter: filter);
    }
  }

  Future<ReportTableData> _buildRentStatusReport({
    required String ownerId,
    required ReportType type,
    required ReportFilter filter,
  }) async {
    final db = await database.database;
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    final where = <String>['rr.owner_id = ?'];
    final args = <Object?>[ownerId];

    _applyCommonRentFilters(where, args, filter);
    if (type == ReportType.monthlyRentCollection && filter.month != null) {
      where.add('rr.billing_month = ?');
      args.add(filter.month);
    }
    if ((type == ReportType.monthlyRentCollection ||
            type == ReportType.yearlyRentCollection) &&
        filter.year != null) {
      where.add('rr.billing_year = ?');
      args.add(filter.year);
    }

    final rows = await db.rawQuery('''
      SELECT
        rr.billing_month,
        rr.billing_year,
        rr.expected_amount_paise,
        rr.due_date,
        t.full_name AS tenant_name,
        t.mobile_number AS tenant_mobile,
        p.name AS property_name,
        r.room_number AS room_number,
        COALESCE((
          SELECT SUM(pa.allocated_amount_paise)
          FROM payment_allocations pa
          WHERE pa.rent_id = rr.rent_id
        ), 0) AS paid_paise
      FROM rent_records rr
      INNER JOIN tenants t ON t.tenant_id = rr.tenant_id
      INNER JOIN properties p ON p.property_id = rr.property_id
      INNER JOIN rooms r ON r.room_id = rr.room_id
      INNER JOIN tenancies tn ON tn.tenancy_id = rr.tenancy_id
      WHERE ${where.join(' AND ')}
      ORDER BY rr.billing_year DESC, rr.billing_month DESC, t.full_name ASC
    ''', args);

    final outRows = <List<String>>[];
    var sumExp = 0;
    var sumPaid = 0;
    var sumPending = 0;

    for (final row in rows) {
      final exp = (row['expected_amount_paise'] as int?) ?? 0;
      final paidRaw = (row['paid_paise'] as int?) ?? 0;
      final paid = paidRaw < 0 ? 0 : paidRaw;
      final pending = (exp - paid).clamp(0, exp);
      final dueDate = row['due_date']! as int;
      final status = TenantRepository.computePaymentStatus(
        expectedPaise: exp,
        receivedPaise: paid,
        earliestUnpaidDueDate: pending > 0 ? dueDate : null,
        nowEpochMs: now,
      );

      if (!_matchesRentReportType(type, status, filter.paymentStatus)) {
        continue;
      }

      sumExp += exp;
      sumPaid += paid;
      sumPending += pending;

      final period = DateFormat.yMMM().format(
        DateTime(row['billing_year']! as int, row['billing_month']! as int),
      );

      outRows.add(<String>[
        row['tenant_name']! as String,
        row['tenant_mobile']! as String,
        row['property_name']! as String,
        row['room_number']! as String,
        period,
        MoneyUtils.formatPaise(exp),
        MoneyUtils.formatPaise(paid),
        MoneyUtils.formatPaise(pending),
        status.name.toUpperCase(),
      ]);
    }

    return ReportTableData(
      reportType: type,
      columns: const <String>[
        'Tenant',
        'Mobile',
        'Property',
        'Room',
        'Period',
        'Expected',
        'Received',
        'Pending',
        'Status',
      ],
      rows: outRows,
      summaryTotals: <String, String>{
        'Expected': MoneyUtils.formatPaise(sumExp),
        'Received': MoneyUtils.formatPaise(sumPaid),
        'Pending': MoneyUtils.formatPaise(sumPending),
      },
    );
  }

  Future<ReportTableData> _buildTenantWiseReport({
    required String ownerId,
    required ReportFilter filter,
  }) async {
    final db = await database.database;
    final where = <String>['rr.owner_id = ?'];
    final args = <Object?>[ownerId];
    _applyCommonRentFilters(where, args, filter);

    final rows = await db.rawQuery('''
      SELECT
        t.full_name AS tenant_name,
        t.mobile_number AS tenant_mobile,
        p.name AS property_name,
        r.room_number AS room_number,
        COALESCE(SUM(rr.expected_amount_paise), 0) AS expected_paise,
        COALESCE(SUM((
          SELECT COALESCE(SUM(pa.allocated_amount_paise), 0)
          FROM payment_allocations pa WHERE pa.rent_id = rr.rent_id
        )), 0) AS paid_paise
      FROM rent_records rr
      INNER JOIN tenants t ON t.tenant_id = rr.tenant_id
      INNER JOIN properties p ON p.property_id = rr.property_id
      INNER JOIN rooms r ON r.room_id = rr.room_id
      INNER JOIN tenancies tn ON tn.tenancy_id = rr.tenancy_id
      WHERE ${where.join(' AND ')}
      GROUP BY t.tenant_id, p.property_id, r.room_id
      ORDER BY t.full_name ASC
    ''', args);

    return _aggregateSummaryRows(
      type: ReportType.tenantWiseRent,
      rows: rows,
      columns: const <String>[
        'Tenant',
        'Mobile',
        'Property',
        'Room',
        'Expected',
        'Received',
        'Pending',
      ],
      rowMapper: (r, exp, paid, pending) => <String>[
        r['tenant_name']! as String,
        r['tenant_mobile']! as String,
        r['property_name']! as String,
        r['room_number']! as String,
        MoneyUtils.formatPaise(exp),
        MoneyUtils.formatPaise(paid),
        MoneyUtils.formatPaise(pending),
      ],
    );
  }

  Future<ReportTableData> _buildPropertyWiseReport({
    required String ownerId,
    required ReportFilter filter,
  }) async {
    final db = await database.database;
    final where = <String>['rr.owner_id = ?'];
    final args = <Object?>[ownerId];
    _applyCommonRentFilters(where, args, filter);

    final rows = await db.rawQuery('''
      SELECT
        p.name AS property_name,
        p.city AS city,
        COALESCE(SUM(rr.expected_amount_paise), 0) AS expected_paise,
        COALESCE(SUM((
          SELECT COALESCE(SUM(pa.allocated_amount_paise), 0)
          FROM payment_allocations pa WHERE pa.rent_id = rr.rent_id
        )), 0) AS paid_paise
      FROM rent_records rr
      INNER JOIN properties p ON p.property_id = rr.property_id
      INNER JOIN rooms r ON r.room_id = rr.room_id
      INNER JOIN tenancies tn ON tn.tenancy_id = rr.tenancy_id
      WHERE ${where.join(' AND ')}
      GROUP BY p.property_id
      ORDER BY p.name ASC
    ''', args);

    return _aggregateSummaryRows(
      type: ReportType.propertyWiseCollection,
      rows: rows,
      columns: const <String>[
        'Property',
        'City',
        'Expected',
        'Received',
        'Pending',
      ],
      rowMapper: (r, exp, paid, pending) => <String>[
        r['property_name']! as String,
        r['city']! as String,
        MoneyUtils.formatPaise(exp),
        MoneyUtils.formatPaise(paid),
        MoneyUtils.formatPaise(pending),
      ],
    );
  }

  Future<ReportTableData> _buildRoomWiseReport({
    required String ownerId,
    required ReportFilter filter,
  }) async {
    final db = await database.database;
    final where = <String>['rr.owner_id = ?'];
    final args = <Object?>[ownerId];
    _applyCommonRentFilters(where, args, filter);

    final rows = await db.rawQuery('''
      SELECT
        p.name AS property_name,
        f.floor_name AS floor_name,
        r.room_number AS room_number,
        COALESCE(SUM(rr.expected_amount_paise), 0) AS expected_paise,
        COALESCE(SUM((
          SELECT COALESCE(SUM(pa.allocated_amount_paise), 0)
          FROM payment_allocations pa WHERE pa.rent_id = rr.rent_id
        )), 0) AS paid_paise
      FROM rent_records rr
      INNER JOIN properties p ON p.property_id = rr.property_id
      INNER JOIN rooms r ON r.room_id = rr.room_id
      INNER JOIN floors f ON f.floor_id = r.floor_id
      INNER JOIN tenancies tn ON tn.tenancy_id = rr.tenancy_id
      WHERE ${where.join(' AND ')}
      GROUP BY r.room_id
      ORDER BY p.name ASC, r.room_number ASC
    ''', args);

    return _aggregateSummaryRows(
      type: ReportType.roomWiseCollection,
      rows: rows,
      columns: const <String>[
        'Property',
        'Floor',
        'Room',
        'Expected',
        'Received',
        'Pending',
      ],
      rowMapper: (r, exp, paid, pending) => <String>[
        r['property_name']! as String,
        r['floor_name']! as String,
        r['room_number']! as String,
        MoneyUtils.formatPaise(exp),
        MoneyUtils.formatPaise(paid),
        MoneyUtils.formatPaise(pending),
      ],
    );
  }

  Future<ReportTableData> _buildDepositReport({
    required String ownerId,
    required ReportFilter filter,
  }) async {
    final db = await database.database;
    final where = <String>['d.owner_id = ?'];
    final args = <Object?>[ownerId];
    if (filter.propertyId != null) {
      where.add('d.property_id = ?');
      args.add(filter.propertyId);
    }
    if (filter.roomId != null) {
      where.add('d.room_id = ?');
      args.add(filter.roomId);
    }
    if (filter.tenantId != null) {
      where.add('d.tenant_id = ?');
      args.add(filter.tenantId);
    }

    final rows = await db.rawQuery('''
      SELECT
        t.full_name AS tenant_name,
        t.mobile_number AS tenant_mobile,
        p.name AS property_name,
        r.room_number AS room_number,
        d.expected_amount_paise,
        d.received_amount_paise,
        d.deducted_amount_paise,
        d.refunded_amount_paise,
        d.status
      FROM deposits d
      INNER JOIN tenants t ON t.tenant_id = d.tenant_id
      INNER JOIN properties p ON p.property_id = d.property_id
      INNER JOIN rooms r ON r.room_id = d.room_id
      WHERE ${where.join(' AND ')}
      ORDER BY t.full_name ASC
    ''', args);

    var totalHeld = 0;
    final out = <List<String>>[];
    for (final r in rows) {
      final rec = (r['received_amount_paise'] as int?) ?? 0;
      final ded = (r['deducted_amount_paise'] as int?) ?? 0;
      final ref = (r['refunded_amount_paise'] as int?) ?? 0;
      final held = (rec - ded - ref).clamp(0, rec);
      totalHeld += held;
      out.add(<String>[
        r['tenant_name']! as String,
        r['tenant_mobile']! as String,
        r['property_name']! as String,
        r['room_number']! as String,
        MoneyUtils.formatPaise((r['expected_amount_paise'] as int?) ?? 0),
        MoneyUtils.formatPaise(rec),
        MoneyUtils.formatPaise(held),
        (r['status'] as String?) ?? 'pending',
      ]);
    }

    return ReportTableData(
      reportType: ReportType.securityDeposit,
      columns: const <String>[
        'Tenant',
        'Mobile',
        'Property',
        'Room',
        'Expected',
        'Received',
        'Held',
        'Status',
      ],
      rows: out,
      summaryTotals: <String, String>{
        'Held': MoneyUtils.formatPaise(totalHeld),
      },
    );
  }

  Future<ReportTableData> _buildExpenseReport({
    required String ownerId,
    required ReportFilter filter,
  }) async {
    final db = await database.database;
    final where = <String>['e.owner_id = ?'];
    final args = <Object?>[ownerId];
    if (filter.propertyId != null) {
      where.add('e.property_id = ?');
      args.add(filter.propertyId);
    }
    if (filter.roomId != null) {
      where.add('e.room_id = ?');
      args.add(filter.roomId);
    }
    if (filter.startDateEpochMs != null && filter.endDateEpochMs != null) {
      where.add('e.expense_date BETWEEN ? AND ?');
      args.add(filter.startDateEpochMs);
      args.add(filter.endDateEpochMs);
    } else if (filter.year != null && filter.month != null) {
      final s = DateTime.utc(filter.year!, filter.month!, 1)
          .millisecondsSinceEpoch;
      final e = DateTime.utc(filter.year!, filter.month! + 1, 0, 23, 59, 59)
          .millisecondsSinceEpoch;
      where.add('e.expense_date BETWEEN ? AND ?');
      args.add(s);
      args.add(e);
    } else if (filter.year != null) {
      final s = DateTime.utc(filter.year!, 1, 1).millisecondsSinceEpoch;
      final e =
          DateTime.utc(filter.year!, 12, 31, 23, 59, 59).millisecondsSinceEpoch;
      where.add('e.expense_date BETWEEN ? AND ?');
      args.add(s);
      args.add(e);
    }

    final rows = await db.rawQuery('''
      SELECT
        e.title,
        e.category,
        e.amount_paise,
        e.expense_date,
        e.payment_method,
        p.name AS property_name,
        COALESCE(r.room_number, '-') AS room_number
      FROM expenses e
      INNER JOIN properties p ON p.property_id = e.property_id
      LEFT JOIN rooms r ON r.room_id = e.room_id
      WHERE ${where.join(' AND ')}
      ORDER BY e.expense_date DESC
    ''', args);

    var total = 0;
    final out = <List<String>>[];
    for (final r in rows) {
      final amt = (r['amount_paise'] as int?) ?? 0;
      total += amt;
      out.add(<String>[
        DateFormat.yMMMd().format(
          DateTime.fromMillisecondsSinceEpoch(r['expense_date']! as int),
        ),
        r['title']! as String,
        r['category']! as String,
        r['property_name']! as String,
        r['room_number']! as String,
        r['payment_method']! as String,
        MoneyUtils.formatPaise(amt),
      ]);
    }

    return ReportTableData(
      reportType: ReportType.expense,
      columns: const <String>[
        'Date',
        'Title',
        'Category',
        'Property',
        'Room',
        'Method',
        'Amount',
      ],
      rows: out,
      summaryTotals: <String, String>{
        'Total Expenses': MoneyUtils.formatPaise(total),
      },
    );
  }

  Future<ReportTableData> _buildTenancyLifecycleReport({
    required String ownerId,
    required ReportType type,
    required ReportFilter filter,
  }) async {
    final db = await database.database;
    final where = <String>['tn.owner_id = ?'];
    final args = <Object?>[ownerId];
    if (filter.propertyId != null) {
      where.add('tn.property_id = ?');
      args.add(filter.propertyId);
    }
    if (filter.floorId != null) {
      where.add('tn.floor_id = ?');
      args.add(filter.floorId);
    }
    if (filter.roomId != null) {
      where.add('tn.room_id = ?');
      args.add(filter.roomId);
    }
    if (filter.tenantId != null) {
      where.add('tn.tenant_id = ?');
      args.add(filter.tenantId);
    }
    if (type == ReportType.checkOut) {
      where.add("tn.status = 'closed' AND tn.checkout_date IS NOT NULL");
    }

    final rows = await db.rawQuery('''
      SELECT
        t.full_name AS tenant_name,
        t.mobile_number AS tenant_mobile,
        p.name AS property_name,
        r.room_number AS room_number,
        tn.joining_date,
        tn.checkout_date,
        tn.agreed_rent_paise,
        tn.status
      FROM tenancies tn
      INNER JOIN tenants t ON t.tenant_id = tn.tenant_id
      INNER JOIN properties p ON p.property_id = tn.property_id
      INNER JOIN rooms r ON r.room_id = tn.room_id
      WHERE ${where.join(' AND ')}
      ORDER BY tn.joining_date DESC
    ''', args);

    final out = rows.map((r) {
      final joinStr = DateFormat.yMMMd().format(
        DateTime.fromMillisecondsSinceEpoch(r['joining_date']! as int),
      );
      final coEpoch = r['checkout_date'] as int?;
      final coStr = coEpoch != null
          ? DateFormat.yMMMd().format(
              DateTime.fromMillisecondsSinceEpoch(coEpoch),
            )
          : '-';
      return <String>[
        r['tenant_name']! as String,
        r['tenant_mobile']! as String,
        r['property_name']! as String,
        r['room_number']! as String,
        joinStr,
        coStr,
        MoneyUtils.formatPaise((r['agreed_rent_paise'] as int?) ?? 0),
        (r['status'] as String?) ?? 'active',
      ];
    }).toList();

    return ReportTableData(
      reportType: type,
      columns: const <String>[
        'Tenant',
        'Mobile',
        'Property',
        'Room',
        'Check-In',
        'Check-Out',
        'Rent/Mo',
        'Status',
      ],
      rows: out,
      summaryTotals: <String, String>{'Records': '${out.length}'},
    );
  }

  Future<ReportTableData> _buildSettlementReport({
    required String ownerId,
    required ReportFilter filter,
  }) async {
    final db = await database.database;
    final where = <String>['s.owner_id = ?'];
    final args = <Object?>[ownerId];
    if (filter.propertyId != null) {
      where.add('s.property_id = ?');
      args.add(filter.propertyId);
    }
    if (filter.tenantId != null) {
      where.add('s.tenant_id = ?');
      args.add(filter.tenantId);
    }

    final rows = await db.rawQuery('''
      SELECT
        t.full_name AS tenant_name,
        t.mobile_number AS tenant_mobile,
        p.name AS property_name,
        r.room_number AS room_number,
        s.checkout_date,
        s.pending_rent_paise,
        s.deposit_received_paise,
        s.deduction_paise,
        s.refund_amount_paise,
        s.status
      FROM settlements s
      INNER JOIN tenants t ON t.tenant_id = s.tenant_id
      INNER JOIN properties p ON p.property_id = s.property_id
      INNER JOIN rooms r ON r.room_id = s.room_id
      WHERE ${where.join(' AND ')}
      ORDER BY s.checkout_date DESC
    ''', args);

    var totalRefund = 0;
    final out = <List<String>>[];
    for (final r in rows) {
      final ref = (r['refund_amount_paise'] as int?) ?? 0;
      totalRefund += ref;
      out.add(<String>[
        r['tenant_name']! as String,
        r['tenant_mobile']! as String,
        r['property_name']! as String,
        r['room_number']! as String,
        DateFormat.yMMMd().format(
          DateTime.fromMillisecondsSinceEpoch(r['checkout_date']! as int),
        ),
        MoneyUtils.formatPaise((r['pending_rent_paise'] as int?) ?? 0),
        MoneyUtils.formatPaise((r['deposit_received_paise'] as int?) ?? 0),
        MoneyUtils.formatPaise((r['deduction_paise'] as int?) ?? 0),
        MoneyUtils.formatPaise(ref),
      ]);
    }

    return ReportTableData(
      reportType: ReportType.finalSettlement,
      columns: const <String>[
        'Tenant',
        'Mobile',
        'Property',
        'Room',
        'Check-Out',
        'Pending Rent',
        'Deposit',
        'Deduction',
        'Refund',
      ],
      rows: out,
      summaryTotals: <String, String>{
        'Total Refunded': MoneyUtils.formatPaise(totalRefund),
      },
    );
  }

  void _applyCommonRentFilters(
    List<String> where,
    List<Object?> args,
    ReportFilter filter,
  ) {
    if (filter.propertyId != null) {
      where.add('rr.property_id = ?');
      args.add(filter.propertyId);
    }
    if (filter.buildingId != null) {
      where.add('tn.building_id = ?');
      args.add(filter.buildingId);
    }
    if (filter.floorId != null) {
      where.add('r.floor_id = ?');
      args.add(filter.floorId);
    }
    if (filter.roomId != null) {
      where.add('rr.room_id = ?');
      args.add(filter.roomId);
    }
    if (filter.tenantId != null) {
      where.add('rr.tenant_id = ?');
      args.add(filter.tenantId);
    }
    if (filter.startDateEpochMs != null && filter.endDateEpochMs != null) {
      where.add('rr.due_date BETWEEN ? AND ?');
      args.add(filter.startDateEpochMs);
      args.add(filter.endDateEpochMs);
    } else if (filter.month != null && filter.year != null) {
      where.add('rr.billing_month = ? AND rr.billing_year = ?');
      args.add(filter.month);
      args.add(filter.year);
    } else if (filter.year != null) {
      where.add('rr.billing_year = ?');
      args.add(filter.year);
    }
  }

  bool _matchesRentReportType(
    ReportType type,
    RentPaymentStatus actual,
    RentPaymentStatus? explicitFilter,
  ) {
    if (explicitFilter != null && actual != explicitFilter) {
      return false;
    }
    switch (type) {
      case ReportType.paidRent:
        return actual == RentPaymentStatus.paid;
      case ReportType.unpaidRent:
        return actual == RentPaymentStatus.unpaid;
      case ReportType.partialPayment:
        return actual == RentPaymentStatus.partial;
      case ReportType.overdueRent:
        return actual == RentPaymentStatus.overdue;
      case ReportType.outstandingBalance:
        return actual != RentPaymentStatus.paid;
      default:
        return true;
    }
  }

  ReportTableData _aggregateSummaryRows({
    required ReportType type,
    required List<Map<String, Object?>> rows,
    required List<String> columns,
    required List<String> Function(
      Map<String, Object?> row,
      int expected,
      int paid,
      int pending,
    ) rowMapper,
  }) {
    var sumExp = 0;
    var sumPaid = 0;
    var sumPending = 0;
    final out = <List<String>>[];
    for (final r in rows) {
      final exp = (r['expected_paise'] as int?) ?? 0;
      final paidRaw = (r['paid_paise'] as int?) ?? 0;
      final paid = paidRaw < 0 ? 0 : paidRaw;
      final pending = (exp - paid).clamp(0, exp);
      sumExp += exp;
      sumPaid += paid;
      sumPending += pending;
      out.add(rowMapper(r, exp, paid, pending));
    }
    return ReportTableData(
      reportType: type,
      columns: columns,
      rows: out,
      summaryTotals: <String, String>{
        'Expected': MoneyUtils.formatPaise(sumExp),
        'Received': MoneyUtils.formatPaise(sumPaid),
        'Pending': MoneyUtils.formatPaise(sumPending),
      },
    );
  }
}

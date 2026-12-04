import 'package:rent_management_app/core/constants/app_enums.dart';
import 'package:rent_management_app/database/local/app_database.dart';
import 'package:rent_management_app/features/payments/data/rent_payment_repository.dart';
import 'package:rent_management_app/models/tenant_model.dart';

class MonthlyChartPoint {
  const MonthlyChartPoint({
    required this.month,
    required this.year,
    required this.expectedPaise,
    required this.collectedPaise,
  });

  final int month;
  final int year;
  final int expectedPaise;
  final int collectedPaise;
}

class DashboardSnapshot {
  const DashboardSnapshot({
    required this.totalProperties,
    required this.totalBuildings,
    required this.totalFloors,
    required this.totalRooms,
    required this.totalCapacity,
    required this.occupiedRooms,
    required this.vacantRooms,
    required this.occupiedSlots,
    required this.activeTenants,
    required this.rentSummary,
    required this.depositsHeldPaise,
    required this.totalExpensesPaise,
    required this.monthlySeries,
    required this.yearlySeries,
    required this.recentPayments,
    required this.recentTenants,
    required this.upcomingDueRents,
    required this.overdueRents,
  });

  final int totalProperties;
  final int totalBuildings;
  final int totalFloors;
  final int totalRooms;
  final int totalCapacity;
  final int occupiedRooms;
  final int vacantRooms;
  final int occupiedSlots;
  final int activeTenants;
  final PeriodRentSummary rentSummary;
  final int depositsHeldPaise;
  final int totalExpensesPaise;
  final List<MonthlyChartPoint> monthlySeries;
  final List<MonthlyChartPoint> yearlySeries;
  final List<PaymentListItem> recentPayments;
  final List<TenantModel> recentTenants;
  final List<RentRecordSummary> upcomingDueRents;
  final List<RentRecordSummary> overdueRents;
}

/// Aggregates all live Dashboard KPIs, chart series, and alerts strictly scoped by owner.
class DashboardRepository {
  DashboardRepository({
    required this.database,
    required this.rentPaymentRepository,
  });

  final AppDatabase database;
  final RentPaymentRepository rentPaymentRepository;

  Future<DashboardSnapshot> loadSnapshot({
    required String ownerId,
    required int month,
    required int year,
    String? propertyId,
  }) async {
    final db = await database.database;
    final propFilter = propertyId != null ? ' AND property_id = ?' : '';
    final propArgs = <Object?>[ownerId, ?propertyId];

    // 1. Structural counts
    final propCount = await _scalarInt(
      db,
      propertyId != null
          ? "SELECT COUNT(*) FROM properties WHERE owner_id = ? AND property_id = ? AND status = 'active'"
          : "SELECT COUNT(*) FROM properties WHERE owner_id = ? AND status = 'active'",
      propArgs,
    );
    final buildingCount = await _scalarInt(
      db,
      'SELECT COUNT(*) FROM buildings WHERE owner_id = ? AND archived_at IS NULL $propFilter',
      propArgs,
    );
    final floorCount = await _scalarInt(
      db,
      'SELECT COUNT(*) FROM floors WHERE owner_id = ? AND archived_at IS NULL $propFilter',
      propArgs,
    );
    final roomRows = await db.rawQuery('''
      SELECT
        COUNT(*) AS total_rooms,
        COALESCE(SUM(max_capacity), 0) AS total_capacity
      FROM rooms
      WHERE owner_id = ? AND archived_at IS NULL $propFilter
    ''', propArgs);
    final totalRooms = (roomRows.first['total_rooms'] as int?) ?? 0;
    final totalCapacity = (roomRows.first['total_capacity'] as int?) ?? 0;

    final occupiedRooms = await _scalarInt(
      db,
      'SELECT COUNT(DISTINCT room_id) FROM room_allocations WHERE owner_id = ? AND is_active = 1 $propFilter',
      propArgs,
    );
    final occupiedSlots = await _scalarInt(
      db,
      'SELECT COUNT(*) FROM room_allocations WHERE owner_id = ? AND is_active = 1 $propFilter',
      propArgs,
    );
    final activeTenants = await _scalarInt(
      db,
      "SELECT COUNT(*) FROM tenancies WHERE owner_id = ? AND status = 'active' $propFilter",
      propArgs,
    );

    // 2. Rent financial breakdown (separated current month vs previous outstanding)
    final rentSummary = await rentPaymentRepository.getPeriodSummary(
      ownerId: ownerId,
      billingMonth: month,
      billingYear: year,
      propertyId: propertyId,
    );

    // 3. Security deposits held (held = received - refunded - deducted)
    final depRows = await db.rawQuery('''
      SELECT
        COALESCE(SUM(received_amount_paise - refunded_amount_paise - deducted_amount_paise), 0) AS held
      FROM deposits
      WHERE owner_id = ? $propFilter
    ''', propArgs);
    final depositsHeld = ((depRows.first['held'] as int?) ?? 0);

    // 4. Expenses for selected month/year & property
    final monthStart = DateTime.utc(year, month, 1).millisecondsSinceEpoch;
    final monthEnd = DateTime.utc(year, month + 1, 0, 23, 59, 59)
        .millisecondsSinceEpoch;
    final expRows = await db.rawQuery('''
      SELECT COALESCE(SUM(amount_paise), 0) AS total_exp
      FROM expenses
      WHERE owner_id = ? AND expense_date BETWEEN ? AND ? $propFilter
    ''', <Object?>[ownerId, monthStart, monthEnd, ?propertyId]);
    final totalExpenses = (expRows.first['total_exp'] as int?) ?? 0;

    // 5. Yearly 12-month series + last-6-month rolling series
    final yearlySeries = await _loadYearSeries(
      db,
      ownerId: ownerId,
      year: year,
      propertyId: propertyId,
    );
    final monthlySeries = await _loadRolling6Months(
      db,
      ownerId: ownerId,
      endMonth: month,
      endYear: year,
      propertyId: propertyId,
    );

    // 6. Recent payments, recent tenants, upcoming & overdue alerts
    final allPayments = await rentPaymentRepository.listPayments(
      ownerId: ownerId,
      propertyId: propertyId,
    );
    final recentPayments = allPayments.take(5).toList();

    final tenantRows = await db.query(
      'tenants',
      where: 'owner_id = ?',
      whereArgs: <Object?>[ownerId],
      orderBy: 'created_at DESC',
      limit: 5,
    );
    final recentTenants = tenantRows.map(TenantModel.fromMap).toList();

    final allRents = await rentPaymentRepository.listRentRecords(
      ownerId: ownerId,
      propertyId: propertyId,
    );
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    final sevenDaysLater = now + const Duration(days: 7).inMilliseconds;

    final overdueRents =
        allRents.where((r) => r.status == RentPaymentStatus.overdue).toList();
    final upcomingDueRents = allRents
        .where(
          (r) =>
              r.pendingPaise > 0 &&
              r.rentRecord.dueDate >= now &&
              r.rentRecord.dueDate <= sevenDaysLater,
        )
        .toList();

    return DashboardSnapshot(
      totalProperties: propCount,
      totalBuildings: buildingCount,
      totalFloors: floorCount,
      totalRooms: totalRooms,
      totalCapacity: totalCapacity,
      occupiedRooms: occupiedRooms,
      vacantRooms: (totalRooms - occupiedRooms).clamp(0, totalRooms),
      occupiedSlots: occupiedSlots,
      activeTenants: activeTenants,
      rentSummary: rentSummary,
      depositsHeldPaise: depositsHeld < 0 ? 0 : depositsHeld,
      totalExpensesPaise: totalExpenses,
      monthlySeries: monthlySeries,
      yearlySeries: yearlySeries,
      recentPayments: recentPayments,
      recentTenants: recentTenants,
      upcomingDueRents: upcomingDueRents,
      overdueRents: overdueRents,
    );
  }

  Future<List<MonthlyChartPoint>> _loadYearSeries(
    dynamic db, {
    required String ownerId,
    required int year,
    String? propertyId,
  }) async {
    final propFilter = propertyId != null ? ' AND rr.property_id = ?' : '';
    final rows = await db.rawQuery('''
      SELECT
        rr.billing_month,
        COALESCE(SUM(rr.expected_amount_paise), 0) AS expected_paise,
        COALESCE(SUM((
          SELECT COALESCE(SUM(pa.allocated_amount_paise), 0)
          FROM payment_allocations pa WHERE pa.rent_id = rr.rent_id
        )), 0) AS collected_paise
      FROM rent_records rr
      WHERE rr.owner_id = ? AND rr.billing_year = ? $propFilter
      GROUP BY rr.billing_month
    ''', <Object?>[ownerId, year, ?propertyId]) as List<Map<String, Object?>>;

    final byMonth = <int, ({int exp, int col})>{};
    for (final r in rows) {
      final m = r['billing_month']! as int;
      byMonth[m] = (
        exp: (r['expected_paise'] as int?) ?? 0,
        col: (r['collected_paise'] as int?) ?? 0,
      );
    }

    return List<MonthlyChartPoint>.generate(12, (i) {
      final m = i + 1;
      final d = byMonth[m];
      return MonthlyChartPoint(
        month: m,
        year: year,
        expectedPaise: d?.exp ?? 0,
        collectedPaise: d?.col ?? 0,
      );
    });
  }

  Future<List<MonthlyChartPoint>> _loadRolling6Months(
    dynamic db, {
    required String ownerId,
    required int endMonth,
    required int endYear,
    String? propertyId,
  }) async {
    final points = <MonthlyChartPoint>[];
    for (var offset = 5; offset >= 0; offset--) {
      final dt = DateTime.utc(endYear, endMonth - offset, 1);
      final propFilter = propertyId != null ? ' AND rr.property_id = ?' : '';
      final rows = await db.rawQuery('''
        SELECT
          COALESCE(SUM(rr.expected_amount_paise), 0) AS expected_paise,
          COALESCE(SUM((
            SELECT COALESCE(SUM(pa.allocated_amount_paise), 0)
            FROM payment_allocations pa WHERE pa.rent_id = rr.rent_id
          )), 0) AS collected_paise
        FROM rent_records rr
        WHERE rr.owner_id = ? AND rr.billing_year = ? AND rr.billing_month = ? $propFilter
      ''', <Object?>[ownerId, dt.year, dt.month, ?propertyId])
          as List<Map<String, Object?>>;
      points.add(
        MonthlyChartPoint(
          month: dt.month,
          year: dt.year,
          expectedPaise: (rows.first['expected_paise'] as int?) ?? 0,
          collectedPaise: (rows.first['collected_paise'] as int?) ?? 0,
        ),
      );
    }
    return points;
  }

  Future<int> _scalarInt(
    dynamic db,
    String sql,
    List<Object?> args,
  ) async {
    final rows = await db.rawQuery(sql, args) as List<Map<String, Object?>>;
    if (rows.isEmpty) return 0;
    return (rows.first.values.first as int?) ?? 0;
  }
}

/// Pure-Dart helper for monthly rent proration and due-date calculation in integer paise.
abstract final class RentCalculator {
  /// Returns the number of calendar days in [year]/[month] (month 1..12).
  static int daysInMonth(int year, int month) {
    return DateTime.utc(year, month + 1, 0).day;
  }

  /// Computes due date UTC epoch ms for [billingYear]/[billingMonth], clamped to month end.
  static int computeDueDateEpochMs({
    required int billingYear,
    required int billingMonth,
    required int dueDay,
  }) {
    final maxDay = daysInMonth(billingYear, billingMonth);
    final clampedDay = dueDay.clamp(1, maxDay);
    return DateTime.utc(billingYear, billingMonth, clampedDay, 23, 59, 59)
        .millisecondsSinceEpoch;
  }

  /// Calculates expected rent in integer paise for a billing month,
  /// optionally prorating for mid-month joining or checkout.
  static ({int expectedPaise, bool isProrated}) calculateMonthlyRent({
    required int monthlyRentPaise,
    required int billingYear,
    required int billingMonth,
    required int joiningDateEpochMs,
    int? checkoutDateEpochMs,
    bool prorateMidMonth = true,
  }) {
    if (!prorateMidMonth || monthlyRentPaise <= 0) {
      return (expectedPaise: monthlyRentPaise, isProrated: false);
    }

    final totalDays = daysInMonth(billingYear, billingMonth);
    final joinDate = DateTime.fromMillisecondsSinceEpoch(
      joiningDateEpochMs,
      isUtc: true,
    );
    final checkoutDate = checkoutDateEpochMs != null
        ? DateTime.fromMillisecondsSinceEpoch(checkoutDateEpochMs, isUtc: true)
        : null;

    final joinedThisMonth =
        joinDate.year == billingYear && joinDate.month == billingMonth;
    final checkedOutThisMonth = checkoutDate != null &&
        checkoutDate.year == billingYear &&
        checkoutDate.month == billingMonth;

    final startDay = joinedThisMonth ? joinDate.day.clamp(1, totalDays) : 1;
    final endDay =
        checkedOutThisMonth ? checkoutDate.day.clamp(1, totalDays) : totalDays;

    if (endDay < startDay) {
      return (expectedPaise: 0, isProrated: true);
    }

    final billableDays = endDay - startDay + 1;
    if (billableDays == totalDays) {
      return (expectedPaise: monthlyRentPaise, isProrated: false);
    }

    final prorated = ((monthlyRentPaise * billableDays) / totalDays).round();
    return (expectedPaise: prorated, isProrated: true);
  }
}

/// Monthly rent obligation stored in `rent_records`.
class RentRecordModel {
  const RentRecordModel({
    required this.rentId,
    required this.tenancyId,
    required this.tenantId,
    required this.propertyId,
    required this.roomId,
    required this.ownerId,
    required this.billingMonth,
    required this.billingYear,
    required this.expectedAmountPaise,
    required this.dueDate,
    this.isProrated = false,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  final String rentId;
  final String tenancyId;
  final String tenantId;
  final String propertyId;
  final String roomId;
  final String ownerId;
  final int billingMonth;
  final int billingYear;
  final int expectedAmountPaise;
  final int dueDate;
  final bool isProrated;
  final String? notes;
  final int createdAt;
  final int updatedAt;

  factory RentRecordModel.fromMap(Map<String, Object?> map) {
    return RentRecordModel(
      rentId: map['rent_id']! as String,
      tenancyId: map['tenancy_id']! as String,
      tenantId: map['tenant_id']! as String,
      propertyId: map['property_id']! as String,
      roomId: map['room_id']! as String,
      ownerId: map['owner_id']! as String,
      billingMonth: map['billing_month']! as int,
      billingYear: map['billing_year']! as int,
      expectedAmountPaise: map['expected_amount_paise']! as int,
      dueDate: map['due_date']! as int,
      isProrated: ((map['is_prorated'] as int?) ?? 0) == 1,
      notes: map['notes'] as String?,
      createdAt: map['created_at']! as int,
      updatedAt: map['updated_at']! as int,
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'rent_id': rentId,
      'tenancy_id': tenancyId,
      'tenant_id': tenantId,
      'property_id': propertyId,
      'room_id': roomId,
      'owner_id': ownerId,
      'billing_month': billingMonth,
      'billing_year': billingYear,
      'expected_amount_paise': expectedAmountPaise,
      'due_date': dueDate,
      'is_prorated': isProrated ? 1 : 0,
      'notes': notes,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}

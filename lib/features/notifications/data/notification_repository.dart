import 'package:rent_management_app/core/constants/app_enums.dart';
import 'package:rent_management_app/core/utils/money_utils.dart';
import 'package:rent_management_app/database/local/app_database.dart';
import 'package:rent_management_app/features/payments/data/rent_payment_repository.dart';
import 'package:rent_management_app/models/notification_model.dart';
import 'package:uuid/uuid.dart';

class NotificationPreferences {
  const NotificationPreferences({
    this.enableDueSoon = true,
    this.enableDueToday = true,
    this.enableOverdue = true,
    this.enablePartialPending = true,
    this.enableAgreementExpiry = true,
  });

  final bool enableDueSoon;
  final bool enableDueToday;
  final bool enableOverdue;
  final bool enablePartialPending;
  final bool enableAgreementExpiry;
}

/// Evaluates rent/agreement alerts and manages owner notifications & custom reminders.
class NotificationRepository {
  NotificationRepository({
    required this.database,
    required this.rentPaymentRepository,
  });

  final AppDatabase database;
  final RentPaymentRepository rentPaymentRepository;
  static const Uuid _uuid = Uuid();

  Future<List<NotificationModel>> listNotifications({
    required String ownerId,
  }) async {
    final db = await database.database;
    final rows = await db.query(
      'notifications',
      where: 'owner_id = ? AND is_dismissed = 0',
      whereArgs: <Object?>[ownerId],
      orderBy: 'scheduled_at DESC, created_at DESC',
    );
    return rows.map(NotificationModel.fromMap).toList();
  }

  /// Generates missing rent & agreement reminders without duplicating alerts for the same day.
  Future<List<NotificationModel>> evaluateAndCreateReminders({
    required String ownerId,
    required NotificationPreferences prefs,
    DateTime? nowOverride,
  }) async {
    final nowDt = (nowOverride ?? DateTime.now()).toUtc();
    final todayStart = DateTime.utc(nowDt.year, nowDt.month, nowDt.day);
    final todayStartMs = todayStart.millisecondsSinceEpoch;
    final todayEndMs =
        todayStart.add(const Duration(days: 1)).millisecondsSinceEpoch - 1;
    final threeDaysLaterMs =
        todayStart.add(const Duration(days: 4)).millisecondsSinceEpoch - 1;
    final fifteenDaysLaterMs =
        todayStart.add(const Duration(days: 15)).millisecondsSinceEpoch;

    final rents = await rentPaymentRepository.listRentRecords(ownerId: ownerId);
    final db = await database.database;
    final created = <NotificationModel>[];

    for (final r in rents) {
      if (r.pendingPaise <= 0) continue;
      final due = r.rentRecord.dueDate;
      String? type;
      String? title;
      String? body;

      if (r.status == RentPaymentStatus.overdue && prefs.enableOverdue) {
        type = 'overdue';
        title = 'Overdue Rent: ${r.tenantName}';
        body =
            '${r.propertyName} (${r.roomNumber}) · Pending ${MoneyUtils.formatPaise(r.pendingPaise)}';
      } else if (due >= todayStartMs &&
          due <= todayEndMs &&
          prefs.enableDueToday) {
        type = 'due_today';
        title = 'Rent Due Today: ${r.tenantName}';
        body =
            '${r.propertyName} (${r.roomNumber}) · ${MoneyUtils.formatPaise(r.pendingPaise)}';
      } else if (due > todayEndMs &&
          due <= threeDaysLaterMs &&
          prefs.enableDueSoon) {
        type = 'due_soon';
        title = 'Upcoming Rent Due: ${r.tenantName}';
        body =
            '${r.propertyName} (${r.roomNumber}) · ${MoneyUtils.formatPaise(r.pendingPaise)}';
      } else if (r.status == RentPaymentStatus.partial &&
          prefs.enablePartialPending) {
        type = 'partial';
        title = 'Partial Rent Pending: ${r.tenantName}';
        body =
            '${r.propertyName} (${r.roomNumber}) · Remaining ${MoneyUtils.formatPaise(r.pendingPaise)}';
      }

      if (type != null && title != null && body != null) {
        final added = await _insertIfNotExistsToday(
          db,
          ownerId: ownerId,
          tenancyId: r.rentRecord.tenancyId,
          type: type,
          title: title,
          body: body,
          scheduledAt: nowDt.millisecondsSinceEpoch,
          todayStartMs: todayStartMs,
          todayEndMs: todayEndMs,
        );
        if (added != null) created.add(added);
      }
    }

    if (prefs.enableAgreementExpiry) {
      final expRows = await db.rawQuery('''
        SELECT tn.tenancy_id, tn.agreement_expiry_date, t.full_name, p.name AS prop_name, r.room_number
        FROM tenancies tn
        INNER JOIN tenants t ON t.tenant_id = tn.tenant_id
        INNER JOIN properties p ON p.property_id = tn.property_id
        INNER JOIN rooms r ON r.room_id = tn.room_id
        WHERE tn.owner_id = ? AND tn.status = 'active'
          AND tn.agreement_expiry_date IS NOT NULL
          AND tn.agreement_expiry_date BETWEEN ? AND ?
      ''', <Object?>[ownerId, todayStartMs, fifteenDaysLaterMs]);

      for (final row in expRows) {
        final added = await _insertIfNotExistsToday(
          db,
          ownerId: ownerId,
          tenancyId: row['tenancy_id'] as String?,
          type: 'agreement_expiry',
          title: 'Agreement Expiring Soon: ${row['full_name']}',
          body: '${row['prop_name']} (${row['room_number']})',
          scheduledAt: nowDt.millisecondsSinceEpoch,
          todayStartMs: todayStartMs,
          todayEndMs: todayEndMs,
        );
        if (added != null) created.add(added);
      }
    }

    return created;
  }

  Future<NotificationModel> createCustomReminder({
    required String ownerId,
    required String title,
    required String body,
    required int scheduledAtEpochMs,
    String? tenancyId,
  }) async {
    final db = await database.database;
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    final item = NotificationModel(
      notificationId: _uuid.v4(),
      ownerId: ownerId,
      tenancyId: tenancyId,
      type: 'custom',
      title: title.trim(),
      body: body.trim(),
      scheduledAt: scheduledAtEpochMs,
      createdAt: now,
    );
    await db.insert('notifications', item.toMap());
    return item;
  }

  Future<void> markRead(String ownerId, String notificationId) async {
    final db = await database.database;
    await db.update(
      'notifications',
      <String, Object?>{'is_read': 1},
      where: 'owner_id = ? AND notification_id = ?',
      whereArgs: <Object?>[ownerId, notificationId],
    );
  }

  Future<void> dismiss(String ownerId, String notificationId) async {
    final db = await database.database;
    await db.update(
      'notifications',
      <String, Object?>{'is_dismissed': 1},
      where: 'owner_id = ? AND notification_id = ?',
      whereArgs: <Object?>[ownerId, notificationId],
    );
  }

  Future<NotificationModel?> _insertIfNotExistsToday(
    dynamic db, {
    required String ownerId,
    required String? tenancyId,
    required String type,
    required String title,
    required String body,
    required int scheduledAt,
    required int todayStartMs,
    required int todayEndMs,
  }) async {
    final existing = await db.query(
      'notifications',
      columns: <String>['notification_id'],
      where:
          'owner_id = ? AND tenancy_id IS ? AND type = ? AND created_at BETWEEN ? AND ?',
      whereArgs: <Object?>[ownerId, tenancyId, type, todayStartMs, todayEndMs],
      limit: 1,
    ) as List<Map<String, Object?>>;
    if (existing.isNotEmpty) return null;

    final model = NotificationModel(
      notificationId: _uuid.v4(),
      ownerId: ownerId,
      tenancyId: tenancyId,
      type: type,
      title: title,
      body: body,
      scheduledAt: scheduledAt,
      createdAt: scheduledAt,
    );
    await db.insert('notifications', model.toMap());
    return model;
  }
}

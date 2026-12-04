import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rent_management_app/core/localization/locale_provider.dart';
import 'package:rent_management_app/database/local/database_providers.dart';
import 'package:rent_management_app/database/remote/firestore_sync_backend.dart';
import 'package:rent_management_app/database/sync/sync_service.dart';
import 'package:rent_management_app/features/authentication/presentation/auth_provider.dart';
import 'package:rent_management_app/features/notifications/data/notification_repository.dart';
import 'package:rent_management_app/features/payments/presentation/payment_providers.dart';
import 'package:rent_management_app/models/notification_model.dart';
import 'package:rent_management_app/services/backup_service.dart';

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  return NotificationRepository(
    database: ref.watch(appDatabaseProvider),
    rentPaymentRepository: ref.watch(rentPaymentRepositoryProvider),
  );
});

final syncServiceProvider = Provider<SyncService>((ref) {
  return SyncService(
    database: ref.watch(appDatabaseProvider),
    backend: const FirestoreSyncBackend(),
  );
});

final backupServiceProvider = Provider<BackupService>((ref) {
  return BackupService(database: ref.watch(appDatabaseProvider));
});

class NotificationPrefsNotifier extends Notifier<NotificationPreferences> {
  static const String _kDueSoon = 'notif_pref_due_soon';
  static const String _kDueToday = 'notif_pref_due_today';
  static const String _kOverdue = 'notif_pref_overdue';
  static const String _kPartial = 'notif_pref_partial';
  static const String _kAgreement = 'notif_pref_agreement';

  @override
  NotificationPreferences build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return NotificationPreferences(
      enableDueSoon: prefs.getBool(_kDueSoon) ?? true,
      enableDueToday: prefs.getBool(_kDueToday) ?? true,
      enableOverdue: prefs.getBool(_kOverdue) ?? true,
      enablePartialPending: prefs.getBool(_kPartial) ?? true,
      enableAgreementExpiry: prefs.getBool(_kAgreement) ?? true,
    );
  }

  Future<void> updatePrefs(NotificationPreferences next) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_kDueSoon, next.enableDueSoon);
    await prefs.setBool(_kDueToday, next.enableDueToday);
    await prefs.setBool(_kOverdue, next.enableOverdue);
    await prefs.setBool(_kPartial, next.enablePartialPending);
    await prefs.setBool(_kAgreement, next.enableAgreementExpiry);
    state = next;
  }
}

final notificationPrefsProvider =
    NotifierProvider<NotificationPrefsNotifier, NotificationPreferences>(
  NotificationPrefsNotifier.new,
);

final notificationsListProvider =
    FutureProvider<List<NotificationModel>>((ref) {
  final ownerId = ref.watch(currentOwnerIdProvider);
  if (ownerId == null) return const <NotificationModel>[];
  return ref
      .watch(notificationRepositoryProvider)
      .listNotifications(ownerId: ownerId);
});

final syncStatsProvider = FutureProvider<SyncStats?>((ref) {
  final ownerId = ref.watch(currentOwnerIdProvider);
  if (ownerId == null) return null;
  return ref.watch(syncServiceProvider).getStats(ownerId: ownerId);
});

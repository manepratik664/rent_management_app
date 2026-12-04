import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rent_management_app/core/utils/validators.dart';
import 'package:rent_management_app/features/authentication/presentation/auth_provider.dart';
import 'package:rent_management_app/features/notifications/data/notification_repository.dart';
import 'package:rent_management_app/features/notifications/presentation/notification_providers.dart';
import 'package:rent_management_app/l10n/app_localizations.dart';
import 'package:rent_management_app/services/local_notification_service.dart';
import 'package:rent_management_app/shared/widgets/empty_state_card.dart';

/// Displays local rent reminders, notification preference toggles, and custom reminders.
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  Future<void> _refreshAlerts(WidgetRef ref) async {
    final ownerId = ref.read(currentOwnerIdProvider);
    if (ownerId == null) return;
    await LocalNotificationService.instance.requestPermissionIfNeeded();
    final prefs = ref.read(notificationPrefsProvider);
    final created = await ref
        .read(notificationRepositoryProvider)
        .evaluateAndCreateReminders(ownerId: ownerId, prefs: prefs);
    for (var i = 0; i < created.length; i++) {
      final item = created[i];
      await LocalNotificationService.instance.showImmediate(
        id: item.notificationId.hashCode,
        title: item.title,
        body: item.body,
      );
    }
    ref.invalidate(notificationsListProvider);
  }

  Future<void> _showAddCustomDialog(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) async {
    final formKey = GlobalKey<FormState>();
    final titleCtrl = TextEditingController();
    final bodyCtrl = TextEditingController();
    var selectedDate = DateTime.now().add(const Duration(days: 1));

    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(l10n.notifAddCustomTitle),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: titleCtrl,
                  decoration: InputDecoration(labelText: l10n.notifTitleLabel),
                  validator: (v) =>
                      AppValidators.requiredField(v, l10n.valRequired),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: bodyCtrl,
                  decoration: InputDecoration(labelText: l10n.notifBodyLabel),
                  validator: (v) =>
                      AppValidators.requiredField(v, l10n.valRequired),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(DateFormat.yMMMd().format(selectedDate)),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (picked != null) {
                      setDialogState(() => selectedDate = picked);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l10n.actionCancel),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState?.validate() ?? false) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: Text(l10n.actionSave),
            ),
          ],
        ),
      ),
    );

    if (ok == true) {
      final ownerId = ref.read(currentOwnerIdProvider);
      if (ownerId != null) {
        final scheduled = DateTime(
          selectedDate.year,
          selectedDate.month,
          selectedDate.day,
          9,
        );
        final item = await ref
            .read(notificationRepositoryProvider)
            .createCustomReminder(
              ownerId: ownerId,
              title: titleCtrl.text,
              body: bodyCtrl.text,
              scheduledAtEpochMs: scheduled.toUtc().millisecondsSinceEpoch,
            );
        await LocalNotificationService.instance.requestPermissionIfNeeded();
        await LocalNotificationService.instance.scheduleReminder(
          id: item.notificationId.hashCode,
          title: item.title,
          body: item.body,
          scheduledTime: scheduled,
        );
        ref.invalidate(notificationsListProvider);
      }
    }

    titleCtrl.dispose();
    bodyCtrl.dispose();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final prefs = ref.watch(notificationPrefsProvider);
    final listAsync = ref.watch(notificationsListProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.notificationsSetting)),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'notifications_fab',
        onPressed: () => _showAddCustomDialog(context, ref, l10n),
        icon: const Icon(Icons.add_alert_outlined),
        label: Text(l10n.notifAddCustomTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
        children: [
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: Text(l10n.notifPrefDueSoon),
                  value: prefs.enableDueSoon,
                  onChanged: (v) => ref
                      .read(notificationPrefsProvider.notifier)
                      .updatePrefs(
                        NotificationPreferences(
                          enableDueSoon: v,
                          enableDueToday: prefs.enableDueToday,
                          enableOverdue: prefs.enableOverdue,
                          enablePartialPending: prefs.enablePartialPending,
                          enableAgreementExpiry: prefs.enableAgreementExpiry,
                        ),
                      ),
                ),
                SwitchListTile(
                  title: Text(l10n.notifPrefDueToday),
                  value: prefs.enableDueToday,
                  onChanged: (v) => ref
                      .read(notificationPrefsProvider.notifier)
                      .updatePrefs(
                        NotificationPreferences(
                          enableDueSoon: prefs.enableDueSoon,
                          enableDueToday: v,
                          enableOverdue: prefs.enableOverdue,
                          enablePartialPending: prefs.enablePartialPending,
                          enableAgreementExpiry: prefs.enableAgreementExpiry,
                        ),
                      ),
                ),
                SwitchListTile(
                  title: Text(l10n.notifPrefOverdue),
                  value: prefs.enableOverdue,
                  onChanged: (v) => ref
                      .read(notificationPrefsProvider.notifier)
                      .updatePrefs(
                        NotificationPreferences(
                          enableDueSoon: prefs.enableDueSoon,
                          enableDueToday: prefs.enableDueToday,
                          enableOverdue: v,
                          enablePartialPending: prefs.enablePartialPending,
                          enableAgreementExpiry: prefs.enableAgreementExpiry,
                        ),
                      ),
                ),
                SwitchListTile(
                  title: Text(l10n.notifPrefPartial),
                  value: prefs.enablePartialPending,
                  onChanged: (v) => ref
                      .read(notificationPrefsProvider.notifier)
                      .updatePrefs(
                        NotificationPreferences(
                          enableDueSoon: prefs.enableDueSoon,
                          enableDueToday: prefs.enableDueToday,
                          enableOverdue: prefs.enableOverdue,
                          enablePartialPending: v,
                          enableAgreementExpiry: prefs.enableAgreementExpiry,
                        ),
                      ),
                ),
                SwitchListTile(
                  title: Text(l10n.notifPrefAgreement),
                  value: prefs.enableAgreementExpiry,
                  onChanged: (v) => ref
                      .read(notificationPrefsProvider.notifier)
                      .updatePrefs(
                        NotificationPreferences(
                          enableDueSoon: prefs.enableDueSoon,
                          enableDueToday: prefs.enableDueToday,
                          enableOverdue: prefs.enableOverdue,
                          enablePartialPending: prefs.enablePartialPending,
                          enableAgreementExpiry: v,
                        ),
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.tonalIcon(
            onPressed: () => _refreshAlerts(ref),
            icon: const Icon(Icons.notifications_active_outlined),
            label: Text(l10n.notifRefreshButton),
          ),
          const SizedBox(height: 16),
          listAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text(e.toString()),
            data: (items) {
              if (items.isEmpty) {
                return EmptyStateCard(
                  icon: Icons.notifications_none,
                  title: l10n.notifEmptyTitle,
                  subtitle: l10n.notifEmptySubtitle,
                );
              }
              return Column(
                children: [
                  for (final n in items) ...[
                    Card(
                      child: ListTile(
                        leading: Icon(
                          n.isRead
                              ? Icons.notifications_none
                              : Icons.notifications_active,
                          color: n.isRead
                              ? null
                              : Theme.of(context).colorScheme.primary,
                        ),
                        title: Text(n.title),
                        subtitle: Text(
                          '${n.body} · ${DateFormat.yMMMd().format(DateTime.fromMillisecondsSinceEpoch(n.scheduledAt))}',
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () async {
                            final ownerId = ref.read(currentOwnerIdProvider);
                            if (ownerId != null) {
                              await ref
                                  .read(notificationRepositoryProvider)
                                  .dismiss(ownerId, n.notificationId);
                              ref.invalidate(notificationsListProvider);
                            }
                          },
                        ),
                        onTap: () async {
                          final ownerId = ref.read(currentOwnerIdProvider);
                          if (ownerId != null && !n.isRead) {
                            await ref
                                .read(notificationRepositoryProvider)
                                .markRead(ownerId, n.notificationId);
                            ref.invalidate(notificationsListProvider);
                          }
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

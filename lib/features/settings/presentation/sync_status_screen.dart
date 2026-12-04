import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rent_management_app/features/authentication/presentation/auth_provider.dart';
import 'package:rent_management_app/features/notifications/presentation/notification_providers.dart';
import 'package:rent_management_app/l10n/app_localizations.dart';

/// Displays offline sync queue status and triggers idempotent cloud sync when configured.
class SyncStatusScreen extends ConsumerStatefulWidget {
  const SyncStatusScreen({super.key});

  @override
  ConsumerState<SyncStatusScreen> createState() => _SyncStatusScreenState();
}

class _SyncStatusScreenState extends ConsumerState<SyncStatusScreen> {
  bool _syncing = false;

  Future<void> _syncNow() async {
    final l10n = AppLocalizations.of(context);
    final ownerId = ref.read(currentOwnerIdProvider);
    if (ownerId == null) return;

    setState(() => _syncing = true);
    try {
      final connectivity = await Connectivity().checkConnectivity();
      final isOffline = connectivity.contains(ConnectivityResult.none);
      if (isOffline) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.syncSkippedOfflineMessage)),
          );
        }
        return;
      }

      final result =
          await ref.read(syncServiceProvider).processQueue(ownerId: ownerId);
      ref.invalidate(syncStatsProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result.skippedBecauseUnconfigured
                  ? l10n.syncSkippedOfflineMessage
                  : l10n.syncCompletedMessage(
                      result.pushedCount,
                      result.failedCount,
                    ),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _syncing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final statsAsync = ref.watch(syncStatsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.syncStatusTitle)),
      body: statsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (stats) {
          if (stats == null) return const SizedBox.shrink();
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: ListTile(
                  leading: Icon(
                    stats.isCloudConfigured
                        ? Icons.cloud_done_outlined
                        : Icons.offline_pin_outlined,
                  ),
                  title: Text(
                    stats.isCloudConfigured
                        ? l10n.syncModeCloudReady
                        : l10n.syncModeOfflineOnly,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      title: Text(l10n.syncPendingCountLabel),
                      trailing: Text('${stats.pendingCount}'),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      title: Text(l10n.syncFailedCountLabel),
                      trailing: Text('${stats.failedCount}'),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      title: Text(l10n.syncSyncedCountLabel),
                      trailing: Text('${stats.syncedCount}'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _syncing ? null : _syncNow,
                icon: const Icon(Icons.sync),
                label: Text(l10n.syncNowButton),
              ),
            ],
          );
        },
      ),
    );
  }
}

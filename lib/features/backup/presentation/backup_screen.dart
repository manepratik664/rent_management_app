import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rent_management_app/features/authentication/presentation/auth_provider.dart';
import 'package:rent_management_app/features/dashboard/presentation/dashboard_providers.dart';
import 'package:rent_management_app/features/expenses/presentation/expense_providers.dart';
import 'package:rent_management_app/features/notifications/presentation/notification_providers.dart';
import 'package:rent_management_app/features/occupancy/presentation/occupancy_providers.dart';
import 'package:rent_management_app/features/payments/presentation/payment_providers.dart';
import 'package:rent_management_app/features/properties/presentation/property_providers.dart';
import 'package:rent_management_app/features/tenants/presentation/tenant_providers.dart';
import 'package:rent_management_app/l10n/app_localizations.dart';
import 'package:rent_management_app/services/backup_service.dart';
import 'package:rent_management_app/services/export_platform_helper.dart';
import 'package:share_plus/share_plus.dart';

/// Encrypted backup export, restore, and new-phone migration guide screen.
class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  final _passphraseCtrl = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _passphraseCtrl.dispose();
    super.dispose();
  }

  String _mapBackupError(Object e, AppLocalizations l10n) {
    if (e is BackupException) {
      switch (e.code) {
        case BackupErrorCode.weakPassphrase:
          return l10n.errBackupWeakPassphrase;
        case BackupErrorCode.invalidPassphrase:
          return l10n.errBackupInvalidPassphrase;
        case BackupErrorCode.corruptBackupFile:
        case BackupErrorCode.unsupportedVersion:
          return l10n.errBackupCorruptFile;
      }
    }
    return e.toString();
  }

  Future<void> _exportBackup() async {
    final l10n = AppLocalizations.of(context);
    final ownerId = ref.read(currentOwnerIdProvider);
    if (ownerId == null) return;

    setState(() => _busy = true);
    try {
      final envelope = await ref
          .read(backupServiceProvider)
          .createEncryptedBackupJson(
            ownerId: ownerId,
            passphrase: _passphraseCtrl.text,
          );
      final ts = DateTime.now().millisecondsSinceEpoch;
      final file = await ExportPlatformHelper.saveTempFile(
        utf8.encode(envelope),
        'rent_management_backup_$ts.rmsbackup',
      );
      await SharePlus.instance.share(
        ShareParams(
          files: <XFile>[XFile(file.path)],
          subject: l10n.backupExportTitle,
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_mapBackupError(e, l10n))),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restoreBackup() async {
    final l10n = AppLocalizations.of(context);
    final ownerId = ref.read(currentOwnerIdProvider);
    if (ownerId == null) return;

    final picked = await FilePicker.pickFiles(type: FileType.any);
    if (picked.isEmpty || picked.first.path == null) return;

    setState(() => _busy = true);
    try {
      final raw = await File(picked.first.path!).readAsString();
      final summary = await ref
          .read(backupServiceProvider)
          .restoreEncryptedBackupJson(
            targetOwnerId: ownerId,
            encryptedEnvelopeJson: raw,
            passphrase: _passphraseCtrl.text,
          );

      ref.invalidate(propertySummariesProvider);
      ref.invalidate(allOwnerRoomsProvider);
      ref.invalidate(tenantsListProvider);
      ref.invalidate(activeTenanciesProvider);
      ref.invalidate(rentRecordsProvider);
      ref.invalidate(paymentsListProvider);
      ref.invalidate(depositsListProvider);
      ref.invalidate(expensesListProvider);
      ref.invalidate(dashboardSnapshotProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              l10n.backupRestoredSuccess(summary.restoredRecordsCount),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_mapBackupError(e, l10n))),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.menuBackup)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _passphraseCtrl,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: l10n.backupPassphraseLabel,
                      prefixIcon: const Icon(Icons.key_outlined),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: _busy ? null : _exportBackup,
                    icon: const Icon(Icons.upload_file_outlined),
                    label: Text(l10n.backupExportButton),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: _busy ? null : _restoreBackup,
                    icon: const Icon(Icons.restore_outlined),
                    label: Text(l10n.backupRestoreButton),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.backupPhoneTransferTitle,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(l10n.backupPhoneTransferSteps),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

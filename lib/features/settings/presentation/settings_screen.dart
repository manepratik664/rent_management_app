import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rent_management_app/core/localization/locale_provider.dart';
import 'package:rent_management_app/features/authentication/presentation/auth_provider.dart';
import 'package:rent_management_app/features/authentication/presentation/owner_profile_screen.dart';
import 'package:rent_management_app/features/backup/presentation/backup_screen.dart';
import 'package:rent_management_app/features/notifications/presentation/notifications_screen.dart';
import 'package:rent_management_app/features/settings/presentation/privacy_security_screen.dart';
import 'package:rent_management_app/features/settings/presentation/sync_status_screen.dart';
import 'package:rent_management_app/l10n/app_localizations.dart';

/// Application settings screen wiring language, due date, notifications, sync, backup, privacy, and profile.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final currentLocale = ref.watch(localeProvider).locale;
    final owner = ref.watch(authProvider).value;

    String currentLanguageLabel() {
      switch (currentLocale.languageCode) {
        case 'mr':
          return l10n.languageMarathi;
        case 'hi':
          return l10n.languageHindi;
        default:
          return l10n.languageEnglish;
      }
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.language),
                  title: Text(l10n.languageSetting),
                  subtitle: Text(currentLanguageLabel()),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showLanguageDialog(
                    context,
                    ref,
                    currentLocale.languageCode,
                    l10n,
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.currency_rupee),
                  title: Text(l10n.currencySetting),
                  subtitle: Text(l10n.currencyInr),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.sync_outlined),
                  title: Text(l10n.syncStatusTitle),
                  subtitle: Text(l10n.offlineBadge),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const SyncStatusScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: Text(l10n.menuOwnerProfile),
                  subtitle: Text(owner?.fullName ?? ''),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const OwnerProfileScreen(),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.calendar_today_outlined),
                  title: Text(l10n.defaultDueDateSetting),
                  subtitle: Text('${owner?.defaultDueDay ?? 5}'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: owner == null
                      ? null
                      : () => _pickDefaultDueDay(
                            context,
                            ref,
                            owner.fullName,
                            owner.phone,
                            owner.defaultDueDay,
                            l10n,
                          ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.notifications_none),
                  title: Text(l10n.notificationsSetting),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const NotificationsScreen(),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.backup_outlined),
                  title: Text(l10n.backupSetting),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const BackupScreen(),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.security_outlined),
                  title: Text(l10n.privacySetting),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const PrivacySecurityScreen(),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: Text(l10n.aboutSetting),
                  subtitle: const Text('Rent Management System v1.0.0+1'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickDefaultDueDay(
    BuildContext context,
    WidgetRef ref,
    String fullName,
    String? phone,
    int currentDay,
    AppLocalizations l10n,
  ) async {
    var selected = currentDay;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(l10n.defaultDueDateSetting),
          content: DropdownButtonFormField<int>(
            initialValue: selected,
            items: List<DropdownMenuItem<int>>.generate(
              28,
              (i) => DropdownMenuItem(value: i + 1, child: Text('${i + 1}')),
            ),
            onChanged: (v) {
              if (v != null) setDialogState(() => selected = v);
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l10n.actionCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(l10n.actionSave),
            ),
          ],
        ),
      ),
    );
    if (confirmed == true) {
      await ref.read(authProvider.notifier).updateProfile(
            fullName: fullName,
            phone: phone,
            defaultDueDay: selected,
          );
    }
  }

  Future<void> _showLanguageDialog(
    BuildContext context,
    WidgetRef ref,
    String activeCode,
    AppLocalizations l10n,
  ) async {
    final selected = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return SimpleDialog(
          title: Text(l10n.languageSetting),
          children: [
            SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogContext, 'en'),
              child: _LanguageOptionRow(
                label: l10n.languageEnglish,
                selected: activeCode == 'en',
              ),
            ),
            SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogContext, 'mr'),
              child: _LanguageOptionRow(
                label: l10n.languageMarathi,
                selected: activeCode == 'mr',
              ),
            ),
            SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogContext, 'hi'),
              child: _LanguageOptionRow(
                label: l10n.languageHindi,
                selected: activeCode == 'hi',
              ),
            ),
          ],
        );
      },
    );

    if (selected != null && selected != activeCode) {
      await ref.read(localeProvider.notifier).setLocale(Locale(selected));
      await ref.read(authProvider.notifier).updateProfile(
            fullName: ref.read(authProvider).value?.fullName ?? '',
            phone: ref.read(authProvider).value?.phone,
            preferredLocale: selected,
          );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).languageSavedMessage),
          ),
        );
      }
    }
  }
}

class _LanguageOptionRow extends StatelessWidget {
  const _LanguageOptionRow({
    required this.label,
    required this.selected,
  });

  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label),
        if (selected) const Icon(Icons.check, size: 18),
      ],
    );
  }
}

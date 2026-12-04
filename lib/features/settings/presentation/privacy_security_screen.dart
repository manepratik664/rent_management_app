import 'package:material_ui/material_ui.dart';
import 'package:rent_management_app/l10n/app_localizations.dart';

/// Displays local encryption, UIDAI compliance, and zero-paid-API privacy commitments.
class PrivacySecurityScreen extends StatelessWidget {
  const PrivacySecurityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.privacySetting)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.privacySummaryTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(l10n.privacyBulletLocal),
                  const SizedBox(height: 8),
                  Text(l10n.privacyBulletEncryption),
                  const SizedBox(height: 8),
                  Text(l10n.privacyBulletAadhaar),
                  const SizedBox(height: 8),
                  Text(l10n.privacyBulletBackup),
                  const SizedBox(height: 8),
                  Text(l10n.privacyBulletZeroPaid),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

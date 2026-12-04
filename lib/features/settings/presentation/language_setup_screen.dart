import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rent_management_app/core/localization/locale_provider.dart';
import 'package:rent_management_app/l10n/app_localizations.dart';

/// Initial setup screen allowing the owner to choose English, Marathi, or Hindi.
class LanguageSetupScreen extends ConsumerStatefulWidget {
  const LanguageSetupScreen({super.key});

  @override
  ConsumerState<LanguageSetupScreen> createState() =>
      _LanguageSetupScreenState();
}

class _LanguageSetupScreenState extends ConsumerState<LanguageSetupScreen> {
  late String _selectedCode;

  @override
  void initState() {
    super.initState();
    _selectedCode = ref.read(localeProvider).locale.languageCode;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    final options = <(String code, String title, String subtitle)>[
      ('en', l10n.languageEnglish, 'English'),
      ('mr', l10n.languageMarathi, 'मराठी'),
      ('hi', l10n.languageHindi, 'हिन्दी'),
    ];

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(
                    Icons.apartment_rounded,
                    size: 64,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.welcomeTitle,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.welcomeSubtitle,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    l10n.chooseLanguagePrompt,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  RadioGroup<String>(
                    groupValue: _selectedCode,
                    onChanged: (value) async {
                      if (value == null) return;
                      setState(() => _selectedCode = value);
                      await ref
                          .read(localeProvider.notifier)
                          .setLocale(Locale(value));
                    },
                    child: Column(
                      children: [
                        for (final item in options) ...[
                          Card(
                            child: RadioListTile<String>(
                              value: item.$1,
                              title: Text(item.$2),
                              subtitle: Text(item.$3),
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: () async {
                      await ref.read(localeProvider.notifier).setLocale(
                            Locale(_selectedCode),
                            markInitialSetupDone: true,
                          );
                    },
                    icon: const Icon(Icons.arrow_forward),
                    label: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(l10n.continueButton),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

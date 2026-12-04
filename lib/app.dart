import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rent_management_app/core/localization/locale_provider.dart';
import 'package:rent_management_app/core/theme/app_theme.dart';
import 'package:rent_management_app/features/authentication/presentation/auth_gate.dart';
import 'package:rent_management_app/features/settings/presentation/language_setup_screen.dart';
import 'package:rent_management_app/l10n/app_localizations.dart';

/// Root widget configuring Material Design 3, localization, and initial setup gate.
class RentManagementApp extends ConsumerWidget {
  const RentManagementApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localeState = ref.watch(localeProvider);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: AppTheme.light(),
      locale: localeState.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      home: localeState.hasSelectedInitialLanguage
          ? const AuthGate()
          : const LanguageSetupScreen(),
    );
  }
}

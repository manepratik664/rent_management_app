import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Holds the active locale and whether the user completed initial language setup.
@immutable
class LocaleState {
  const LocaleState({
    required this.locale,
    required this.hasSelectedInitialLanguage,
  });

  final Locale locale;
  final bool hasSelectedInitialLanguage;

  LocaleState copyWith({
    Locale? locale,
    bool? hasSelectedInitialLanguage,
  }) {
    return LocaleState(
      locale: locale ?? this.locale,
      hasSelectedInitialLanguage:
          hasSelectedInitialLanguage ?? this.hasSelectedInitialLanguage,
    );
  }
}

/// Provides the initialized [SharedPreferences] instance (overridden in `main.dart` and tests).
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError(
    'sharedPreferencesProvider must be overridden with a valid SharedPreferences instance.',
  );
});

/// Supported application languages: English, Marathi, and Hindi.
const List<Locale> kSupportedAppLocales = <Locale>[
  Locale('en'),
  Locale('mr'),
  Locale('hi'),
];

class LocaleNotifier extends Notifier<LocaleState> {
  static const String _localeKey = 'app_locale_code';
  static const String _initialSetupDoneKey = 'initial_language_selected';

  @override
  LocaleState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final savedCode = prefs.getString(_localeKey) ?? 'en';
    final isValid = kSupportedAppLocales.any((l) => l.languageCode == savedCode);
    final hasCompleted = prefs.getBool(_initialSetupDoneKey) ?? false;

    return LocaleState(
      locale: Locale(isValid ? savedCode : 'en'),
      hasSelectedInitialLanguage: hasCompleted,
    );
  }

  /// Updates the active locale without touching any database records.
  Future<void> setLocale(
    Locale locale, {
    bool markInitialSetupDone = false,
  }) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(_localeKey, locale.languageCode);
    if (markInitialSetupDone) {
      await prefs.setBool(_initialSetupDoneKey, true);
    }
    state = state.copyWith(
      locale: locale,
      hasSelectedInitialLanguage:
          markInitialSetupDone ? true : state.hasSelectedInitialLanguage,
    );
  }
}

final localeProvider = NotifierProvider<LocaleNotifier, LocaleState>(
  LocaleNotifier.new,
);

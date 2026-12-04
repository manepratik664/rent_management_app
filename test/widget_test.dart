import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rent_management_app/app.dart';
import 'package:rent_management_app/core/localization/locale_provider.dart';
import 'package:rent_management_app/core/security/crypto_service.dart';
import 'package:rent_management_app/core/security/password_hasher.dart';
import 'package:rent_management_app/core/utils/money_utils.dart';
import 'package:rent_management_app/database/local/app_database.dart';
import 'package:rent_management_app/database/local/database_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('MoneyUtils', () {
    test('parses rupee inputs to integer paise without floating-point drift', () {
      expect(MoneyUtils.parseRupeesToPaise('5000'), 500000);
      expect(MoneyUtils.parseRupeesToPaise('5,000.50'), 500050);
      expect(MoneyUtils.parseRupeesToPaise('19.99'), 1999);
      expect(MoneyUtils.parseRupeesToPaise('125.5'), 12550);
      expect(MoneyUtils.parseRupeesToPaise('-100', allowNegative: false), isNull);
      expect(MoneyUtils.parseRupeesToPaise('-100', allowNegative: true), -10000);
      expect(MoneyUtils.parseRupeesToPaise('abc'), isNull);
    });

    test('formats integer paise as INR strings', () {
      expect(MoneyUtils.formatPaise(0), '₹0');
      expect(MoneyUtils.formatPaise(500000), '₹5,000');
      expect(MoneyUtils.formatPaise(500050), '₹5,000.50');
      expect(MoneyUtils.formatPaise(10000000), '₹1,00,000');
    });
  });

  group('Phase 1 & 2 Localization and Auth Flow', () {
    testWidgets(
      'selects Marathi, registers owner, opens shell, and switches to Hindi',
      (WidgetTester tester) async {
        SharedPreferences.setMockInitialValues(<String, Object>{});
        final prefs = await SharedPreferences.getInstance();
        final db = AppDatabase(
          factory: databaseFactoryFfi,
          customPath: inMemoryDatabasePath,
        );
        final keyStore = InMemorySecureKeyValueStore();

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              sharedPreferencesProvider.overrideWithValue(prefs),
              appDatabaseProvider.overrideWithValue(db),
              secureKeyValueStoreProvider.overrideWithValue(keyStore),
              passwordHasherProvider.overrideWithValue(
                PasswordHasher(iterations: 1000),
              ),
            ],
            child: const RentManagementApp(),
          ),
        );
        await tester.pumpAndSettle();

        // Select Marathi on initial setup.
        await tester.tap(find.text('मराठी (Marathi)'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('पुढे जा'));
        await tester.pumpAndSettle();

        // Should now land on Marathi Login screen.
        expect(find.text('मालक लॉगिन'), findsOneWidget);
        await tester.tap(find.text('नवीन मालक आहात? खाते तयार करा'));
        await tester.pumpAndSettle();

        // Register owner account.
        await tester.enterText(find.byType(TextFormField).at(0), 'Suresh Patil');
        await tester.enterText(
          find.byType(TextFormField).at(1),
          'suresh@example.com',
        );
        await tester.enterText(
          find.byType(TextFormField).at(3),
          'SecurePass123',
        );
        await tester.enterText(
          find.byType(TextFormField).at(4),
          'SecurePass123',
        );
        await tester.tap(find.text('खाते तयार करा').last);
        await tester.pumpAndSettle();

        // Verify 5 bottom navigation destinations render in Marathi.
        expect(find.text('डॅशबोर्ड'), findsWidgets);
        expect(find.text('मालमत्ता'), findsOneWidget);
        expect(find.text('भाडेकरू'), findsOneWidget);
        expect(find.text('देयके'), findsOneWidget);
        expect(find.text('अहवाल'), findsOneWidget);

        // Open Settings and switch to Hindi.
        await tester.tap(find.byIcon(Icons.settings_outlined));
        await tester.pumpAndSettle();
        await tester.tap(find.text('ॲपची भाषा'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('हिन्दी (Hindi)'));
        await tester.pumpAndSettle();

        await tester.pageBack();
        await tester.pumpAndSettle();

        expect(find.text('डैशबोर्ड'), findsWidgets);
        expect(find.text('संपत्तियां'), findsOneWidget);
      },
    );
  });
}

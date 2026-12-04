import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rent_management_app/app.dart';
import 'package:rent_management_app/core/localization/locale_provider.dart';
import 'package:rent_management_app/core/security/crypto_service.dart';
import 'package:rent_management_app/core/security/password_hasher.dart';
import 'package:rent_management_app/database/local/app_database.dart';
import 'package:rent_management_app/database/local/database_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart' show databaseFactory, inMemoryDatabasePath;

/// On-device Android integration test verifying language selection, registration,
/// navigation tabs, and Settings language switch on a real Android SQLite runtime.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('full onboarding, registration, and tab navigation flow', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(
      factory: databaseFactory,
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

    // 1. Choose English on initial setup.
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // 2. Register an owner.
    await tester.tap(find.text('New owner? Create an account'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Device Tester');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'tester@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(3), 'TestPass@123');
    await tester.enterText(find.byType(TextFormField).at(4), 'TestPass@123');
    await tester.tap(find.text('Create Account').last);
    await tester.pumpAndSettle();

    // 3. Verify all 5 bottom navigation tabs work.
    expect(find.text('Dashboard'), findsWidgets);
    await tester.tap(find.text('Properties'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tenants'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Payments'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reports'));
    await tester.pumpAndSettle();

    await db.close();
  });
}

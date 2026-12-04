import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rent_management_app/app.dart';
import 'package:rent_management_app/core/localization/locale_provider.dart';
import 'package:rent_management_app/core/utils/money_utils.dart';
import 'package:rent_management_app/features/authentication/presentation/auth_provider.dart';
import 'package:rent_management_app/features/dashboard/data/dashboard_repository.dart';
import 'package:rent_management_app/features/dashboard/presentation/dashboard_providers.dart';
import 'package:rent_management_app/features/payments/data/rent_payment_repository.dart';
import 'package:rent_management_app/features/payments/presentation/payment_providers.dart';
import 'package:rent_management_app/features/properties/data/property_repository.dart';
import 'package:rent_management_app/features/properties/presentation/property_providers.dart';
import 'package:rent_management_app/features/reports/data/reports_repository.dart';
import 'package:rent_management_app/features/reports/presentation/report_providers.dart';
import 'package:rent_management_app/features/tenants/data/tenant_repository.dart';
import 'package:rent_management_app/features/tenants/presentation/tenant_providers.dart';
import 'package:rent_management_app/models/owner_model.dart';
import 'package:rent_management_app/models/room_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TestAuthNotifier extends AuthNotifier {
  @override
  Future<OwnerModel?> build() async => null;

  @override
  Future<void> register({
    required String fullName,
    required String email,
    required String password,
    String? phone,
    String? recoveryQuestion,
    String? recoveryAnswer,
    String preferredLocale = 'en',
  }) async {
    const now = 1700000000000;
    state = AsyncData(
      OwnerModel(
        ownerId: 'test-owner-1',
        fullName: fullName.trim(),
        email: email.trim().toLowerCase(),
        passwordHash: 'hash',
        passwordSalt: 'salt',
        preferredLocale: preferredLocale,
        createdAt: now,
        updatedAt: now,
      ),
    );
  }

  @override
  Future<void> updateProfile({
    required String fullName,
    String? phone,
    int? defaultDueDay,
    String? preferredLocale,
  }) async {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(
      current.copyWith(
        fullName: fullName,
        phone: phone,
        defaultDueDay: defaultDueDay,
        preferredLocale: preferredLocale,
      ),
    );
  }
}

void main() {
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

        const emptyRentSummary = PeriodRentSummary(
          currentMonthExpectedPaise: 0,
          currentMonthCollectedPaise: 0,
          currentMonthPendingPaise: 0,
          previousOutstandingPaise: 0,
        );
        const emptySnapshot = DashboardSnapshot(
          totalProperties: 0,
          totalBuildings: 0,
          totalFloors: 0,
          totalRooms: 0,
          totalCapacity: 0,
          occupiedRooms: 0,
          vacantRooms: 0,
          occupiedSlots: 0,
          activeTenants: 0,
          rentSummary: emptyRentSummary,
          depositsHeldPaise: 0,
          totalExpensesPaise: 0,
          monthlySeries: <MonthlyChartPoint>[],
          yearlySeries: <MonthlyChartPoint>[],
          recentPayments: <PaymentListItem>[],
          recentTenants: [],
          upcomingDueRents: <RentRecordSummary>[],
          overdueRents: <RentRecordSummary>[],
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              sharedPreferencesProvider.overrideWithValue(prefs),
              authProvider.overrideWith(_TestAuthNotifier.new),
              dashboardSnapshotProvider.overrideWith((_) async => emptySnapshot),
              propertySummariesProvider.overrideWith(
                (_) async => const <PropertySummary>[],
              ),
              allOwnerRoomsProvider.overrideWith(
                (_) async => const <RoomModel>[],
              ),
              tenantsListProvider.overrideWith(
                (_) async => const <TenantListItem>[],
              ),
              periodRentSummaryProvider.overrideWith(
                (_) async => emptyRentSummary,
              ),
              rentRecordsProvider.overrideWith(
                (_) async => const <RentRecordSummary>[],
              ),
              paymentsListProvider.overrideWith(
                (_) async => const <PaymentListItem>[],
              ),
              activeReportDataProvider.overrideWith(
                (_) async => const ReportTableData(
                  reportType: ReportType.monthlyRentCollection,
                  columns: <String>[],
                  rows: <List<String>>[],
                  summaryTotals: <String, String>{},
                ),
              ),
            ],
            child: const RentManagementApp(),
          ),
        );
        await tester.pumpAndSettle();

        // Select Marathi on initial setup.
        await tester.tap(find.text('मराठी (Marathi)'));
        await tester.pumpAndSettle();
        final continueBtn = find.text('पुढे जा');
        await tester.ensureVisible(continueBtn);
        await tester.tap(continueBtn);
        await tester.pumpAndSettle();

        // Should now land on Marathi Login screen.
        expect(find.text('मालक लॉगिन'), findsOneWidget);
        final createPrompt = find.text('नवीन मालक आहात? खाते तयार करा');
        await tester.ensureVisible(createPrompt);
        await tester.tap(createPrompt);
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
        final submitBtn = find.widgetWithText(FilledButton, 'खाते तयार करा');
        await tester.ensureVisible(submitBtn);
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();

        // Verify 5 bottom navigation destinations render in Marathi.
        final navBar = find.byType(NavigationBar);
        expect(
          find.descendant(of: navBar, matching: find.text('डॅशबोर्ड')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: navBar, matching: find.text('मालमत्ता')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: navBar, matching: find.text('भाडेकरू')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: navBar, matching: find.text('देयके')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: navBar, matching: find.text('अहवाल')),
          findsOneWidget,
        );

        // Open Settings and switch to Hindi.
        await tester.tap(find.byIcon(Icons.settings_outlined));
        await tester.pumpAndSettle();
        await tester.tap(find.text('ॲपची भाषा'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('हिन्दी (Hindi)'));
        await tester.pumpAndSettle();

        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();

        expect(
          find.descendant(of: navBar, matching: find.text('डैशबोर्ड')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: navBar, matching: find.text('संपत्तियां')),
          findsOneWidget,
        );
      },
    );
  });
}

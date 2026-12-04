import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rent_management_app/core/constants/app_enums.dart';
import 'package:rent_management_app/database/local/database_providers.dart';
import 'package:rent_management_app/features/authentication/presentation/auth_provider.dart';
import 'package:rent_management_app/features/expenses/data/expense_repository.dart';
import 'package:rent_management_app/l10n/app_localizations.dart';

final expenseRepositoryProvider = Provider<ExpenseRepository>((ref) {
  return ExpenseRepository(database: ref.watch(appDatabaseProvider));
});

class ExpenseFilterState {
  const ExpenseFilterState({
    required this.month,
    required this.year,
    this.propertyId,
    this.category,
  });

  final int month;
  final int year;
  final String? propertyId;
  final ExpenseCategory? category;

  ExpenseFilterState copyWith({
    int? month,
    int? year,
    String? propertyId,
    bool clearProperty = false,
    ExpenseCategory? category,
    bool clearCategory = false,
  }) {
    return ExpenseFilterState(
      month: month ?? this.month,
      year: year ?? this.year,
      propertyId: clearProperty ? null : (propertyId ?? this.propertyId),
      category: clearCategory ? null : (category ?? this.category),
    );
  }
}

class ExpenseFilterNotifier extends Notifier<ExpenseFilterState> {
  @override
  ExpenseFilterState build() {
    final now = DateTime.now();
    return ExpenseFilterState(month: now.month, year: now.year);
  }

  void setMonthYear(int month, int year) =>
      state = state.copyWith(month: month, year: year);

  void setProperty(String? id) => state = id == null
      ? state.copyWith(clearProperty: true)
      : state.copyWith(propertyId: id);
}

final expenseFilterProvider =
    NotifierProvider<ExpenseFilterNotifier, ExpenseFilterState>(
  ExpenseFilterNotifier.new,
);

final expensesListProvider = FutureProvider<List<ExpenseListItem>>((ref) {
  final ownerId = ref.watch(currentOwnerIdProvider);
  if (ownerId == null) return const <ExpenseListItem>[];
  final filter = ref.watch(expenseFilterProvider);
  return ref.watch(expenseRepositoryProvider).listExpenses(
        ownerId: ownerId,
        propertyId: filter.propertyId,
        month: filter.month,
        year: filter.year,
        category: filter.category,
      );
});

String expenseCategoryLabel(ExpenseCategory cat, AppLocalizations l10n) {
  switch (cat) {
    case ExpenseCategory.electricity:
      return l10n.expenseCatElectricity;
    case ExpenseCategory.water:
      return l10n.expenseCatWater;
    case ExpenseCategory.repairs:
      return l10n.expenseCatRepairs;
    case ExpenseCategory.maintenance:
      return l10n.expenseCatMaintenance;
    case ExpenseCategory.cleaning:
      return l10n.expenseCatCleaning;
    case ExpenseCategory.painting:
      return l10n.expenseCatPainting;
    case ExpenseCategory.plumbing:
      return l10n.expenseCatPlumbing;
    case ExpenseCategory.security:
      return l10n.expenseCatSecurity;
    case ExpenseCategory.other:
      return l10n.expenseCatOther;
  }
}

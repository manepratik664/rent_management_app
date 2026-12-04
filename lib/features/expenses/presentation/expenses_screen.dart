import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rent_management_app/core/constants/app_enums.dart';
import 'package:rent_management_app/core/utils/money_utils.dart';
import 'package:rent_management_app/core/utils/validators.dart';
import 'package:rent_management_app/features/authentication/presentation/auth_provider.dart';
import 'package:rent_management_app/features/dashboard/presentation/dashboard_providers.dart';
import 'package:rent_management_app/features/expenses/presentation/expense_providers.dart';
import 'package:rent_management_app/features/occupancy/presentation/occupancy_l10n.dart';
import 'package:rent_management_app/features/properties/presentation/property_providers.dart';
import 'package:rent_management_app/l10n/app_localizations.dart';
import 'package:rent_management_app/models/expense_model.dart';
import 'package:rent_management_app/models/room_model.dart';
import 'package:rent_management_app/shared/widgets/empty_state_card.dart';

/// Property and room expense management screen with monthly filtering.
class ExpensesScreen extends ConsumerWidget {
  const ExpensesScreen({super.key});

  Future<void> _showExpenseDialog(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n, {
    ExpenseModel? existing,
  }) async {
    final properties = ref.read(propertySummariesProvider).value ?? const [];
    if (properties.isEmpty) return;
    final allRooms = ref.read(allOwnerRoomsProvider).value ?? const <RoomModel>[];

    final formKey = GlobalKey<FormState>();
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final amountCtrl = TextEditingController(
      text: existing != null
          ? (existing.amountPaise / 100).toStringAsFixed(0)
          : '',
    );
    final notesCtrl = TextEditingController(text: existing?.notes ?? '');

    var propId = existing?.propertyId ?? properties.first.property.propertyId;
    var roomId = existing?.roomId;
    var category = existing?.category ?? ExpenseCategory.maintenance;
    var method = existing?.paymentMethod ?? PaymentMethod.cash;
    var expDate = existing != null
        ? DateTime.fromMillisecondsSinceEpoch(existing.expenseDate)
        : DateTime.now();

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          final propRooms =
              allRooms.where((r) => r.propertyId == propId).toList();
          return AlertDialog(
            title: Text(
              existing == null ? l10n.expenseAddTitle : l10n.expenseEditTitle,
            ),
            content: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: titleCtrl,
                      decoration: InputDecoration(
                        labelText: l10n.expenseTitleLabel,
                      ),
                      validator: (v) =>
                          AppValidators.requiredField(v, l10n.valRequired),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: propId,
                      decoration: InputDecoration(labelText: l10n.navProperties),
                      items: properties
                          .map(
                            (p) => DropdownMenuItem(
                              value: p.property.propertyId,
                              child: Text(p.property.name),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) {
                          setDialogState(() {
                            propId = v;
                            roomId = null;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String?>(
                      initialValue:
                          propRooms.any((r) => r.roomId == roomId) ? roomId : null,
                      decoration: InputDecoration(
                        labelText: l10n.expenseRoomOptionalLabel,
                      ),
                      items: [
                        DropdownMenuItem<String?>(
                          value: null,
                          child: Text(l10n.expenseAllRoomsOption),
                        ),
                        for (final r in propRooms)
                          DropdownMenuItem<String?>(
                            value: r.roomId,
                            child: Text(r.roomNumber),
                          ),
                      ],
                      onChanged: (v) => setDialogState(() => roomId = v),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<ExpenseCategory>(
                      initialValue: category,
                      decoration: InputDecoration(
                        labelText: l10n.expenseCategoryLabel,
                      ),
                      items: ExpenseCategory.values
                          .map(
                            (c) => DropdownMenuItem(
                              value: c,
                              child: Text(expenseCategoryLabel(c, l10n)),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setDialogState(() => category = v);
                      },
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: amountCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: l10n.paymentAmountLabel,
                      ),
                      validator: (v) {
                        final p = MoneyUtils.parseRupeesToPaise(v ?? '');
                        return (p == null || p <= 0)
                            ? l10n.valInvalidAmount
                            : null;
                      },
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<PaymentMethod>(
                      initialValue: method,
                      decoration: InputDecoration(
                        labelText: l10n.paymentMethodLabel,
                      ),
                      items: PaymentMethod.values
                          .map(
                            (m) => DropdownMenuItem(
                              value: m,
                              child: Text(paymentMethodLabel(m, l10n)),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setDialogState(() => method = v);
                      },
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.expenseDateLabel),
                      subtitle: Text(DateFormat.yMMMd().format(expDate)),
                      trailing: const Icon(Icons.calendar_today),
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: expDate,
                          firstDate: DateTime(2015),
                          lastDate: DateTime.now().add(const Duration(days: 30)),
                        );
                        if (picked != null) {
                          setDialogState(() => expDate = picked);
                        }
                      },
                    ),
                    TextFormField(
                      controller: notesCtrl,
                      decoration: InputDecoration(
                        labelText: l10n.paymentNotesLabel,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(l10n.actionCancel),
              ),
              FilledButton(
                onPressed: () {
                  if (formKey.currentState?.validate() ?? false) {
                    Navigator.pop(dialogContext, true);
                  }
                },
                child: Text(l10n.actionSave),
              ),
            ],
          );
        },
      ),
    );

    if (saved == true) {
      final ownerId = ref.read(currentOwnerIdProvider);
      if (ownerId != null) {
        final amount = MoneyUtils.parseRupeesToPaise(amountCtrl.text)!;
        final repo = ref.read(expenseRepositoryProvider);
        if (existing == null) {
          await repo.addExpense(
            ownerId: ownerId,
            propertyId: propId,
            roomId: roomId,
            title: titleCtrl.text,
            category: category,
            amountPaise: amount,
            expenseDateEpochMs: expDate.toUtc().millisecondsSinceEpoch,
            paymentMethod: method,
            notes: notesCtrl.text,
          );
        } else {
          await repo.updateExpense(
            ownerId: ownerId,
            updated: existing.copyWith(
              propertyId: propId,
              roomId: roomId,
              clearRoomId: roomId == null,
              title: titleCtrl.text.trim(),
              category: category,
              amountPaise: amount,
              expenseDate: expDate.toUtc().millisecondsSinceEpoch,
              paymentMethod: method,
              notes: notesCtrl.text.trim(),
            ),
          );
        }
        ref.invalidate(expensesListProvider);
        ref.invalidate(dashboardSnapshotProvider);
      }
    }

    titleCtrl.dispose();
    amountCtrl.dispose();
    notesCtrl.dispose();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final filter = ref.watch(expenseFilterProvider);
    final expensesAsync = ref.watch(expensesListProvider);
    final properties = ref.watch(propertySummariesProvider).value ?? const [];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.menuExpenses)),
      floatingActionButton: properties.isEmpty
          ? null
          : FloatingActionButton.extended(
              heroTag: 'expenses_fab',
              onPressed: () => _showExpenseDialog(context, ref, l10n),
              icon: const Icon(Icons.add),
              label: Text(l10n.expenseAddTitle),
            ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () {
                    final prev = DateTime(filter.year, filter.month - 1);
                    ref
                        .read(expenseFilterProvider.notifier)
                        .setMonthYear(prev.month, prev.year);
                  },
                ),
                Text(
                  DateFormat.yMMM().format(DateTime(filter.year, filter.month)),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () {
                    final next = DateTime(filter.year, filter.month + 1);
                    ref
                        .read(expenseFilterProvider.notifier)
                        .setMonthYear(next.month, next.year);
                  },
                ),
                const Spacer(),
                if (properties.isNotEmpty)
                  DropdownButton<String?>(
                    value: filter.propertyId,
                    underline: const SizedBox.shrink(),
                    hint: Text(l10n.tenantFilterProperty),
                    items: [
                      DropdownMenuItem<String?>(
                        value: null,
                        child: Text(l10n.tenantFilterProperty),
                      ),
                      for (final p in properties)
                        DropdownMenuItem<String?>(
                          value: p.property.propertyId,
                          child: Text(p.property.name),
                        ),
                    ],
                    onChanged: (id) =>
                        ref.read(expenseFilterProvider.notifier).setProperty(id),
                  ),
              ],
            ),
          ),
          Expanded(
            child: expensesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text(e.toString())),
              data: (items) {
                if (items.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: EmptyStateCard(
                        icon: Icons.receipt_long_outlined,
                        title: l10n.expenseEmptyTitle,
                        subtitle: l10n.expenseEmptySubtitle,
                      ),
                    ),
                  );
                }
                final totalPaise = items.fold<int>(
                  0,
                  (sum, e) => sum + e.expense.amountPaise,
                );
                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                  children: [
                    Card(
                      child: ListTile(
                        title: Text(l10n.kpiTotalExpenses),
                        trailing: Text(
                          MoneyUtils.formatPaise(totalPaise),
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    for (final item in items) ...[
                      Card(
                        child: ListTile(
                          title: Text(item.expense.title),
                          subtitle: Text(
                            '${expenseCategoryLabel(item.expense.category, l10n)} · ${item.propertyName}'
                            '${item.roomNumber != null ? ' (${item.roomNumber})' : ''}'
                            ' · ${DateFormat.yMMMd().format(DateTime.fromMillisecondsSinceEpoch(item.expense.expenseDate))}',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                MoneyUtils.formatPaise(
                                  item.expense.amountPaise,
                                ),
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () async {
                                  final ok = await showDialog<bool>(
                                    context: context,
                                    builder: (dCtx) => AlertDialog(
                                      title: Text(l10n.actionDelete),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(dCtx, false),
                                          child: Text(l10n.actionCancel),
                                        ),
                                        FilledButton(
                                          onPressed: () =>
                                              Navigator.pop(dCtx, true),
                                          child: Text(l10n.actionDelete),
                                        ),
                                      ],
                                    ),
                                  );
                                  if (ok == true) {
                                    final ownerId =
                                        ref.read(currentOwnerIdProvider);
                                    if (ownerId != null) {
                                      await ref
                                          .read(expenseRepositoryProvider)
                                          .deleteExpense(
                                            ownerId: ownerId,
                                            expenseId: item.expense.expenseId,
                                          );
                                      ref.invalidate(expensesListProvider);
                                      ref.invalidate(dashboardSnapshotProvider);
                                    }
                                  }
                                },
                              ),
                            ],
                          ),
                          onTap: () => _showExpenseDialog(
                            context,
                            ref,
                            l10n,
                            existing: item.expense,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

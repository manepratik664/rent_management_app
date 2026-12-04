import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rent_management_app/core/constants/app_enums.dart';
import 'package:rent_management_app/core/utils/money_utils.dart';
import 'package:rent_management_app/features/authentication/presentation/auth_provider.dart';
import 'package:rent_management_app/features/deposits/data/deposit_repository.dart';
import 'package:rent_management_app/features/occupancy/presentation/occupancy_l10n.dart';
import 'package:rent_management_app/features/occupancy/presentation/occupancy_providers.dart';
import 'package:rent_management_app/features/payments/presentation/payment_providers.dart';
import 'package:rent_management_app/l10n/app_localizations.dart';
import 'package:rent_management_app/shared/widgets/empty_state_card.dart';

/// Separate security deposit ledger isolated from monthly rental income.
class DepositsScreen extends ConsumerWidget {
  const DepositsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final depositsAsync = ref.watch(depositsListProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.menuDeposits)),
      body: depositsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (deposits) {
          if (deposits.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: EmptyStateCard(
                  icon: Icons.lock_outline,
                  title: l10n.depositEmptyTitle,
                  subtitle: l10n.depositEmptySubtitle,
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: deposits.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final item = deposits[index];
              final d = item.deposit;
              return Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.all(14),
                  leading: const CircleAvatar(child: Icon(Icons.lock_outline)),
                  title: Text(
                    '${item.tenantName} · ${item.propertyName} (${item.roomNumber})',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      '${l10n.depositExpectedLabel}: ${MoneyUtils.formatPaise(d.expectedAmountPaise)} · '
                      '${l10n.depositReceivedLabel}: ${MoneyUtils.formatPaise(d.receivedAmountPaise)} · '
                      '${l10n.depositHeldLabel}: ${MoneyUtils.formatPaise(d.balanceHeldPaise)}',
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => _DepositDetailScreen(summary: item),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _DepositDetailScreen extends ConsumerWidget {
  const _DepositDetailScreen({required this.summary});

  final DepositSummary summary;

  Future<void> _recordEntryDialog(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) async {
    final formKey = GlobalKey<FormState>();
    final amountCtrl = TextEditingController();
    final reasonCtrl = TextEditingController();
    var txnType = 'received';
    var method = PaymentMethod.upi;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(l10n.depositRecordTxnButton),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: txnType,
                  items: [
                    DropdownMenuItem(
                      value: 'received',
                      child: Text(l10n.depositTxnTypeReceived),
                    ),
                    DropdownMenuItem(
                      value: 'deduction',
                      child: Text(l10n.depositTxnTypeDeduction),
                    ),
                    DropdownMenuItem(
                      value: 'refund',
                      child: Text(l10n.depositTxnTypeRefund),
                    ),
                  ],
                  onChanged: (v) {
                    if (v != null) setDialogState(() => txnType = v);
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
                    return (p == null || p <= 0) ? l10n.valInvalidAmount : null;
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
                const SizedBox(height: 10),
                TextFormField(
                  controller: reasonCtrl,
                  decoration: InputDecoration(
                    labelText: l10n.paymentNotesLabel,
                  ),
                ),
              ],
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
        ),
      ),
    );

    if (confirmed == true) {
      final ownerId = ref.read(currentOwnerIdProvider);
      if (ownerId != null) {
        final amount = MoneyUtils.parseRupeesToPaise(amountCtrl.text)!;
        await ref.read(depositRepositoryProvider).recordTransaction(
              ownerId: ownerId,
              depositId: summary.deposit.depositId,
              txnType: txnType,
              amountPaise: amount,
              txnDateEpochMs: DateTime.now().toUtc().millisecondsSinceEpoch,
              paymentMethod: method,
              reason: reasonCtrl.text,
            );
        ref.invalidate(depositsListProvider);
        ref.invalidate(depositTransactionsProvider(summary.deposit.depositId));
        ref.invalidate(activeTenanciesProvider);
      }
    }

    amountCtrl.dispose();
    reasonCtrl.dispose();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final deposits = ref.watch(depositsListProvider).value ?? const [];
    final live = deposits
            .where((d) => d.deposit.depositId == summary.deposit.depositId)
            .firstOrNull ??
        summary;
    final d = live.deposit;
    final txnsAsync = ref.watch(depositTransactionsProvider(d.depositId));

    return Scaffold(
      appBar: AppBar(title: Text(live.tenantName)),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'deposits_fab',
        onPressed: () => _recordEntryDialog(context, ref, l10n),
        icon: const Icon(Icons.add),
        label: Text(l10n.depositRecordTxnButton),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _Row(
                    l10n.depositExpectedLabel,
                    MoneyUtils.formatPaise(d.expectedAmountPaise),
                  ),
                  _Row(
                    l10n.depositReceivedLabel,
                    MoneyUtils.formatPaise(d.receivedAmountPaise),
                  ),
                  _Row(
                    l10n.depositDeductedLabel,
                    MoneyUtils.formatPaise(d.deductedAmountPaise),
                  ),
                  _Row(
                    l10n.depositRefundedLabel,
                    MoneyUtils.formatPaise(d.refundedAmountPaise),
                  ),
                  const Divider(),
                  _Row(
                    l10n.depositHeldLabel,
                    MoneyUtils.formatPaise(d.balanceHeldPaise),
                    bold: true,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          txnsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text(e.toString()),
            data: (txns) => Column(
              children: [
                for (final t in txns) ...[
                  Card(
                    child: ListTile(
                      title: Text(
                        '${t.txnType.toUpperCase()} · ${MoneyUtils.formatPaise(t.amountPaise)}',
                      ),
                      subtitle: Text(
                        '${DateFormat.yMMMd().format(DateTime.fromMillisecondsSinceEpoch(t.txnDate))} · ${paymentMethodLabel(t.paymentMethod, l10n)}${t.reason != null ? ' · ${t.reason}' : ''}',
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value, {this.bold = false});
  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            value,
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

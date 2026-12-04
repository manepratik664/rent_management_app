import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rent_management_app/core/constants/app_enums.dart';
import 'package:rent_management_app/core/theme/app_theme.dart';
import 'package:rent_management_app/core/utils/money_utils.dart';
import 'package:rent_management_app/features/authentication/presentation/auth_provider.dart';
import 'package:rent_management_app/features/dashboard/presentation/dashboard_providers.dart';
import 'package:rent_management_app/features/occupancy/presentation/occupancy_l10n.dart';
import 'package:rent_management_app/features/occupancy/presentation/occupancy_providers.dart';
import 'package:rent_management_app/features/payments/data/rent_payment_repository.dart';
import 'package:rent_management_app/features/payments/presentation/payment_l10n.dart';
import 'package:rent_management_app/features/payments/presentation/payment_providers.dart';
import 'package:rent_management_app/features/payments/presentation/record_payment_screen.dart';
import 'package:rent_management_app/features/properties/presentation/property_providers.dart';
import 'package:rent_management_app/features/receipts/presentation/receipt_preview_screen.dart';
import 'package:rent_management_app/features/tenants/presentation/tenant_l10n.dart';
import 'package:rent_management_app/features/tenants/presentation/tenant_providers.dart';
import 'package:rent_management_app/l10n/app_localizations.dart';
import 'package:rent_management_app/services/pdf_export_service.dart';
import 'package:rent_management_app/shared/widgets/empty_state_card.dart';

/// Payments & Monthly Rent tab supporting rent generation, partial/multi payments, and reversals.
class PaymentsScreen extends ConsumerStatefulWidget {
  const PaymentsScreen({super.key});

  @override
  ConsumerState<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends ConsumerState<PaymentsScreen> {
  int _activeSegment = 0; // 0 = Monthly Dues, 1 = Payment History

  Future<void> _generateRentDialog(
    BuildContext context,
    PaymentPeriodFilter filter,
    AppLocalizations l10n,
  ) async {
    var prorate = true;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(l10n.rentGenerateButton),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                DateFormat.yMMMM().format(DateTime(filter.year, filter.month)),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: prorate,
                onChanged: (v) => setDialogState(() => prorate = v ?? true),
                title: Text(l10n.rentProrateOption),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l10n.actionCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(l10n.actionConfirm),
            ),
          ],
        ),
      ),
    );
    if (confirmed != true) return;

    final ownerId = ref.read(currentOwnerIdProvider);
    if (ownerId == null) return;
    final count = await ref.read(rentPaymentRepositoryProvider).generateMonthlyRent(
          ownerId: ownerId,
          billingMonth: filter.month,
          billingYear: filter.year,
          prorateMidMonth: prorate,
        );
    ref.invalidate(rentRecordsProvider);
    ref.invalidate(periodRentSummaryProvider);
    ref.invalidate(tenantsListProvider);
    ref.invalidate(dashboardSnapshotProvider);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.rentGeneratedCount(count))),
      );
    }
  }

  Future<void> _confirmReversePayment(
    BuildContext context,
    PaymentListItem item,
    AppLocalizations l10n,
  ) async {
    final reasonCtrl = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.paymentReverseConfirmTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.paymentReverseConfirmBody),
            const SizedBox(height: 12),
            TextField(
              controller: reasonCtrl,
              decoration: InputDecoration(
                labelText: l10n.paymentReversalReasonLabel,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.paymentReverseAction),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      reasonCtrl.dispose();
      return;
    }

    final ownerId = ref.read(currentOwnerIdProvider);
    if (ownerId == null) {
      reasonCtrl.dispose();
      return;
    }
    try {
      await ref.read(rentPaymentRepositoryProvider).reversePayment(
            ownerId: ownerId,
            originalPaymentId: item.payment.paymentId,
            reason: reasonCtrl.text,
          );
      ref.invalidate(rentRecordsProvider);
      ref.invalidate(paymentsListProvider);
      ref.invalidate(periodRentSummaryProvider);
      ref.invalidate(tenantsListProvider);
      ref.invalidate(activeTenanciesProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.paymentReversedSuccess)),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(mapPaymentErrorMessage(e, l10n))),
        );
      }
    } finally {
      reasonCtrl.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final filter = ref.watch(paymentFilterProvider);
    final summaryAsync = ref.watch(periodRentSummaryProvider);
    final rentsAsync = ref.watch(rentRecordsProvider);
    final paymentsAsync = ref.watch(paymentsListProvider);
    final properties = ref.watch(propertySummariesProvider).value ?? const [];

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'payments_fab',
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const RecordPaymentScreen(),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: Text(l10n.paymentRecordTitle),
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
                        .read(paymentFilterProvider.notifier)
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
                        .read(paymentFilterProvider.notifier)
                        .setMonthYear(next.month, next.year);
                  },
                ),
                const Spacer(),
                FilledButton.tonalIcon(
                  onPressed: () => _generateRentDialog(context, filter, l10n),
                  icon: const Icon(Icons.autorenew, size: 18),
                  label: Text(l10n.rentGenerateButton),
                ),
              ],
            ),
          ),
          summaryAsync.when(
            loading: () => const SizedBox.shrink(),
            error: (_, _) => const SizedBox.shrink(),
            data: (sum) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _MiniMetric(
                              label: l10n.kpiExpectedRent,
                              value: MoneyUtils.formatPaise(
                                sum.currentMonthExpectedPaise,
                              ),
                            ),
                          ),
                          Expanded(
                            child: _MiniMetric(
                              label: l10n.kpiCollectedRent,
                              value: MoneyUtils.formatPaise(
                                sum.currentMonthCollectedPaise,
                              ),
                              color: AppTheme.successColor,
                            ),
                          ),
                          Expanded(
                            child: _MiniMetric(
                              label: l10n.kpiPendingRent,
                              value: MoneyUtils.formatPaise(
                                sum.currentMonthPendingPaise,
                              ),
                              color: AppTheme.warningColor,
                            ),
                          ),
                        ],
                      ),
                      if (sum.previousOutstandingPaise > 0) ...[
                        const Divider(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              l10n.kpiPreviousOutstanding,
                              style: theme.textTheme.labelMedium,
                            ),
                            Text(
                              MoneyUtils.formatPaise(
                                sum.previousOutstandingPaise,
                              ),
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: AppTheme.dangerColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: SegmentedButton<int>(
              segments: [
                ButtonSegment<int>(value: 0, label: Text(l10n.rentDuesTab)),
                ButtonSegment<int>(
                  value: 1,
                  label: Text(l10n.paymentHistoryTab),
                ),
              ],
              selected: <int>{_activeSegment},
              onSelectionChanged: (sel) =>
                  setState(() => _activeSegment = sel.first),
            ),
          ),
          if (_activeSegment == 0)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
              child: Row(
                children: [
                  ChoiceChip(
                    label: Text(l10n.tenantFilterAll),
                    selected: filter.statusFilter == null,
                    onSelected: (_) =>
                        ref.read(paymentFilterProvider.notifier).setStatus(null),
                  ),
                  const SizedBox(width: 8),
                  for (final st in RentPaymentStatus.values) ...[
                    ChoiceChip(
                      label: Text(paymentStatusLabel(st, l10n)),
                      selected: filter.statusFilter == st,
                      onSelected: (_) => ref
                          .read(paymentFilterProvider.notifier)
                          .setStatus(st),
                    ),
                    const SizedBox(width: 8),
                  ],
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
                      onChanged: (id) => ref
                          .read(paymentFilterProvider.notifier)
                          .setProperty(id),
                    ),
                ],
              ),
            ),
          Expanded(
            child: _activeSegment == 0
                ? rentsAsync.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (e, _) => Center(child: Text(e.toString())),
                    data: (rents) {
                      if (rents.isEmpty) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: EmptyStateCard(
                              icon: Icons.payments_outlined,
                              title: l10n.emptyPaymentsTitle,
                              subtitle: l10n.emptyPaymentsSubtitle,
                            ),
                          ),
                        );
                      }
                      return ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                        itemCount: rents.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final r = rents[index];
                          final stColor = paymentStatusColor(r.status, theme);
                          final dueStr = DateFormat.MMMd().format(
                            DateTime.fromMillisecondsSinceEpoch(
                              r.rentRecord.dueDate,
                            ),
                          );
                          return Card(
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          '${r.tenantName} · ${r.propertyName} (${r.roomNumber})',
                                          style: theme.textTheme.titleSmall
                                              ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color:
                                              stColor.withValues(alpha: 0.12),
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          paymentStatusLabel(r.status, l10n),
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                            color: stColor,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '${l10n.rentDueDateLabel}: $dueStr${r.rentRecord.isProrated ? ' · ${l10n.rentProratedBadge}' : ''}',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          '${l10n.tenantMonthlyLabel}: ${MoneyUtils.formatPaise(r.rentRecord.expectedAmountPaise)} · ${l10n.tenantReceivedLabel}: ${MoneyUtils.formatPaise(r.allocatedPaidPaise)} · ${l10n.tenantPendingLabel}: ${MoneyUtils.formatPaise(r.pendingPaise)}',
                                          style: theme.textTheme.labelMedium,
                                        ),
                                      ),
                                      if (r.pendingPaise > 0)
                                        FilledButton.tonal(
                                          onPressed: () {
                                            Navigator.of(context).push(
                                              MaterialPageRoute<void>(
                                                builder: (_) =>
                                                    RecordPaymentScreen(
                                                  preselectedTenancyId:
                                                      r.rentRecord.tenancyId,
                                                  preselectedRentId:
                                                      r.rentRecord.rentId,
                                                  initialAmountPaise:
                                                      r.pendingPaise,
                                                ),
                                              ),
                                            );
                                          },
                                          child: Text(l10n.payNowButton),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  )
                : paymentsAsync.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (e, _) => Center(child: Text(e.toString())),
                    data: (payments) {
                      if (payments.isEmpty) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: EmptyStateCard(
                              icon: Icons.receipt_long_outlined,
                              title: l10n.emptyPaymentsTitle,
                              subtitle: l10n.emptyPaymentsSubtitle,
                            ),
                          ),
                        );
                      }
                      return ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                        itemCount: payments.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final item = payments[index];
                          final p = item.payment;
                          final dtStr = DateFormat.yMMMd().format(
                            DateTime.fromMillisecondsSinceEpoch(p.paymentDate),
                          );
                          return Card(
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: p.isReversal
                                    ? AppTheme.dangerColor.withValues(alpha: 0.14)
                                    : AppTheme.successColor
                                        .withValues(alpha: 0.14),
                                child: Icon(
                                  p.isReversal
                                      ? Icons.undo_rounded
                                      : Icons.receipt_outlined,
                                  color: p.isReversal
                                      ? AppTheme.dangerColor
                                      : AppTheme.successColor,
                                ),
                              ),
                              title: Text(
                                '${item.tenantName} · ${MoneyUtils.formatPaise(p.amountPaise)}',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              subtitle: Text(
                                '${p.receiptNumber} · $dtStr · ${paymentMethodLabel(p.paymentMethod, l10n)}',
                              ),
                              trailing: (!p.isReversal && !item.isAlreadyReversed)
                                  ? Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          tooltip: l10n.receiptViewAction,
                                          icon: const Icon(
                                            Icons.picture_as_pdf_outlined,
                                          ),
                                          onPressed: () {
                                            final ownerName =
                                                ref
                                                    .read(authProvider)
                                                    .value
                                                    ?.fullName ??
                                                'Owner';
                                            final activeList =
                                                ref
                                                    .read(
                                                      activeTenanciesProvider,
                                                    )
                                                    .value ??
                                                const [];
                                            final pending =
                                                activeList
                                                    .where(
                                                      (a) =>
                                                          a.tenancy.tenancyId ==
                                                          p.tenancyId,
                                                    )
                                                    .firstOrNull
                                                    ?.pendingRentPaise ??
                                                0;
                                            Navigator.of(context).push(
                                              MaterialPageRoute<void>(
                                                builder: (_) =>
                                                    ReceiptPreviewScreen(
                                                  receiptData: RentReceiptData(
                                                    receiptNumber:
                                                        p.receiptNumber,
                                                    ownerName: ownerName,
                                                    propertyName:
                                                        item.propertyName,
                                                    propertyAddress:
                                                        item.propertyAddress,
                                                    tenantName: item.tenantName,
                                                    tenantMobile:
                                                        item.tenantMobile,
                                                    roomNumber: item.roomNumber,
                                                    paymentDateEpochMs:
                                                        p.paymentDate,
                                                    billingMonthLabel:
                                                        DateFormat.yMMM().format(
                                                      DateTime(
                                                        p.paymentYear,
                                                        p.paymentMonth,
                                                      ),
                                                    ),
                                                    amountPaidPaise:
                                                        p.amountPaise,
                                                    paymentMethodLabel:
                                                        paymentMethodLabel(
                                                      p.paymentMethod,
                                                      l10n,
                                                    ),
                                                    transactionRef:
                                                        p.transactionRef,
                                                    remainingBalancePaise:
                                                        pending,
                                                  ),
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                        TextButton(
                                          onPressed: () =>
                                              _confirmReversePayment(
                                            context,
                                            item,
                                            l10n,
                                          ),
                                          child: Text(
                                            l10n.paymentReverseAction,
                                          ),
                                        ),
                                      ],
                                    )
                                  : Chip(
                                      label: Text(
                                        p.isReversal
                                            ? l10n.paymentReversalEntryBadge
                                            : l10n.paymentReversedBadge,
                                      ),
                                    ),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _MiniMetric extends StatelessWidget {
  const _MiniMetric({
    required this.label,
    required this.value,
    this.color,
  });

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}

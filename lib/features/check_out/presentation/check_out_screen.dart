import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rent_management_app/core/constants/app_enums.dart';
import 'package:rent_management_app/core/utils/money_utils.dart';
import 'package:rent_management_app/features/authentication/presentation/auth_provider.dart';
import 'package:rent_management_app/features/occupancy/data/occupancy_repository.dart';
import 'package:rent_management_app/features/occupancy/presentation/occupancy_l10n.dart';
import 'package:rent_management_app/features/occupancy/presentation/occupancy_providers.dart';
import 'package:rent_management_app/features/properties/presentation/property_providers.dart';
import 'package:rent_management_app/features/tenants/presentation/tenant_providers.dart';
import 'package:rent_management_app/l10n/app_localizations.dart';
import 'package:rent_management_app/models/settlement_model.dart';

/// Check-Out and Final Settlement workflow preserving all historical records.
class CheckOutScreen extends ConsumerStatefulWidget {
  const CheckOutScreen({super.key, this.preselectedTenancyId});

  final String? preselectedTenancyId;

  @override
  ConsumerState<CheckOutScreen> createState() => _CheckOutScreenState();
}

class _CheckOutScreenState extends ConsumerState<CheckOutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _leaveReasonCtrl = TextEditingController();
  final _deductionsCtrl = TextEditingController(text: '0');
  final _deductionReasonCtrl = TextEditingController();

  String? _selectedTenancyId;
  DateTime _checkoutDate = DateTime.now();
  DateTime _refundDate = DateTime.now();
  PaymentMethod _refundMethod = PaymentMethod.upi;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _selectedTenancyId = widget.preselectedTenancyId;
  }

  @override
  void dispose() {
    _leaveReasonCtrl.dispose();
    _deductionsCtrl.dispose();
    _deductionReasonCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit(ActiveTenancySummary selected) async {
    final l10n = AppLocalizations.of(context);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final ownerId = ref.read(currentOwnerIdProvider);
    if (ownerId == null) return;

    final deductionsPaise =
        MoneyUtils.parseRupeesToPaise(_deductionsCtrl.text) ?? 0;

    setState(() => _saving = true);
    try {
      await ref.read(occupancyRepositoryProvider).checkOutTenant(
            ownerId: ownerId,
            tenancyId: selected.tenancy.tenancyId,
            checkoutDate: _checkoutDate.toUtc().millisecondsSinceEpoch,
            leaveReason: _leaveReasonCtrl.text,
            validDeductionsPaise: deductionsPaise,
            deductionReason: _deductionReasonCtrl.text,
            refundDate: _refundDate.toUtc().millisecondsSinceEpoch,
            refundMethod: _refundMethod,
          );

      ref.invalidate(tenantsListProvider);
      ref.invalidate(tenantDetailProvider(selected.tenancy.tenantId));
      ref.invalidate(checkInEligibleTenantsProvider);
      ref.invalidate(activeTenanciesProvider);
      ref.invalidate(propertySummariesProvider);
      ref.invalidate(propertyRoomsProvider(selected.tenancy.propertyId));
      ref.invalidate(allOwnerRoomsProvider);
      ref.invalidate(roomDetailProvider(selected.tenancy.roomId));
      ref.invalidate(roomOccupantsProvider(selected.tenancy.roomId));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.checkOutSuccess)),
        );
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(mapOccupancyErrorMessage(e, l10n))),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final activeAsync = ref.watch(activeTenanciesProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.menuCheckOut)),
      body: activeAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (tenancies) {
          if (tenancies.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  l10n.checkOutNoActiveTenancies,
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final selected = tenancies
                  .where((t) => t.tenancy.tenancyId == _selectedTenancyId)
                  .firstOrNull ??
              tenancies.first;

          final deductionsPaise =
              MoneyUtils.parseRupeesToPaise(_deductionsCtrl.text) ?? 0;
          final breakdown = SettlementModel.calculate(
            depositReceivedPaise: selected.depositReceivedPaise,
            validDeductionsPaise: deductionsPaise,
          );

          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                DropdownButtonFormField<String>(
                  initialValue: selected.tenancy.tenancyId,
                  decoration: InputDecoration(
                    labelText: l10n.checkOutSelectTenancy,
                  ),
                  items: tenancies
                      .map(
                        (s) => DropdownMenuItem<String>(
                          value: s.tenancy.tenancyId,
                          child: Text(
                            '${s.tenantName} · ${s.propertyName} (${s.roomNumber})',
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (val) => setState(() => _selectedTenancyId = val),
                ),
                const SizedBox(height: 14),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _SummaryRow(
                          label: l10n.checkOutPendingRentLabel,
                          value: MoneyUtils.formatPaise(
                            selected.pendingRentPaise,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _SummaryRow(
                          label: l10n.checkOutDepositHeldLabel,
                          value: MoneyUtils.formatPaise(
                            selected.depositReceivedPaise,
                          ),
                        ),
                        const Divider(height: 20),
                        _SummaryRow(
                          label: l10n.checkOutRefundAmountLabel,
                          value: MoneyUtils.formatPaise(
                            breakdown.refundAmountPaise,
                          ),
                          valueStyle: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.checkOutDateLabel),
                  subtitle: Text(DateFormat.yMMMd().format(_checkoutDate)),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _checkoutDate,
                      firstDate: DateTime(2015),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (picked != null) setState(() => _checkoutDate = picked);
                  },
                ),
                TextFormField(
                  controller: _leaveReasonCtrl,
                  decoration: InputDecoration(
                    labelText: l10n.checkOutReasonLabel,
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _deductionsCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: l10n.checkOutDeductionsLabel,
                  ),
                  onChanged: (_) => setState(() {}),
                  validator: (v) =>
                      MoneyUtils.parseRupeesToPaise(v ?? '') == null
                          ? l10n.valInvalidAmount
                          : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _deductionReasonCtrl,
                  decoration: InputDecoration(
                    labelText: l10n.checkOutDeductionReasonLabel,
                  ),
                ),
                const SizedBox(height: 14),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.checkOutRefundDateLabel),
                  subtitle: Text(DateFormat.yMMMd().format(_refundDate)),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _refundDate,
                      firstDate: DateTime(2015),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (picked != null) setState(() => _refundDate = picked);
                  },
                ),
                DropdownButtonFormField<PaymentMethod>(
                  initialValue: _refundMethod,
                  decoration: InputDecoration(
                    labelText: l10n.checkOutRefundMethodLabel,
                  ),
                  items: PaymentMethod.values
                      .map(
                        (m) => DropdownMenuItem<PaymentMethod>(
                          value: m,
                          child: Text(paymentMethodLabel(m, l10n)),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _refundMethod = val);
                  },
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _saving ? null : () => _submit(selected),
                  icon: const Icon(Icons.logout_rounded),
                  label: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(l10n.checkOutConfirmButton),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.valueStyle,
  });

  final String label;
  final String value;
  final TextStyle? valueStyle;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label),
        Text(
          value,
          style: valueStyle ??
              Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

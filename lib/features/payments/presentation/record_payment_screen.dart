import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rent_management_app/core/constants/app_enums.dart';
import 'package:rent_management_app/core/utils/money_utils.dart';
import 'package:rent_management_app/features/authentication/presentation/auth_provider.dart';
import 'package:rent_management_app/features/occupancy/presentation/occupancy_l10n.dart';
import 'package:rent_management_app/features/occupancy/presentation/occupancy_providers.dart';
import 'package:rent_management_app/features/payments/presentation/payment_l10n.dart';
import 'package:rent_management_app/features/payments/presentation/payment_providers.dart';
import 'package:rent_management_app/features/tenants/presentation/tenant_providers.dart';
import 'package:rent_management_app/l10n/app_localizations.dart';

/// Records a full or partial rent payment and allocates it to a specific month or FIFO.
class RecordPaymentScreen extends ConsumerStatefulWidget {
  const RecordPaymentScreen({
    super.key,
    this.preselectedTenancyId,
    this.preselectedRentId,
    this.initialAmountPaise,
  });

  final String? preselectedTenancyId;
  final String? preselectedRentId;
  final int? initialAmountPaise;

  @override
  ConsumerState<RecordPaymentScreen> createState() =>
      _RecordPaymentScreenState();
}

class _RecordPaymentScreenState extends ConsumerState<RecordPaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountCtrl;
  final _refCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  String? _selectedTenancyId;
  String? _targetRentId; // null => Auto FIFO
  DateTime _paymentDate = DateTime.now();
  PaymentMethod _method = PaymentMethod.upi;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _selectedTenancyId = widget.preselectedTenancyId;
    _targetRentId = widget.preselectedRentId;
    _amountCtrl = TextEditingController(
      text: widget.initialAmountPaise != null && widget.initialAmountPaise! > 0
          ? (widget.initialAmountPaise! / 100).toStringAsFixed(0)
          : '',
    );
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _refCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final ownerId = ref.read(currentOwnerIdProvider);
    if (ownerId == null || _selectedTenancyId == null) return;

    final amountPaise = MoneyUtils.parseRupeesToPaise(_amountCtrl.text);
    if (amountPaise == null || amountPaise <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.valInvalidAmount)),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      await ref.read(rentPaymentRepositoryProvider).recordPayment(
            ownerId: ownerId,
            tenancyId: _selectedTenancyId!,
            amountPaise: amountPaise,
            paymentDateEpochMs: _paymentDate.toUtc().millisecondsSinceEpoch,
            paymentMethod: _method,
            targetRentId: _targetRentId,
            transactionRef: _refCtrl.text,
            notes: _notesCtrl.text,
          );

      ref.invalidate(rentRecordsProvider);
      ref.invalidate(paymentsListProvider);
      ref.invalidate(periodRentSummaryProvider);
      ref.invalidate(tenantsListProvider);
      ref.invalidate(activeTenanciesProvider);
      ref.invalidate(tenancyRentRecordsProvider(_selectedTenancyId!));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.paymentRecordedSuccess)),
        );
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(mapPaymentErrorMessage(e, l10n))),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final activeAsync = ref.watch(activeTenanciesProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.paymentRecordTitle)),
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

          _selectedTenancyId ??= tenancies.first.tenancy.tenancyId;
          final tenancyRents =
              ref.watch(tenancyRentRecordsProvider(_selectedTenancyId!)).value ??
                  const [];
          final unpaidRents =
              tenancyRents.where((r) => r.pendingPaise > 0).toList();

          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _selectedTenancyId,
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
                  onChanged: (val) => setState(() {
                    _selectedTenancyId = val;
                    _targetRentId = null;
                  }),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String?>(
                  initialValue: unpaidRents.any(
                    (r) => r.rentRecord.rentId == _targetRentId,
                  )
                      ? _targetRentId
                      : null,
                  decoration: InputDecoration(
                    labelText: l10n.paymentTargetRentLabel,
                  ),
                  items: [
                    DropdownMenuItem<String?>(
                      value: null,
                      child: Text(l10n.paymentAutoFifoOption),
                    ),
                    for (final r in unpaidRents)
                      DropdownMenuItem<String?>(
                        value: r.rentRecord.rentId,
                        child: Text(
                          '${DateFormat.yMMM().format(DateTime(r.rentRecord.billingYear, r.rentRecord.billingMonth))} · ${MoneyUtils.formatPaise(r.pendingPaise)}',
                        ),
                      ),
                  ],
                  onChanged: (val) => setState(() => _targetRentId = val),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _amountCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: l10n.paymentAmountLabel,
                  ),
                  validator: (v) {
                    final parsed = MoneyUtils.parseRupeesToPaise(v ?? '');
                    return (parsed == null || parsed <= 0)
                        ? l10n.valInvalidAmount
                        : null;
                  },
                ),
                const SizedBox(height: 14),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.paymentDateLabel),
                  subtitle: Text(DateFormat.yMMMd().format(_paymentDate)),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _paymentDate,
                      firstDate: DateTime(2015),
                      lastDate: DateTime.now().add(const Duration(days: 30)),
                    );
                    if (picked != null) setState(() => _paymentDate = picked);
                  },
                ),
                DropdownButtonFormField<PaymentMethod>(
                  initialValue: _method,
                  decoration: InputDecoration(
                    labelText: l10n.paymentMethodLabel,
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
                    if (val != null) setState(() => _method = val);
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _refCtrl,
                  decoration: InputDecoration(
                    labelText: l10n.paymentReferenceLabel,
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _notesCtrl,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: l10n.paymentNotesLabel,
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _saving ? null : _submit,
                  icon: const Icon(Icons.check_circle_outline),
                  label: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(l10n.actionSave),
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

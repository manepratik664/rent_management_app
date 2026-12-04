import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rent_management_app/core/constants/app_enums.dart';
import 'package:rent_management_app/core/utils/money_utils.dart';
import 'package:rent_management_app/features/authentication/presentation/auth_provider.dart';
import 'package:rent_management_app/features/occupancy/presentation/occupancy_l10n.dart';
import 'package:rent_management_app/features/occupancy/presentation/occupancy_providers.dart';
import 'package:rent_management_app/features/properties/presentation/property_providers.dart';
import 'package:rent_management_app/features/tenants/data/tenant_repository.dart';
import 'package:rent_management_app/features/tenants/presentation/tenant_providers.dart';
import 'package:rent_management_app/l10n/app_localizations.dart';
import 'package:rent_management_app/models/room_model.dart';

/// Check-In workflow for new or previously checked-out (rejoining) tenants.
class CheckInScreen extends ConsumerStatefulWidget {
  const CheckInScreen({super.key, this.preselectedTenantId});

  final String? preselectedTenantId;

  @override
  ConsumerState<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends ConsumerState<CheckInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _rentCtrl = TextEditingController(text: '0');
  final _depositCtrl = TextEditingController(text: '0');
  final _depositPaidNowCtrl = TextEditingController(text: '0');
  final _dueDayCtrl = TextEditingController(text: '5');
  final _notesCtrl = TextEditingController();

  String? _selectedTenantId;
  String? _selectedPropertyId;
  String? _selectedRoomId;
  DateTime _joiningDate = DateTime.now();
  PaymentMethod _depositMethod = PaymentMethod.cash;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _selectedTenantId = widget.preselectedTenantId;
  }

  @override
  void dispose() {
    _rentCtrl.dispose();
    _depositCtrl.dispose();
    _depositPaidNowCtrl.dispose();
    _dueDayCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final ownerId = ref.read(currentOwnerIdProvider);
    if (ownerId == null ||
        _selectedTenantId == null ||
        _selectedRoomId == null) {
      return;
    }

    final rooms = ref.read(allOwnerRoomsProvider).value ?? const <RoomModel>[];
    final room = rooms.where((r) => r.roomId == _selectedRoomId).firstOrNull;
    if (room == null) return;

    setState(() => _saving = true);
    try {
      await ref.read(occupancyRepositoryProvider).checkInTenant(
            ownerId: ownerId,
            tenantId: _selectedTenantId!,
            request: InitialCheckInRequest(
              propertyId: room.propertyId,
              floorId: room.floorId,
              roomId: room.roomId,
              joiningDate: _joiningDate.toUtc().millisecondsSinceEpoch,
              agreedRentPaise: MoneyUtils.parseRupeesToPaise(_rentCtrl.text)!,
              agreedDepositPaise:
                  MoneyUtils.parseRupeesToPaise(_depositCtrl.text)!,
              rentDueDay: int.parse(_dueDayCtrl.text.trim()),
              agreementNotes: _notesCtrl.text,
            ),
            initialDepositReceivedPaise:
                MoneyUtils.parseRupeesToPaise(_depositPaidNowCtrl.text) ?? 0,
            depositPaymentMethod: _depositMethod,
          );

      ref.invalidate(tenantsListProvider);
      ref.invalidate(tenantDetailProvider(_selectedTenantId!));
      ref.invalidate(checkInEligibleTenantsProvider);
      ref.invalidate(activeTenanciesProvider);
      ref.invalidate(propertySummariesProvider);
      ref.invalidate(propertyRoomsProvider(room.propertyId));
      ref.invalidate(allOwnerRoomsProvider);
      ref.invalidate(roomDetailProvider(room.roomId));
      ref.invalidate(roomOccupantsProvider(room.roomId));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.checkInSuccess)),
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
    final eligibleAsync = ref.watch(checkInEligibleTenantsProvider);
    final properties = ref.watch(propertySummariesProvider).value ?? const [];
    final allRooms = ref.watch(allOwnerRoomsProvider).value ?? const [];

    final availableRooms = _selectedPropertyId == null
        ? const <RoomModel>[]
        : allRooms
            .where(
              (r) =>
                  r.propertyId == _selectedPropertyId && r.canAcceptOccupant,
            )
            .toList();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.menuCheckIn)),
      body: eligibleAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (tenants) {
          if (tenants.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  l10n.checkInNoEligibleTenants,
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                DropdownButtonFormField<String>(
                  initialValue: tenants.any(
                    (t) => t.tenantId == _selectedTenantId,
                  )
                      ? _selectedTenantId
                      : null,
                  decoration: InputDecoration(
                    labelText: l10n.checkInSelectTenant,
                  ),
                  items: tenants
                      .map(
                        (t) => DropdownMenuItem<String>(
                          value: t.tenantId,
                          child: Text('${t.fullName} · ${t.mobileNumber}'),
                        ),
                      )
                      .toList(),
                  onChanged: (val) => setState(() => _selectedTenantId = val),
                  validator: (v) => v == null ? l10n.valRequired : null,
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: _selectedPropertyId,
                  decoration: InputDecoration(labelText: l10n.navProperties),
                  items: properties
                      .where((p) => !p.property.isArchived)
                      .map(
                        (p) => DropdownMenuItem<String>(
                          value: p.property.propertyId,
                          child: Text(p.property.name),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    setState(() {
                      _selectedPropertyId = val;
                      _selectedRoomId = null;
                    });
                  },
                  validator: (v) => v == null ? l10n.valRequired : null,
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: _selectedRoomId,
                  decoration: InputDecoration(
                    labelText: l10n.checkInSelectRoom,
                  ),
                  items: availableRooms
                      .map(
                        (r) => DropdownMenuItem<String>(
                          value: r.roomId,
                          child: Text(
                            '${r.roomNumber} (${l10n.roomOccupancySummary(r.activeOccupancyCount, r.maxCapacity)})',
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    if (val == null) return;
                    final chosen = availableRooms
                        .firstWhere((r) => r.roomId == val);
                    setState(() {
                      _selectedRoomId = val;
                      _rentCtrl.text =
                          (chosen.defaultRentPaise / 100).toStringAsFixed(0);
                      _depositCtrl.text =
                          (chosen.defaultDepositPaise / 100).toStringAsFixed(0);
                      _dueDayCtrl.text = chosen.defaultDueDay.toString();
                    });
                  },
                  validator: (v) => v == null ? l10n.valRequired : null,
                ),
                const SizedBox(height: 14),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.tenantJoiningDateLabel),
                  subtitle: Text(DateFormat.yMMMd().format(_joiningDate)),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _joiningDate,
                      firstDate: DateTime(2015),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (picked != null) setState(() => _joiningDate = picked);
                  },
                ),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _rentCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: l10n.tenantAgreedRentLabel,
                        ),
                        validator: (v) =>
                            MoneyUtils.parseRupeesToPaise(v ?? '') == null
                                ? l10n.valInvalidAmount
                                : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _dueDayCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: l10n.roomDueDayLabel,
                        ),
                        validator: (v) {
                          final n = int.tryParse((v ?? '').trim());
                          return (n == null || n < 1 || n > 28)
                              ? l10n.valDueDayRange
                              : null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _depositCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: l10n.tenantAgreedDepositLabel,
                        ),
                        validator: (v) =>
                            MoneyUtils.parseRupeesToPaise(v ?? '') == null
                                ? l10n.valInvalidAmount
                                : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _depositPaidNowCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: l10n.checkInDepositPaidNow,
                        ),
                        validator: (v) =>
                            MoneyUtils.parseRupeesToPaise(v ?? '') == null
                                ? l10n.valInvalidAmount
                                : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<PaymentMethod>(
                  initialValue: _depositMethod,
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
                    if (val != null) setState(() => _depositMethod = val);
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _notesCtrl,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: l10n.checkInAgreementNotes,
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _saving ? null : _submit,
                  icon: const Icon(Icons.login_rounded),
                  label: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(l10n.checkInRejoinAction),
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

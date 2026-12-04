import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rent_management_app/core/utils/money_utils.dart';
import 'package:rent_management_app/features/authentication/presentation/auth_provider.dart';
import 'package:rent_management_app/features/occupancy/data/occupancy_repository.dart';
import 'package:rent_management_app/features/occupancy/presentation/occupancy_l10n.dart';
import 'package:rent_management_app/features/occupancy/presentation/occupancy_providers.dart';
import 'package:rent_management_app/features/properties/presentation/property_providers.dart';
import 'package:rent_management_app/features/tenants/presentation/tenant_providers.dart';
import 'package:rent_management_app/l10n/app_localizations.dart';
import 'package:rent_management_app/models/room_model.dart';

/// Room transfer workflow updating active allocation while preserving history.
class RoomTransferScreen extends ConsumerStatefulWidget {
  const RoomTransferScreen({super.key, this.preselectedTenancyId});

  final String? preselectedTenancyId;

  @override
  ConsumerState<RoomTransferScreen> createState() => _RoomTransferScreenState();
}

class _RoomTransferScreenState extends ConsumerState<RoomTransferScreen> {
  final _formKey = GlobalKey<FormState>();
  final _newRentCtrl = TextEditingController();
  final _reasonCtrl = TextEditingController();

  String? _selectedTenancyId;
  String? _newPropertyId;
  String? _newRoomId;
  DateTime _transferDate = DateTime.now();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _selectedTenancyId = widget.preselectedTenancyId;
  }

  @override
  void dispose() {
    _newRentCtrl.dispose();
    _reasonCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit(ActiveTenancySummary selected) async {
    final l10n = AppLocalizations.of(context);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final ownerId = ref.read(currentOwnerIdProvider);
    if (ownerId == null || _newRoomId == null) return;

    final allRooms = ref.read(allOwnerRoomsProvider).value ?? const <RoomModel>[];
    final targetRoom =
        allRooms.where((r) => r.roomId == _newRoomId).firstOrNull;
    if (targetRoom == null) return;

    setState(() => _saving = true);
    try {
      await ref.read(occupancyRepositoryProvider).transferTenantRoom(
            ownerId: ownerId,
            tenancyId: selected.tenancy.tenancyId,
            newPropertyId: targetRoom.propertyId,
            newFloorId: targetRoom.floorId,
            newRoomId: targetRoom.roomId,
            transferDate: _transferDate.toUtc().millisecondsSinceEpoch,
            newRentPaise: MoneyUtils.parseRupeesToPaise(_newRentCtrl.text)!,
            reason: _reasonCtrl.text,
          );

      ref.invalidate(tenantsListProvider);
      ref.invalidate(tenantDetailProvider(selected.tenancy.tenantId));
      ref.invalidate(activeTenanciesProvider);
      ref.invalidate(propertySummariesProvider);
      ref.invalidate(propertyRoomsProvider(selected.tenancy.propertyId));
      ref.invalidate(propertyRoomsProvider(targetRoom.propertyId));
      ref.invalidate(allOwnerRoomsProvider);
      ref.invalidate(roomDetailProvider(selected.tenancy.roomId));
      ref.invalidate(roomDetailProvider(targetRoom.roomId));
      ref.invalidate(roomOccupantsProvider(selected.tenancy.roomId));
      ref.invalidate(roomOccupantsProvider(targetRoom.roomId));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.transferSuccess)),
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
    final activeAsync = ref.watch(activeTenanciesProvider);
    final properties = ref.watch(propertySummariesProvider).value ?? const [];
    final allRooms = ref.watch(allOwnerRoomsProvider).value ?? const <RoomModel>[];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.menuRoomTransfer)),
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

          final targetRooms = _newPropertyId == null
              ? const <RoomModel>[]
              : allRooms
                  .where(
                    (r) =>
                        r.propertyId == _newPropertyId &&
                        r.roomId != selected.tenancy.roomId &&
                        r.canAcceptOccupant,
                  )
                  .toList();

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
                  onChanged: (val) => setState(() {
                    _selectedTenancyId = val;
                    _newRoomId = null;
                  }),
                ),
                const SizedBox(height: 12),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.meeting_room_outlined),
                    title: Text(l10n.transferOldRoomLabel),
                    subtitle: Text(
                      '${selected.propertyName} · ${selected.floorName} · ${selected.roomNumber}',
                    ),
                    trailing: Text(
                      MoneyUtils.formatPaise(selected.tenancy.agreedRentPaise),
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: _newPropertyId,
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
                      _newPropertyId = val;
                      _newRoomId = null;
                    });
                  },
                  validator: (v) => v == null ? l10n.valRequired : null,
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: _newRoomId,
                  decoration: InputDecoration(
                    labelText: l10n.transferNewRoomLabel,
                  ),
                  items: targetRooms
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
                    final chosen =
                        targetRooms.firstWhere((r) => r.roomId == val);
                    setState(() {
                      _newRoomId = val;
                      _newRentCtrl.text =
                          (chosen.defaultRentPaise / 100).toStringAsFixed(0);
                    });
                  },
                  validator: (v) => v == null ? l10n.valRequired : null,
                ),
                const SizedBox(height: 14),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.transferDateLabel),
                  subtitle: Text(DateFormat.yMMMd().format(_transferDate)),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _transferDate,
                      firstDate: DateTime(2015),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (picked != null) setState(() => _transferDate = picked);
                  },
                ),
                TextFormField(
                  controller: _newRentCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: l10n.transferNewRentLabel,
                  ),
                  validator: (v) =>
                      MoneyUtils.parseRupeesToPaise(v ?? '') == null
                          ? l10n.valInvalidAmount
                          : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _reasonCtrl,
                  decoration: InputDecoration(
                    labelText: l10n.transferReasonLabel,
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _saving ? null : () => _submit(selected),
                  icon: const Icon(Icons.swap_horiz_rounded),
                  label: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(l10n.transferConfirmButton),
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

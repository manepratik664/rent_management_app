import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rent_management_app/core/constants/app_enums.dart';
import 'package:rent_management_app/core/utils/money_utils.dart';
import 'package:rent_management_app/core/utils/validators.dart';
import 'package:rent_management_app/features/authentication/presentation/auth_provider.dart';
import 'package:rent_management_app/features/properties/presentation/property_l10n.dart';
import 'package:rent_management_app/features/properties/presentation/property_providers.dart';
import 'package:rent_management_app/l10n/app_localizations.dart';
import 'package:rent_management_app/models/floor_model.dart';
import 'package:rent_management_app/models/room_model.dart';

/// Create or edit a room with capacity, default rent, deposit, and maintenance status.
class RoomFormScreen extends ConsumerStatefulWidget {
  const RoomFormScreen({
    super.key,
    required this.propertyId,
    required this.floors,
    this.initialFloorId,
    this.existingRoom,
  });

  final String propertyId;
  final List<FloorModel> floors;
  final String? initialFloorId;
  final RoomModel? existingRoom;

  @override
  ConsumerState<RoomFormScreen> createState() => _RoomFormScreenState();
}

class _RoomFormScreenState extends ConsumerState<RoomFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _numberCtrl;
  late final TextEditingController _nameCtrl;
  late final TextEditingController _capacityCtrl;
  late final TextEditingController _rentCtrl;
  late final TextEditingController _depositCtrl;
  late final TextEditingController _dueDayCtrl;
  late final TextEditingController _descCtrl;
  late String _selectedFloorId;
  late RoomType _selectedRoomType;
  late bool _isMaintenance;
  bool _saving = false;

  bool get _isEditing => widget.existingRoom != null;

  @override
  void initState() {
    super.initState();
    final r = widget.existingRoom;
    _selectedFloorId = r?.floorId ??
        widget.initialFloorId ??
        widget.floors.first.floorId;
    _selectedRoomType = r?.roomType ?? RoomType.singleOccupancy;
    _isMaintenance = r?.isUnderMaintenance ?? false;

    _numberCtrl = TextEditingController(text: r?.roomNumber ?? '');
    _nameCtrl = TextEditingController(text: r?.roomName ?? '');
    _capacityCtrl = TextEditingController(
      text: (r?.maxCapacity ?? 1).toString(),
    );
    _rentCtrl = TextEditingController(
      text: r != null ? (r.defaultRentPaise / 100).toStringAsFixed(0) : '',
    );
    _depositCtrl = TextEditingController(
      text: r != null ? (r.defaultDepositPaise / 100).toStringAsFixed(0) : '0',
    );
    _dueDayCtrl = TextEditingController(
      text: (r?.defaultDueDay ?? 5).toString(),
    );
    _descCtrl = TextEditingController(text: r?.description ?? '');
  }

  @override
  void dispose() {
    _numberCtrl.dispose();
    _nameCtrl.dispose();
    _capacityCtrl.dispose();
    _rentCtrl.dispose();
    _depositCtrl.dispose();
    _dueDayCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final ownerId = ref.read(currentOwnerIdProvider);
    if (ownerId == null) return;

    final capacity = int.parse(_capacityCtrl.text.trim());
    final rentPaise = MoneyUtils.parseRupeesToPaise(_rentCtrl.text)!;
    final depositPaise = MoneyUtils.parseRupeesToPaise(_depositCtrl.text)!;
    final dueDay = int.parse(_dueDayCtrl.text.trim());
    final manualStatus = _isMaintenance ? 'maintenance' : 'normal';

    setState(() => _saving = true);
    try {
      final repo = ref.read(propertyRepositoryProvider);
      if (_isEditing) {
        final updated = widget.existingRoom!.copyWith(
          floorId: _selectedFloorId,
          roomNumber: _numberCtrl.text.trim(),
          roomName: _nameCtrl.text.trim(),
          roomType: _selectedRoomType,
          maxCapacity: capacity,
          defaultRentPaise: rentPaise,
          defaultDepositPaise: depositPaise,
          defaultDueDay: dueDay,
          manualStatus: manualStatus,
          description: _descCtrl.text.trim(),
        );
        await repo.updateRoom(ownerId: ownerId, updated: updated);
        ref.invalidate(roomDetailProvider(updated.roomId));
      } else {
        await repo.createRoom(
          ownerId: ownerId,
          propertyId: widget.propertyId,
          floorId: _selectedFloorId,
          roomNumber: _numberCtrl.text,
          roomName: _nameCtrl.text,
          roomType: _selectedRoomType,
          maxCapacity: capacity,
          defaultRentPaise: rentPaise,
          defaultDepositPaise: depositPaise,
          defaultDueDay: dueDay,
          manualStatus: manualStatus,
          description: _descCtrl.text,
        );
      }
      ref.invalidate(propertyRoomsProvider(widget.propertyId));
      ref.invalidate(propertyFloorsProvider(widget.propertyId));
      ref.invalidate(propertySummariesProvider);
      ref.invalidate(allOwnerRoomsProvider);
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              mapPropertyErrorMessage(e, AppLocalizations.of(context)),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? l10n.roomEditTitle : l10n.roomAddTitle),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<String>(
              initialValue: _selectedFloorId,
              decoration: InputDecoration(labelText: l10n.floorsSectionTitle),
              items: widget.floors
                  .map(
                    (f) => DropdownMenuItem<String>(
                      value: f.floorId,
                      child: Text(f.floorName),
                    ),
                  )
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedFloorId = val);
              },
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _numberCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.roomNumberLabel,
                    ),
                    validator: (v) =>
                        AppValidators.requiredField(v, l10n.valRequired),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _nameCtrl,
                    decoration: InputDecoration(labelText: l10n.roomNameLabel),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<RoomType>(
              initialValue: _selectedRoomType,
              decoration: InputDecoration(labelText: l10n.roomTypeLabel),
              items: RoomType.values
                  .map(
                    (type) => DropdownMenuItem<RoomType>(
                      value: type,
                      child: Text(roomTypeLabel(type, l10n)),
                    ),
                  )
                  .toList(),
              onChanged: (val) {
                if (val == null) return;
                setState(() {
                  _selectedRoomType = val;
                  if (!_isEditing) {
                    if (val == RoomType.singleOccupancy) {
                      _capacityCtrl.text = '1';
                    } else if (val == RoomType.doubleSharing) {
                      _capacityCtrl.text = '2';
                    } else if (val == RoomType.tripleSharing) {
                      _capacityCtrl.text = '3';
                    }
                  }
                });
              },
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _capacityCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: l10n.roomCapacityLabel,
                    ),
                    validator: (v) {
                      final n = int.tryParse((v ?? '').trim());
                      return (n == null || n < 1) ? l10n.valPositiveInt : null;
                    },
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
                    controller: _rentCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: l10n.roomMonthlyRentLabel,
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
                    controller: _depositCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: l10n.roomDepositLabel,
                    ),
                    validator: (v) =>
                        MoneyUtils.parseRupeesToPaise(v ?? '') == null
                            ? l10n.valInvalidAmount
                            : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              title: Text(l10n.roomMaintenanceToggle),
              value: _isMaintenance,
              onChanged: (v) => setState(() => _isMaintenance = v),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descCtrl,
              maxLines: 3,
              decoration: InputDecoration(labelText: l10n.propDescriptionLabel),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: const Icon(Icons.save_outlined),
              label: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(l10n.actionSave),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

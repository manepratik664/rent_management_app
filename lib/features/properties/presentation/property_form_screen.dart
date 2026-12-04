import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rent_management_app/core/constants/app_enums.dart';
import 'package:rent_management_app/core/utils/validators.dart';
import 'package:rent_management_app/features/authentication/presentation/auth_provider.dart';
import 'package:rent_management_app/features/properties/presentation/property_l10n.dart';
import 'package:rent_management_app/features/properties/presentation/property_providers.dart';
import 'package:rent_management_app/l10n/app_localizations.dart';
import 'package:rent_management_app/models/property_model.dart';

/// Create or edit a property belonging to the active owner.
class PropertyFormScreen extends ConsumerStatefulWidget {
  const PropertyFormScreen({super.key, this.existingProperty});

  final PropertyModel? existingProperty;

  @override
  ConsumerState<PropertyFormScreen> createState() => _PropertyFormScreenState();
}

class _PropertyFormScreenState extends ConsumerState<PropertyFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _cityCtrl;
  late final TextEditingController _stateCtrl;
  late final TextEditingController _pinCtrl;
  late final TextEditingController _buildingsCtrl;
  late final TextEditingController _floorsCtrl;
  late final TextEditingController _contactCtrl;
  late final TextEditingController _descCtrl;
  late PropertyType _selectedType;
  bool _saving = false;

  bool get _isEditing => widget.existingProperty != null;

  @override
  void initState() {
    super.initState();
    final p = widget.existingProperty;
    _nameCtrl = TextEditingController(text: p?.name ?? '');
    _addressCtrl = TextEditingController(text: p?.address ?? '');
    _cityCtrl = TextEditingController(text: p?.city ?? '');
    _stateCtrl = TextEditingController(text: p?.state ?? '');
    _pinCtrl = TextEditingController(text: p?.pinCode ?? '');
    _buildingsCtrl = TextEditingController(
      text: (p?.buildingsCount ?? 1).toString(),
    );
    _floorsCtrl = TextEditingController(
      text: (p?.floorsCount ?? 1).toString(),
    );
    _contactCtrl = TextEditingController(text: p?.contactDetails ?? '');
    _descCtrl = TextEditingController(text: p?.description ?? '');
    _selectedType = p?.propertyType ?? PropertyType.residentialHouse;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _addressCtrl.dispose();
    _cityCtrl.dispose();
    _stateCtrl.dispose();
    _pinCtrl.dispose();
    _buildingsCtrl.dispose();
    _floorsCtrl.dispose();
    _contactCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final ownerId = ref.read(currentOwnerIdProvider);
    if (ownerId == null) return;

    setState(() => _saving = true);
    try {
      final repo = ref.read(propertyRepositoryProvider);
      final buildings = int.tryParse(_buildingsCtrl.text.trim()) ?? 1;
      final floors = int.tryParse(_floorsCtrl.text.trim()) ?? 1;
      final l10n = AppLocalizations.of(context);

      if (_isEditing) {
        final updated = widget.existingProperty!.copyWith(
          name: _nameCtrl.text.trim(),
          propertyType: _selectedType,
          address: _addressCtrl.text.trim(),
          city: _cityCtrl.text.trim(),
          state: _stateCtrl.text.trim(),
          pinCode: _pinCtrl.text.trim(),
          buildingsCount: buildings,
          floorsCount: floors,
          contactDetails: _contactCtrl.text.trim(),
          description: _descCtrl.text.trim(),
        );
        await repo.updateProperty(ownerId: ownerId, updated: updated);
      } else {
        await repo.createProperty(
          ownerId: ownerId,
          name: _nameCtrl.text,
          propertyType: _selectedType,
          address: _addressCtrl.text,
          city: _cityCtrl.text,
          state: _stateCtrl.text,
          pinCode: _pinCtrl.text,
          buildingsCount: buildings,
          floorsCount: floors,
          contactDetails: _contactCtrl.text,
          description: _descCtrl.text,
          defaultFloorName: l10n.defaultGroundFloorName,
        );
      }

      ref.invalidate(propertySummariesProvider);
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
        title: Text(_isEditing ? l10n.propEditTitle : l10n.propAddTitle),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameCtrl,
              decoration: InputDecoration(labelText: l10n.propNameLabel),
              validator: (v) =>
                  AppValidators.requiredField(v, l10n.valRequired),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<PropertyType>(
              initialValue: _selectedType,
              decoration: InputDecoration(labelText: l10n.propTypeLabel),
              items: PropertyType.values
                  .map(
                    (type) => DropdownMenuItem<PropertyType>(
                      value: type,
                      child: Text(propertyTypeLabel(type, l10n)),
                    ),
                  )
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedType = val);
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _addressCtrl,
              maxLines: 2,
              decoration: InputDecoration(labelText: l10n.propAddressLabel),
              validator: (v) =>
                  AppValidators.requiredField(v, l10n.valRequired),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _cityCtrl,
                    decoration: InputDecoration(labelText: l10n.propCityLabel),
                    validator: (v) =>
                        AppValidators.requiredField(v, l10n.valRequired),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _stateCtrl,
                    decoration: InputDecoration(labelText: l10n.propStateLabel),
                    validator: (v) =>
                        AppValidators.requiredField(v, l10n.valRequired),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _pinCtrl,
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: InputDecoration(labelText: l10n.propPinCodeLabel),
              validator: (v) {
                final trimmed = v?.trim() ?? '';
                if (!RegExp(r'^\d{6}$').hasMatch(trimmed)) {
                  return l10n.valInvalidPin;
                }
                return null;
              },
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _buildingsCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: l10n.propBuildingsCountLabel,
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
                    controller: _floorsCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: l10n.propFloorsCountLabel,
                    ),
                    validator: (v) {
                      final n = int.tryParse((v ?? '').trim());
                      return (n == null || n < 1) ? l10n.valPositiveInt : null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _contactCtrl,
              decoration: InputDecoration(labelText: l10n.propContactLabel),
            ),
            const SizedBox(height: 14),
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

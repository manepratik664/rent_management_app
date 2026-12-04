import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rent_management_app/core/constants/app_enums.dart';
import 'package:rent_management_app/core/utils/money_utils.dart';
import 'package:rent_management_app/core/utils/validators.dart';
import 'package:rent_management_app/features/authentication/presentation/auth_provider.dart';
import 'package:rent_management_app/features/properties/presentation/property_providers.dart';
import 'package:rent_management_app/features/tenants/data/tenant_repository.dart';
import 'package:rent_management_app/features/tenants/presentation/tenant_l10n.dart';
import 'package:rent_management_app/features/tenants/presentation/tenant_providers.dart';
import 'package:rent_management_app/features/tenants/presentation/widgets/tenant_avatar.dart';
import 'package:rent_management_app/l10n/app_localizations.dart';
import 'package:rent_management_app/models/room_model.dart';
import 'package:rent_management_app/models/tenant_document_model.dart';
import 'package:rent_management_app/models/tenant_model.dart';

/// Tenant registration & edit form with compressed profile photo,
/// metadata-only ID entry (UIDAI-safe), consent, and optional initial check-in.
class TenantFormScreen extends ConsumerStatefulWidget {
  const TenantFormScreen({
    super.key,
    this.existingTenant,
    this.existingDocument,
  });

  final TenantModel? existingTenant;
  final TenantDocumentModel? existingDocument;

  @override
  ConsumerState<TenantFormScreen> createState() => _TenantFormScreenState();
}

class _TenantFormScreenState extends ConsumerState<TenantFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _mobileCtrl;
  late final TextEditingController _altMobileCtrl;
  late final TextEditingController _emergencyCtrl;
  late final TextEditingController _dobCtrl;
  late final TextEditingController _genderCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _cityCtrl;
  late final TextEditingController _stateCtrl;
  late final TextEditingController _pinCtrl;
  late final TextEditingController _idNumCtrl;
  late final TextEditingController _rentCtrl;
  late final TextEditingController _depositCtrl;
  late final TextEditingController _dueDayCtrl;

  String? _photoPath;
  String? _supersededPhotoPath;
  late IdType _selectedIdType;
  late bool _idVerified;
  late bool _consentGiven;

  bool _assignRoomNow = false;
  String? _selectedPropertyId;
  String? _selectedRoomId;
  DateTime _joiningDate = DateTime.now();
  bool _saving = false;

  bool get _isEditing => widget.existingTenant != null;

  @override
  void initState() {
    super.initState();
    final t = widget.existingTenant;
    final doc = widget.existingDocument;

    _nameCtrl = TextEditingController(text: t?.fullName ?? '');
    _mobileCtrl = TextEditingController(text: t?.mobileNumber ?? '');
    _altMobileCtrl = TextEditingController(text: t?.alternateMobile ?? '');
    _emergencyCtrl = TextEditingController(text: t?.emergencyContact ?? '');
    _dobCtrl = TextEditingController(text: t?.dob ?? '');
    _genderCtrl = TextEditingController(text: t?.gender ?? '');
    _addressCtrl = TextEditingController(text: t?.residentialAddress ?? '');
    _cityCtrl = TextEditingController(text: t?.city ?? '');
    _stateCtrl = TextEditingController(text: t?.state ?? '');
    _pinCtrl = TextEditingController(text: t?.pinCode ?? '');
    _idNumCtrl = TextEditingController();
    _rentCtrl = TextEditingController(text: '0');
    _depositCtrl = TextEditingController(text: '0');
    _dueDayCtrl = TextEditingController(text: '5');

    _photoPath = t?.photoPath;
    _selectedIdType = doc?.idType ?? IdType.aadhaar;
    _idVerified = doc?.verificationStatus == 'verified';
    _consentGiven = t?.consentRecordedAt != null;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _mobileCtrl.dispose();
    _altMobileCtrl.dispose();
    _emergencyCtrl.dispose();
    _dobCtrl.dispose();
    _genderCtrl.dispose();
    _addressCtrl.dispose();
    _cityCtrl.dispose();
    _stateCtrl.dispose();
    _pinCtrl.dispose();
    _idNumCtrl.dispose();
    _rentCtrl.dispose();
    _depositCtrl.dispose();
    _dueDayCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(ImageSource source) async {
    final l10n = AppLocalizations.of(context);
    final photoService = ref.read(tenantPhotoServiceProvider);
    final path = await photoService.pickAndCompressPhoto(source: source);
    if (path == null) {
      if (mounted && source == ImageSource.camera) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.errCameraDenied)),
        );
      }
      return;
    }
    setState(() {
      if (_photoPath != null && _photoPath != widget.existingTenant?.photoPath) {
        _supersededPhotoPath = _photoPath;
      }
      _photoPath = path;
    });
    if (_supersededPhotoPath != null) {
      await photoService.deletePhotoFileIfExists(_supersededPhotoPath);
      _supersededPhotoPath = null;
    }
  }

  Future<void> _removePhoto() async {
    final old = _photoPath;
    setState(() => _photoPath = null);
    if (old != null && old != widget.existingTenant?.photoPath) {
      await ref.read(tenantPhotoServiceProvider).deletePhotoFileIfExists(old);
    }
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (!_consentGiven) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.tenantConsentRequired)),
      );
      return;
    }

    final ownerId = ref.read(currentOwnerIdProvider);
    if (ownerId == null) return;

    InitialCheckInRequest? checkIn;
    if (!_isEditing && _assignRoomNow && _selectedRoomId != null) {
      final rooms = ref.read(allOwnerRoomsProvider).value ?? const <RoomModel>[];
      final room = rooms
          .where((r) => r.roomId == _selectedRoomId)
          .firstOrNull;
      if (room != null) {
        checkIn = InitialCheckInRequest(
          propertyId: room.propertyId,
          floorId: room.floorId,
          roomId: room.roomId,
          joiningDate: _joiningDate.toUtc().millisecondsSinceEpoch,
          agreedRentPaise: MoneyUtils.parseRupeesToPaise(_rentCtrl.text) ?? 0,
          agreedDepositPaise:
              MoneyUtils.parseRupeesToPaise(_depositCtrl.text) ?? 0,
          rentDueDay: int.tryParse(_dueDayCtrl.text.trim()) ?? 5,
        );
      }
    }

    setState(() => _saving = true);
    try {
      final repo = ref.read(tenantRepositoryProvider);
      final verificationStatus = _idVerified ? 'verified' : 'unverified';

      if (_isEditing) {
        final originalPhoto = widget.existingTenant!.photoPath;
        final updated = widget.existingTenant!.copyWith(
          fullName: _nameCtrl.text.trim(),
          mobileNumber: _mobileCtrl.text.trim(),
          alternateMobile: _altMobileCtrl.text.trim(),
          emergencyContact: _emergencyCtrl.text.trim(),
          dob: _dobCtrl.text.trim(),
          gender: _genderCtrl.text.trim(),
          photoPath: _photoPath,
          clearPhotoPath: _photoPath == null,
          residentialAddress: _addressCtrl.text.trim(),
          city: _cityCtrl.text.trim(),
          state: _stateCtrl.text.trim(),
          pinCode: _pinCtrl.text.trim(),
        );
        await repo.updateTenant(
          ownerId: ownerId,
          updated: updated,
          idType: _selectedIdType,
          rawIdNumber: _idNumCtrl.text,
          verificationStatus: verificationStatus,
        );
        if (originalPhoto != null && originalPhoto != _photoPath) {
          await ref
              .read(tenantPhotoServiceProvider)
              .deletePhotoFileIfExists(originalPhoto);
        }
        ref.invalidate(tenantDetailProvider(updated.tenantId));
      } else {
        await repo.registerTenant(
          ownerId: ownerId,
          fullName: _nameCtrl.text,
          mobileNumber: _mobileCtrl.text,
          alternateMobile: _altMobileCtrl.text,
          emergencyContact: _emergencyCtrl.text,
          dob: _dobCtrl.text,
          gender: _genderCtrl.text,
          photoPath: _photoPath,
          consentGiven: _consentGiven,
          residentialAddress: _addressCtrl.text,
          city: _cityCtrl.text,
          state: _stateCtrl.text,
          pinCode: _pinCtrl.text,
          idType: _selectedIdType,
          rawIdNumber: _idNumCtrl.text,
          verificationStatus: verificationStatus,
          initialCheckIn: checkIn,
        );
      }

      ref.invalidate(tenantsListProvider);
      ref.invalidate(propertySummariesProvider);
      ref.invalidate(allOwnerRoomsProvider);
      if (_selectedPropertyId != null) {
        ref.invalidate(propertyRoomsProvider(_selectedPropertyId!));
      }
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(mapTenantErrorMessage(e, l10n))),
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
    final properties = ref.watch(propertySummariesProvider).value ?? const [];
    final allRooms = ref.watch(allOwnerRoomsProvider).value ?? const [];

    final filteredRooms = _selectedPropertyId == null
        ? const <RoomModel>[]
        : allRooms
            .where(
              (r) =>
                  r.propertyId == _selectedPropertyId && r.canAcceptOccupant,
            )
            .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? l10n.tenantEditTitle : l10n.tenantRegisterTitle),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(
                      l10n.tenantPhotoLabel,
                      style: theme.textTheme.labelLarge,
                    ),
                    const SizedBox(height: 12),
                    TenantAvatar(
                      fullName: _nameCtrl.text,
                      photoPath: _photoPath,
                      radius: 40,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () => _pickPhoto(ImageSource.camera),
                          icon: const Icon(Icons.camera_alt_outlined),
                          label: Text(l10n.tenantTakePhoto),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => _pickPhoto(ImageSource.gallery),
                          icon: const Icon(Icons.photo_library_outlined),
                          label: Text(l10n.tenantChooseGallery),
                        ),
                        if (_photoPath != null)
                          TextButton.icon(
                            onPressed: _removePhoto,
                            icon: const Icon(Icons.delete_outline),
                            label: Text(l10n.tenantRemovePhoto),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameCtrl,
              decoration: InputDecoration(labelText: l10n.authFullNameLabel),
              onChanged: (_) => setState(() {}),
              validator: (v) =>
                  AppValidators.requiredField(v, l10n.valRequired),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _mobileCtrl,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: l10n.authPhoneLabel.replaceAll(' (Optional)', ''),
              ),
              validator: (v) => AppValidators.mobileNumber(
                v,
                emptyError: l10n.valMobileEmpty,
                invalidError: l10n.valMobileInvalid,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _altMobileCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: l10n.tenantAltMobileLabel,
                    ),
                    validator: (v) => AppValidators.mobileNumber(
                      v,
                      emptyError: l10n.valMobileEmpty,
                      invalidError: l10n.valMobileInvalid,
                      optional: true,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _emergencyCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: l10n.tenantEmergencyContactLabel,
                    ),
                    validator: (v) => AppValidators.mobileNumber(
                      v,
                      emptyError: l10n.valMobileEmpty,
                      invalidError: l10n.valMobileInvalid,
                      optional: true,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _dobCtrl,
                    decoration: InputDecoration(labelText: l10n.tenantDobLabel),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _genderCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.tenantGenderLabel,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _addressCtrl,
              maxLines: 2,
              decoration: InputDecoration(labelText: l10n.tenantAddressLabel),
              validator: (v) =>
                  AppValidators.requiredField(v, l10n.valRequired),
            ),
            const SizedBox(height: 12),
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
            const SizedBox(height: 12),
            TextFormField(
              controller: _pinCtrl,
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: InputDecoration(labelText: l10n.propPinCodeLabel),
              validator: (v) =>
                  RegExp(r'^\d{6}$').hasMatch((v ?? '').trim())
                      ? null
                      : l10n.valInvalidPin,
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.tenantIdSectionTitle,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<IdType>(
                      initialValue: _selectedIdType,
                      decoration: InputDecoration(
                        labelText: l10n.tenantIdTypeLabel,
                      ),
                      items: IdType.values
                          .map(
                            (t) => DropdownMenuItem<IdType>(
                              value: t,
                              child: Text(idTypeLabel(t, l10n)),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedIdType = val);
                      },
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _idNumCtrl,
                      decoration: InputDecoration(
                        labelText: l10n.tenantIdNumberLabel,
                        hintText: widget.existingDocument?.maskedIdNumber,
                      ),
                    ),
                    if (_selectedIdType == IdType.aadhaar) ...[
                      const SizedBox(height: 8),
                      Text(
                        l10n.tenantAadhaarNotice,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.tenantIdVerifiedLabel),
                      value: _idVerified,
                      onChanged: (v) => setState(() => _idVerified = v),
                    ),
                  ],
                ),
              ),
            ),
            if (!_isEditing && properties.isNotEmpty) ...[
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(l10n.tenantAssignRoomToggle),
                        value: _assignRoomNow,
                        onChanged: (v) => setState(() => _assignRoomNow = v),
                      ),
                      if (_assignRoomNow) ...[
                        DropdownButtonFormField<String>(
                          initialValue: _selectedPropertyId,
                          decoration: InputDecoration(
                            labelText: l10n.navProperties,
                          ),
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
                          validator: (v) =>
                              _assignRoomNow && v == null ? l10n.valRequired : null,
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedRoomId,
                          decoration: InputDecoration(
                            labelText: l10n.roomsSectionTitle,
                          ),
                          items: filteredRooms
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
                            final chosen = filteredRooms
                                .firstWhere((r) => r.roomId == val);
                            setState(() {
                              _selectedRoomId = val;
                              _rentCtrl.text =
                                  (chosen.defaultRentPaise / 100)
                                      .toStringAsFixed(0);
                              _depositCtrl.text =
                                  (chosen.defaultDepositPaise / 100)
                                      .toStringAsFixed(0);
                              _dueDayCtrl.text = chosen.defaultDueDay.toString();
                            });
                          },
                          validator: (v) =>
                              _assignRoomNow && v == null ? l10n.valRequired : null,
                        ),
                        const SizedBox(height: 12),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(l10n.tenantJoiningDateLabel),
                          subtitle: Text(
                            DateFormat.yMMMd().format(_joiningDate),
                          ),
                          trailing: const Icon(Icons.calendar_today),
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: _joiningDate,
                              firstDate: DateTime(2015),
                              lastDate: DateTime.now().add(
                                const Duration(days: 365),
                              ),
                            );
                            if (picked != null) {
                              setState(() => _joiningDate = picked);
                            }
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
                                validator: (v) => _assignRoomNow &&
                                        MoneyUtils.parseRupeesToPaise(v ?? '') ==
                                            null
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
                                  labelText: l10n.tenantAgreedDepositLabel,
                                ),
                                validator: (v) => _assignRoomNow &&
                                        MoneyUtils.parseRupeesToPaise(v ?? '') ==
                                            null
                                    ? l10n.valInvalidAmount
                                    : null,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 12),
            CheckboxListTile(
              value: _consentGiven,
              onChanged: (v) => setState(() => _consentGiven = v ?? false),
              title: Text(
                l10n.tenantConsentLabel,
                style: theme.textTheme.bodySmall,
              ),
              controlAffinity: ListTileControlAffinity.leading,
            ),
            const SizedBox(height: 16),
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

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rent_management_app/core/utils/money_utils.dart';
import 'package:rent_management_app/core/utils/validators.dart';
import 'package:rent_management_app/features/authentication/presentation/auth_provider.dart';
import 'package:rent_management_app/features/properties/presentation/property_form_screen.dart';
import 'package:rent_management_app/features/properties/presentation/property_l10n.dart';
import 'package:rent_management_app/features/properties/presentation/property_providers.dart';
import 'package:rent_management_app/features/properties/presentation/room_detail_screen.dart';
import 'package:rent_management_app/features/properties/presentation/room_form_screen.dart';
import 'package:rent_management_app/l10n/app_localizations.dart';
import 'package:rent_management_app/models/building_model.dart';
import 'package:rent_management_app/models/floor_model.dart';
import 'package:rent_management_app/models/property_model.dart';

/// Property detail screen managing buildings, floors, rooms, and archive/delete.
class PropertyDetailScreen extends ConsumerWidget {
  const PropertyDetailScreen({
    super.key,
    required this.property,
  });

  final PropertyModel property;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    final summaries = ref.watch(propertySummariesProvider).value;
    final liveProperty = summaries
            ?.where((s) => s.property.propertyId == property.propertyId)
            .map((s) => s.property)
            .firstOrNull ??
        property;

    final buildingsAsync =
        ref.watch(propertyBuildingsProvider(liveProperty.propertyId));
    final floorsAsync =
        ref.watch(propertyFloorsProvider(liveProperty.propertyId));
    final roomsAsync =
        ref.watch(propertyRoomsProvider(liveProperty.propertyId));

    return Scaffold(
      appBar: AppBar(
        title: Text(liveProperty.name),
        actions: [
          IconButton(
            tooltip: l10n.actionEdit,
            icon: const Icon(Icons.edit_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      PropertyFormScreen(existingProperty: liveProperty),
                ),
              );
            },
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'archive') {
                _toggleArchive(context, ref, liveProperty, l10n);
              } else if (value == 'delete') {
                _confirmDelete(context, ref, liveProperty, l10n);
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem<String>(
                value: 'archive',
                child: Text(
                  liveProperty.isArchived
                      ? l10n.propUnarchiveAction
                      : l10n.propArchiveAction,
                ),
              ),
              PopupMenuItem<String>(
                value: 'delete',
                child: Text(l10n.propDeleteAction),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: floorsAsync.whenOrNull(
        data: (floors) => floors.isEmpty
            ? null
            : FloatingActionButton.extended(
                heroTag: 'property_detail_fab',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => RoomFormScreen(
                        propertyId: liveProperty.propertyId,
                        floors: floors,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.meeting_room_outlined),
                label: Text(l10n.roomAddTitle),
              ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    children: [
                      Chip(
                        label: Text(
                          propertyTypeLabel(liveProperty.propertyType, l10n),
                        ),
                      ),
                      if (liveProperty.isArchived)
                        Chip(label: Text(l10n.propArchivedBadge)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${liveProperty.address}, ${liveProperty.city}, ${liveProperty.state} - ${liveProperty.pinCode}',
                    style: theme.textTheme.bodyMedium,
                  ),
                  if (liveProperty.contactDetails != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      liveProperty.contactDetails!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  if (liveProperty.description != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      liveProperty.description!,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          _SectionHeader(
            title: l10n.buildingsSectionTitle,
            actionLabel: l10n.buildingAddTitle,
            onAction: () => _showBuildingDialog(
              context,
              ref,
              liveProperty.propertyId,
              l10n,
            ),
          ),
          const SizedBox(height: 8),
          buildingsAsync.when(
            loading: () => const LinearProgressIndicator(),
            error: (e, _) => Text(e.toString()),
            data: (buildings) {
              if (buildings.isEmpty) {
                return const SizedBox.shrink();
              }
              return Column(
                children: [
                  for (final b in buildings) ...[
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.domain_outlined),
                        title: Text(b.name),
                        trailing: IconButton(
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () => _showBuildingDialog(
                            context,
                            ref,
                            liveProperty.propertyId,
                            l10n,
                            existing: b,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          _SectionHeader(
            title: l10n.floorsSectionTitle,
            actionLabel: l10n.floorAddTitle,
            onAction: () => _showFloorDialog(
              context,
              ref,
              liveProperty.propertyId,
              l10n,
            ),
          ),
          const SizedBox(height: 8),
          floorsAsync.when(
            loading: () => const LinearProgressIndicator(),
            error: (e, _) => Text(e.toString()),
            data: (floors) => Column(
              children: [
                for (final f in floors) ...[
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.layers_outlined),
                      title: Text(f.floorName),
                      subtitle: Text('${l10n.roomsSectionTitle}: ${f.totalRooms}'),
                      trailing: IconButton(
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () => _showFloorDialog(
                          context,
                          ref,
                          liveProperty.propertyId,
                          l10n,
                          existing: f,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.roomsSectionTitle,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          roomsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text(e.toString()),
            data: (rooms) {
              final floors = floorsAsync.value ?? const <FloorModel>[];
              if (rooms.isEmpty) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(l10n.roomNoOccupants),
                  ),
                );
              }
              return Column(
                children: [
                  for (final r in rooms) ...[
                    Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: roomOccupancyColor(
                            r.occupancyStatus,
                            theme,
                          ).withValues(alpha: 0.14),
                          child: Text(
                            r.roomNumber,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: roomOccupancyColor(
                                r.occupancyStatus,
                                theme,
                              ),
                            ),
                          ),
                        ),
                        title: Text(
                          r.roomName == null
                              ? '${r.roomNumber} · ${roomTypeLabel(r.roomType, l10n)}'
                              : '${r.roomNumber} (${r.roomName})',
                        ),
                        subtitle: Text(
                          '${l10n.roomOccupancySummary(r.activeOccupancyCount, r.maxCapacity)} · ${MoneyUtils.formatPaise(r.defaultRentPaise)}',
                        ),
                        trailing: Text(
                          roomOccupancyLabel(r.occupancyStatus, l10n),
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: roomOccupancyColor(r.occupancyStatus, theme),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => RoomDetailScreen(
                                roomId: r.roomId,
                                propertyId: liveProperty.propertyId,
                                floors: floors,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _showBuildingDialog(
    BuildContext context,
    WidgetRef ref,
    String propertyId,
    AppLocalizations l10n, {
    BuildingModel? existing,
  }) async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          existing == null ? l10n.buildingAddTitle : l10n.buildingEditTitle,
        ),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: nameCtrl,
            decoration: InputDecoration(labelText: l10n.buildingNameLabel),
            validator: (v) => AppValidators.requiredField(v, l10n.valRequired),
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
    );
    if (ok == true) {
      final ownerId = ref.read(currentOwnerIdProvider);
      if (ownerId != null) {
        final repo = ref.read(propertyRepositoryProvider);
        if (existing == null) {
          await repo.createBuilding(
            ownerId: ownerId,
            propertyId: propertyId,
            name: nameCtrl.text,
          );
        } else {
          await repo.updateBuilding(
            ownerId: ownerId,
            updated: existing.copyWith(name: nameCtrl.text.trim()),
          );
        }
        ref.invalidate(propertyBuildingsProvider(propertyId));
        ref.invalidate(propertySummariesProvider);
      }
    }
    nameCtrl.dispose();
  }

  Future<void> _showFloorDialog(
    BuildContext context,
    WidgetRef ref,
    String propertyId,
    AppLocalizations l10n, {
    FloorModel? existing,
  }) async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: existing?.floorName ?? '');
    final numCtrl = TextEditingController(
      text: (existing?.floorNumber ?? 1).toString(),
    );
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(existing == null ? l10n.floorAddTitle : l10n.floorEditTitle),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameCtrl,
                decoration: InputDecoration(labelText: l10n.floorNameLabel),
                validator: (v) =>
                    AppValidators.requiredField(v, l10n.valRequired),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: numCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: l10n.floorNumberLabel),
                validator: (v) => int.tryParse((v ?? '').trim()) == null
                    ? l10n.valRequired
                    : null,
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
    );
    if (ok == true) {
      final ownerId = ref.read(currentOwnerIdProvider);
      if (ownerId != null) {
        final repo = ref.read(propertyRepositoryProvider);
        final numVal = int.parse(numCtrl.text.trim());
        if (existing == null) {
          await repo.createFloor(
            ownerId: ownerId,
            propertyId: propertyId,
            floorName: nameCtrl.text,
            floorNumber: numVal,
          );
        } else {
          await repo.updateFloor(
            ownerId: ownerId,
            updated: existing.copyWith(
              floorName: nameCtrl.text.trim(),
              floorNumber: numVal,
            ),
          );
        }
        ref.invalidate(propertyFloorsProvider(propertyId));
        ref.invalidate(propertySummariesProvider);
      }
    }
    nameCtrl.dispose();
    numCtrl.dispose();
  }

  Future<void> _toggleArchive(
    BuildContext context,
    WidgetRef ref,
    PropertyModel target,
    AppLocalizations l10n,
  ) async {
    final ownerId = ref.read(currentOwnerIdProvider);
    if (ownerId == null) return;
    if (!target.isArchived) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(l10n.propArchiveConfirmTitle),
          content: Text(l10n.propArchiveConfirmBody),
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
      );
      if (confirmed != true) return;
    }

    try {
      final repo = ref.read(propertyRepositoryProvider);
      if (target.isArchived) {
        await repo.unarchiveProperty(
          ownerId: ownerId,
          propertyId: target.propertyId,
        );
      } else {
        await repo.archiveProperty(
          ownerId: ownerId,
          propertyId: target.propertyId,
        );
      }
      ref.invalidate(propertySummariesProvider);
      if (context.mounted && !target.isArchived) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(mapPropertyErrorMessage(e, l10n))),
        );
      }
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    PropertyModel target,
    AppLocalizations l10n,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.propDeleteConfirmTitle),
        content: Text(l10n.propDeleteConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.actionDelete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final ownerId = ref.read(currentOwnerIdProvider);
    if (ownerId == null) return;
    try {
      await ref.read(propertyRepositoryProvider).deletePropertySafely(
            ownerId: ownerId,
            propertyId: target.propertyId,
          );
      ref.invalidate(propertySummariesProvider);
      if (context.mounted) Navigator.of(context).pop();
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(mapPropertyErrorMessage(e, l10n))),
        );
      }
    }
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        TextButton.icon(
          onPressed: onAction,
          icon: const Icon(Icons.add, size: 18),
          label: Text(actionLabel),
        ),
      ],
    );
  }
}

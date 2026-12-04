import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rent_management_app/core/utils/money_utils.dart';
import 'package:rent_management_app/features/authentication/presentation/auth_provider.dart';
import 'package:rent_management_app/features/properties/presentation/property_l10n.dart';
import 'package:rent_management_app/features/properties/presentation/property_providers.dart';
import 'package:rent_management_app/features/properties/presentation/room_form_screen.dart';
import 'package:rent_management_app/l10n/app_localizations.dart';
import 'package:rent_management_app/models/floor_model.dart';
import 'package:rent_management_app/models/room_model.dart';

/// Displays room capacity, occupancy status, active occupants, and edit/delete actions.
class RoomDetailScreen extends ConsumerWidget {
  const RoomDetailScreen({
    super.key,
    required this.roomId,
    required this.propertyId,
    required this.floors,
  });

  final String roomId;
  final String propertyId;
  final List<FloorModel> floors;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final roomAsync = ref.watch(roomDetailProvider(roomId));
    final occupantsAsync = ref.watch(roomOccupantsProvider(roomId));

    return roomAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (err, _) => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(err.toString())),
      ),
      data: (room) {
        if (room == null) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(child: Text(l10n.errOwnerNotFound)),
          );
        }

        final statusColor = roomOccupancyColor(room.occupancyStatus, theme);
        final statusText = roomOccupancyLabel(room.occupancyStatus, l10n);

        return Scaffold(
          appBar: AppBar(
            title: Text(
              room.roomName == null
                  ? room.roomNumber
                  : '${room.roomNumber} · ${room.roomName}',
            ),
            actions: [
              IconButton(
                tooltip: l10n.actionEdit,
                icon: const Icon(Icons.edit_outlined),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => RoomFormScreen(
                        propertyId: propertyId,
                        floors: floors,
                        existingRoom: room,
                      ),
                    ),
                  );
                },
              ),
              IconButton(
                tooltip: l10n.actionDelete,
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _confirmDelete(context, ref, room, l10n),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Chip(
                            label: Text(roomTypeLabel(room.roomType, l10n)),
                          ),
                          Chip(
                            backgroundColor: statusColor.withValues(alpha: 0.12),
                            label: Text(
                              statusText,
                              style: TextStyle(
                                color: statusColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        l10n.roomOccupancySummary(
                          room.activeOccupancyCount,
                          room.maxCapacity,
                        ),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: room.maxCapacity == 0
                            ? 0
                            : (room.activeOccupancyCount / room.maxCapacity)
                                .clamp(0.0, 1.0),
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _InfoBlock(
                              label: l10n.roomMonthlyRentLabel,
                              value: MoneyUtils.formatPaise(
                                room.defaultRentPaise,
                              ),
                            ),
                          ),
                          Expanded(
                            child: _InfoBlock(
                              label: l10n.roomDepositLabel,
                              value: MoneyUtils.formatPaise(
                                room.defaultDepositPaise,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (room.description != null) ...[
                        const SizedBox(height: 12),
                        Text(room.description!),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                l10n.roomCurrentOccupantsTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              occupantsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Text(e.toString()),
                data: (occupants) {
                  if (occupants.isEmpty) {
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(l10n.roomNoOccupants),
                      ),
                    );
                  }
                  return Column(
                    children: [
                      for (final occ in occupants) ...[
                        Card(
                          child: ListTile(
                            leading: const CircleAvatar(
                              child: Icon(Icons.person_outline),
                            ),
                            title: Text(occ.fullName),
                            subtitle: Text(occ.mobileNumber),
                            trailing: Text(
                              MoneyUtils.formatPaise(occ.rentPaise),
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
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
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    RoomModel room,
    AppLocalizations l10n,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.roomDeleteConfirmTitle),
        content: Text(l10n.roomDeleteConfirmBody),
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
      await ref.read(propertyRepositoryProvider).deleteRoomSafely(
            ownerId: ownerId,
            roomId: room.roomId,
          );
      ref.invalidate(propertyRoomsProvider(propertyId));
      ref.invalidate(propertyFloorsProvider(propertyId));
      ref.invalidate(propertySummariesProvider);
      ref.invalidate(allOwnerRoomsProvider);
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

class _InfoBlock extends StatelessWidget {
  const _InfoBlock({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

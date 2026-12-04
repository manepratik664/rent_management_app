import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rent_management_app/features/properties/presentation/property_detail_screen.dart';
import 'package:rent_management_app/features/properties/presentation/property_form_screen.dart';
import 'package:rent_management_app/features/properties/presentation/property_l10n.dart';
import 'package:rent_management_app/features/properties/presentation/property_providers.dart';
import 'package:rent_management_app/l10n/app_localizations.dart';
import 'package:rent_management_app/shared/widgets/empty_state_card.dart';

/// Properties tab displaying owner's properties, search, archive toggle, and live room stats.
class PropertiesScreen extends ConsumerStatefulWidget {
  const PropertiesScreen({super.key});

  @override
  ConsumerState<PropertiesScreen> createState() => _PropertiesScreenState();
}

class _PropertiesScreenState extends ConsumerState<PropertiesScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final summariesAsync = ref.watch(propertySummariesProvider);
    final showArchived = ref.watch(showArchivedPropertiesProvider);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'properties_fab',
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const PropertyFormScreen(),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: Text(l10n.propAddTitle),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: l10n.actionSearch,
                      prefixIcon: const Icon(Icons.search),
                      isDense: true,
                    ),
                    onChanged: (value) {
                      setState(() => _searchQuery = value.trim().toLowerCase());
                    },
                  ),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: Text(l10n.propShowArchived),
                  selected: showArchived,
                  onSelected: (val) => ref
                      .read(showArchivedPropertiesProvider.notifier)
                      .setShowArchived(val),
                ),
              ],
            ),
          ),
          Expanded(
            child: summariesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text(err.toString())),
              data: (summaries) {
                final filtered = _searchQuery.isEmpty
                    ? summaries
                    : summaries.where((s) {
                        final p = s.property;
                        return p.name.toLowerCase().contains(_searchQuery) ||
                            p.city.toLowerCase().contains(_searchQuery);
                      }).toList();

                if (filtered.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: EmptyStateCard(
                        icon: Icons.apartment_rounded,
                        title: l10n.emptyPropertiesTitle,
                        subtitle: l10n.emptyPropertiesSubtitle,
                        actionLabel: l10n.propAddTitle,
                        onAction: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const PropertyFormScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final item = filtered[index];
                    final p = item.property;
                    return Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(14),
                        leading: CircleAvatar(
                          backgroundColor: theme.colorScheme.primaryContainer,
                          child: Icon(
                            Icons.apartment_rounded,
                            color: theme.colorScheme.onPrimaryContainer,
                          ),
                        ),
                        title: Row(
                          children: [
                            Expanded(
                              child: Text(
                                p.name,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            if (p.isArchived)
                              Chip(label: Text(l10n.propArchivedBadge)),
                          ],
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${propertyTypeLabel(p.propertyType, l10n)} · ${p.city}, ${p.state}',
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${l10n.floorsSectionTitle}: ${item.actualFloorsCount} · ${l10n.roomsSectionTitle}: ${item.totalRooms} · ${l10n.roomOccupancySummary(item.occupiedSlots, item.totalCapacity)}',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => PropertyDetailScreen(property: p),
                            ),
                          );
                        },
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

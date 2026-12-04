import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rent_management_app/core/utils/money_utils.dart';
import 'package:rent_management_app/features/properties/presentation/property_providers.dart';
import 'package:rent_management_app/features/tenants/presentation/tenant_detail_screen.dart';
import 'package:rent_management_app/features/tenants/presentation/tenant_form_screen.dart';
import 'package:rent_management_app/features/tenants/presentation/tenant_l10n.dart';
import 'package:rent_management_app/features/tenants/presentation/tenant_providers.dart';
import 'package:rent_management_app/features/tenants/presentation/widgets/tenant_avatar.dart';
import 'package:rent_management_app/l10n/app_localizations.dart';
import 'package:rent_management_app/services/contact_launcher_service.dart';
import 'package:rent_management_app/shared/widgets/empty_state_card.dart';

/// Tenants tab with search, property/room/active filters, quick Call/WhatsApp, and rent status.
class TenantsScreen extends ConsumerWidget {
  const TenantsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final filter = ref.watch(tenantFilterProvider);
    final tenantsAsync = ref.watch(tenantsListProvider);
    final properties = ref.watch(propertySummariesProvider).value ?? const [];

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'tenants_fab',
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const TenantFormScreen(),
            ),
          );
        },
        icon: const Icon(Icons.person_add_alt_1_outlined),
        label: Text(l10n.tenantRegisterTitle),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: TextField(
              decoration: InputDecoration(
                hintText: l10n.actionSearch,
                prefixIcon: const Icon(Icons.search),
                isDense: true,
              ),
              onChanged: (q) =>
                  ref.read(tenantFilterProvider.notifier).setSearch(q),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                ChoiceChip(
                  label: Text(l10n.tenantFilterAll),
                  selected: filter.activeOnly == null,
                  onSelected: (_) => ref
                      .read(tenantFilterProvider.notifier)
                      .setActiveOnly(null),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text(l10n.tenantFilterActive),
                  selected: filter.activeOnly == true,
                  onSelected: (_) => ref
                      .read(tenantFilterProvider.notifier)
                      .setActiveOnly(true),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text(l10n.tenantFilterPrevious),
                  selected: filter.activeOnly == false,
                  onSelected: (_) => ref
                      .read(tenantFilterProvider.notifier)
                      .setActiveOnly(false),
                ),
                if (properties.isNotEmpty) ...[
                  const SizedBox(width: 12),
                  DropdownButton<String?>(
                    value: filter.propertyId,
                    underline: const SizedBox.shrink(),
                    hint: Text(l10n.tenantFilterProperty),
                    items: [
                      DropdownMenuItem<String?>(
                        value: null,
                        child: Text(l10n.tenantFilterProperty),
                      ),
                      for (final p in properties)
                        DropdownMenuItem<String?>(
                          value: p.property.propertyId,
                          child: Text(p.property.name),
                        ),
                    ],
                    onChanged: (id) =>
                        ref.read(tenantFilterProvider.notifier).setProperty(id),
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: tenantsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text(err.toString())),
              data: (tenants) {
                if (tenants.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: EmptyStateCard(
                        icon: Icons.people_alt_outlined,
                        title: l10n.emptyTenantsTitle,
                        subtitle: l10n.emptyTenantsSubtitle,
                        actionLabel: l10n.tenantRegisterTitle,
                        onAction: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const TenantFormScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                  itemCount: tenants.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final item = tenants[index];
                    final t = item.tenant;
                    final statusColor =
                        paymentStatusColor(item.paymentStatus, theme);

                    return Card(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  TenantDetailScreen(tenantId: t.tenantId),
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  TenantAvatar(
                                    fullName: t.fullName,
                                    photoPath: t.photoPath,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          t.fullName,
                                          style: theme.textTheme.titleMedium
                                              ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        Text(
                                          t.mobileNumber,
                                          style: theme.textTheme.bodySmall,
                                        ),
                                        if (item.isActive)
                                          Text(
                                            '${item.propertyName} · ${item.floorName} · ${item.roomNumber}',
                                            style: theme.textTheme.labelMedium
                                                ?.copyWith(
                                              color: theme.colorScheme.primary,
                                            ),
                                          )
                                        else
                                          Text(
                                            l10n.tenantPastBadge,
                                            style: theme.textTheme.labelSmall,
                                          ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: l10n.tenantCallAction,
                                    icon: const Icon(Icons.call_outlined),
                                    onPressed: () =>
                                        ContactLauncherService.callNumber(
                                      t.mobileNumber,
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: l10n.tenantWhatsAppAction,
                                    icon: const Icon(Icons.chat_outlined),
                                    onPressed: () =>
                                        ContactLauncherService.openWhatsApp(
                                      t.mobileNumber,
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(height: 18),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${l10n.tenantMonthlyLabel}: ${MoneyUtils.formatPaise(item.monthlyRentPaise)}',
                                    style: theme.textTheme.labelMedium,
                                  ),
                                  Text(
                                    '${l10n.tenantReceivedLabel}: ${MoneyUtils.formatPaise(item.receivedPaise)}',
                                    style: theme.textTheme.labelMedium,
                                  ),
                                  Text(
                                    '${l10n.tenantPendingLabel}: ${MoneyUtils.formatPaise(item.pendingPaise)}',
                                    style: theme.textTheme.labelMedium?.copyWith(
                                      color: statusColor,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          statusColor.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      paymentStatusLabel(
                                        item.paymentStatus,
                                        l10n,
                                      ),
                                      style:
                                          theme.textTheme.labelSmall?.copyWith(
                                        color: statusColor,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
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

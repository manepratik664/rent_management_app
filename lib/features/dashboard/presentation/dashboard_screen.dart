import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rent_management_app/core/theme/app_theme.dart';
import 'package:rent_management_app/core/utils/money_utils.dart';
import 'package:rent_management_app/features/dashboard/data/dashboard_repository.dart';
import 'package:rent_management_app/features/dashboard/presentation/dashboard_providers.dart';
import 'package:rent_management_app/features/properties/presentation/property_providers.dart';
import 'package:rent_management_app/l10n/app_localizations.dart';
import 'package:rent_management_app/shared/widgets/kpi_card.dart';

/// Live business dashboard with 15 separated KPIs, fl_chart visualizations, and alerts.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final filter = ref.watch(dashboardFilterProvider);
    final snapshotAsync = ref.watch(dashboardSnapshotProvider);
    final properties = ref.watch(propertySummariesProvider).value ?? const [];

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left),
                onPressed: () {
                  final prev = DateTime(filter.year, filter.month - 1);
                  ref
                      .read(dashboardFilterProvider.notifier)
                      .setMonthYear(prev.month, prev.year);
                },
              ),
              Text(
                DateFormat.yMMM().format(DateTime(filter.year, filter.month)),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                onPressed: () {
                  final next = DateTime(filter.year, filter.month + 1);
                  ref
                      .read(dashboardFilterProvider.notifier)
                      .setMonthYear(next.month, next.year);
                },
              ),
              const Spacer(),
              if (properties.isNotEmpty)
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
                  onChanged: (id) => ref
                      .read(dashboardFilterProvider.notifier)
                      .setProperty(id),
                ),
            ],
          ),
        ),
        Expanded(
          child: snapshotAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text(e.toString())),
            data: (snap) {
              if (snap == null) return const SizedBox.shrink();
              return RefreshIndicator(
                onRefresh: () async => ref.invalidate(dashboardSnapshotProvider),
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text(
                      l10n.dashboardSummaryTitle,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 1.55,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        KpiCard(
                          label: l10n.kpiProperties,
                          value: '${snap.totalProperties}',
                          icon: Icons.apartment_rounded,
                        ),
                        KpiCard(
                          label: l10n.kpiBuildings,
                          value: '${snap.totalBuildings}',
                          icon: Icons.domain_outlined,
                        ),
                        KpiCard(
                          label: l10n.kpiFloors,
                          value: '${snap.totalFloors}',
                          icon: Icons.layers_outlined,
                        ),
                        KpiCard(
                          label: l10n.kpiRooms,
                          value: '${snap.totalRooms}',
                          icon: Icons.meeting_room_outlined,
                        ),
                        KpiCard(
                          label: l10n.kpiTotalCapacity,
                          value: '${snap.totalCapacity}',
                          icon: Icons.bed_outlined,
                        ),
                        KpiCard(
                          label: l10n.kpiOccupiedRooms,
                          value: '${snap.occupiedRooms}',
                          icon: Icons.door_front_door_outlined,
                          accentColor: AppTheme.successColor,
                        ),
                        KpiCard(
                          label: l10n.kpiVacantRooms,
                          value: '${snap.vacantRooms}',
                          icon: Icons.sensor_door_outlined,
                        ),
                        KpiCard(
                          label: l10n.kpiTenants,
                          value: '${snap.activeTenants}',
                          icon: Icons.people_outline,
                        ),
                        KpiCard(
                          label: l10n.kpiExpectedRent,
                          value: MoneyUtils.formatPaise(
                            snap.rentSummary.currentMonthExpectedPaise,
                          ),
                          icon: Icons.request_quote_outlined,
                        ),
                        KpiCard(
                          label: l10n.kpiCollectedRent,
                          value: MoneyUtils.formatPaise(
                            snap.rentSummary.currentMonthCollectedPaise,
                          ),
                          icon: Icons.check_circle_outline,
                          accentColor: AppTheme.successColor,
                        ),
                        KpiCard(
                          label: l10n.kpiPendingRent,
                          value: MoneyUtils.formatPaise(
                            snap.rentSummary.currentMonthPendingPaise,
                          ),
                          icon: Icons.pending_actions_outlined,
                          accentColor: AppTheme.warningColor,
                        ),
                        KpiCard(
                          label: l10n.kpiPreviousOutstanding,
                          value: MoneyUtils.formatPaise(
                            snap.rentSummary.previousOutstandingPaise,
                          ),
                          icon: Icons.history_toggle_off,
                          accentColor: AppTheme.dangerColor,
                        ),
                        KpiCard(
                          label: l10n.kpiTotalOutstanding,
                          value: MoneyUtils.formatPaise(
                            snap.rentSummary.totalOutstandingPaise,
                          ),
                          icon: Icons.account_balance_wallet_outlined,
                          accentColor: AppTheme.dangerColor,
                        ),
                        KpiCard(
                          label: l10n.kpiDepositsHeld,
                          value: MoneyUtils.formatPaise(snap.depositsHeldPaise),
                          icon: Icons.lock_outline,
                        ),
                        KpiCard(
                          label: l10n.kpiTotalExpenses,
                          value: MoneyUtils.formatPaise(snap.totalExpensesPaise),
                          icon: Icons.receipt_long_outlined,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    _CollectionBarChartCard(
                      title: l10n.chartMonthlyCollection,
                      points: snap.monthlySeries,
                      expectedLabel: l10n.chartExpectedLegend,
                      collectedLabel: l10n.chartCollectedLegend,
                    ),
                    const SizedBox(height: 16),
                    _CollectionBarChartCard(
                      title: '${l10n.chartYearlyCollection} (${filter.year})',
                      points: snap.yearlySeries,
                      expectedLabel: l10n.chartExpectedLegend,
                      collectedLabel: l10n.chartCollectedLegend,
                    ),
                    const SizedBox(height: 16),
                    _OccupancyPieCard(
                      title: l10n.chartOccupancy,
                      occupiedSlots: snap.occupiedSlots,
                      totalCapacity: snap.totalCapacity,
                      occupiedLabel: l10n.kpiOccupiedRooms,
                      vacantLabel: l10n.kpiVacantRooms,
                    ),
                    const SizedBox(height: 16),
                    _DashboardListSection(
                      title: l10n.sectionOverdueAlerts,
                      emptyText: l10n.noAlertsMessage,
                      items: snap.overdueRents
                          .map(
                            (r) => (
                              title:
                                  '${r.tenantName} · ${r.propertyName} (${r.roomNumber})',
                              trailing: MoneyUtils.formatPaise(r.pendingPaise),
                              color: AppTheme.dangerColor,
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 12),
                    _DashboardListSection(
                      title: l10n.sectionUpcomingDue,
                      emptyText: l10n.noAlertsMessage,
                      items: snap.upcomingDueRents
                          .map(
                            (r) => (
                              title:
                                  '${r.tenantName} · ${DateFormat.MMMd().format(DateTime.fromMillisecondsSinceEpoch(r.rentRecord.dueDate))}',
                              trailing: MoneyUtils.formatPaise(r.pendingPaise),
                              color: AppTheme.warningColor,
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 12),
                    _DashboardListSection(
                      title: l10n.sectionRecentPayments,
                      emptyText: l10n.emptyPaymentsTitle,
                      items: snap.recentPayments
                          .map(
                            (p) => (
                              title:
                                  '${p.tenantName} · ${p.payment.receiptNumber}',
                              trailing:
                                  MoneyUtils.formatPaise(p.payment.amountPaise),
                              color: AppTheme.successColor,
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 12),
                    _DashboardListSection(
                      title: l10n.sectionRecentTenants,
                      emptyText: l10n.emptyTenantsTitle,
                      items: snap.recentTenants
                          .map(
                            (t) => (
                              title: '${t.fullName} · ${t.mobileNumber}',
                              trailing: t.city,
                              color: theme.colorScheme.primary,
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _CollectionBarChartCard extends StatelessWidget {
  const _CollectionBarChartCard({
    required this.title,
    required this.points,
    required this.expectedLabel,
    required this.collectedLabel,
  });

  final String title;
  final List<MonthlyChartPoint> points;
  final String expectedLabel;
  final String collectedLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                _LegendDot(color: theme.colorScheme.primary, label: expectedLabel),
                const SizedBox(width: 14),
                _LegendDot(color: AppTheme.successColor, label: collectedLabel),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 170,
              child: points.isEmpty
                  ? const Center(child: Text('-'))
                  : BarChart(
                BarChartData(
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, _) {
                          final idx = value.toInt();
                          if (idx < 0 || idx >= points.length) {
                            return const SizedBox.shrink();
                          }
                          final p = points[idx];
                          return Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              DateFormat.MMM().format(DateTime(p.year, p.month)),
                              style: const TextStyle(fontSize: 10),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  barGroups: List<BarChartGroupData>.generate(
                    points.length,
                    (i) => BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: points[i].expectedPaise / 100.0,
                          width: 7,
                          color: theme.colorScheme.primary.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(3),
                        ),
                        BarChartRodData(
                          toY: points[i].collectedPaise / 100.0,
                          width: 7,
                          color: AppTheme.successColor,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OccupancyPieCard extends StatelessWidget {
  const _OccupancyPieCard({
    required this.title,
    required this.occupiedSlots,
    required this.totalCapacity,
    required this.occupiedLabel,
    required this.vacantLabel,
  });

  final String title;
  final int occupiedSlots;
  final int totalCapacity;
  final String occupiedLabel;
  final String vacantLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final vacantSlots = (totalCapacity - occupiedSlots).clamp(0, totalCapacity);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 150,
              child: totalCapacity == 0
                  ? Center(child: Text('0 / 0'))
                  : Row(
                      children: [
                        Expanded(
                          child: PieChart(
                            PieChartData(
                              sectionsSpace: 2,
                              centerSpaceRadius: 28,
                              sections: [
                                PieChartSectionData(
                                  value: occupiedSlots.toDouble(),
                                  color: AppTheme.successColor,
                                  title: '$occupiedSlots',
                                  radius: 42,
                                  titleStyle: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                PieChartSectionData(
                                  value: vacantSlots.toDouble(),
                                  color: theme.colorScheme.outlineVariant,
                                  title: '$vacantSlots',
                                  radius: 42,
                                  titleStyle: TextStyle(
                                    color: theme.colorScheme.onSurface,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _LegendDot(
                              color: AppTheme.successColor,
                              label: '$occupiedLabel ($occupiedSlots)',
                            ),
                            const SizedBox(height: 8),
                            _LegendDot(
                              color: theme.colorScheme.outlineVariant,
                              label: '$vacantLabel ($vacantSlots)',
                            ),
                          ],
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}

class _DashboardListSection extends StatelessWidget {
  const _DashboardListSection({
    required this.title,
    required this.emptyText,
    required this.items,
  });

  final String title;
  final String emptyText;
  final List<({String title, String trailing, Color color})> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            if (items.isEmpty)
              Text(
                emptyText,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              )
            else
              for (final item in items)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        item.trailing,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: item.color,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

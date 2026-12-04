import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';
import 'package:rent_management_app/core/constants/app_enums.dart';
import 'package:rent_management_app/features/properties/presentation/property_providers.dart';
import 'package:rent_management_app/features/reports/data/reports_repository.dart';
import 'package:rent_management_app/features/reports/presentation/report_providers.dart';
import 'package:rent_management_app/features/tenants/presentation/tenant_l10n.dart';
import 'package:rent_management_app/features/tenants/presentation/tenant_providers.dart';
import 'package:rent_management_app/l10n/app_localizations.dart';
import 'package:rent_management_app/services/excel_export_service.dart';
import 'package:rent_management_app/services/export_platform_helper.dart';
import 'package:rent_management_app/services/pdf_export_service.dart';
import 'package:share_plus/share_plus.dart';

/// Filterable Reports & Analytics screen covering all 16 reports + PDF/Excel export & share.
class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final selection = ref.watch(reportSelectionProvider);
    final reportAsync = ref.watch(activeReportDataProvider);
    final properties = ref.watch(propertySummariesProvider).value ?? const [];
    final allRooms = ref.watch(allOwnerRoomsProvider).value ?? const [];
    final allTenants = ref.watch(tenantsListProvider).value ?? const [];

    final propRooms = selection.filter.propertyId == null
        ? allRooms
        : allRooms
            .where((r) => r.propertyId == selection.filter.propertyId)
            .toList();

    final reportTitle = reportTypeLabel(selection.reportType, l10n);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        DropdownButtonFormField<ReportType>(
          initialValue: selection.reportType,
          decoration: InputDecoration(labelText: l10n.navReports),
          items: ReportType.values
              .map(
                (t) => DropdownMenuItem<ReportType>(
                  value: t,
                  child: Text(reportTypeLabel(t, l10n)),
                ),
              )
              .toList(),
          onChanged: (t) {
            if (t != null) {
              ref.read(reportSelectionProvider.notifier).setReportType(t);
            }
          },
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            DropdownButton<String?>(
              value: selection.filter.propertyId,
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
                  ref.read(reportSelectionProvider.notifier).setProperty(id),
            ),
            DropdownButton<String?>(
              value: propRooms.any((r) => r.roomId == selection.filter.roomId)
                  ? selection.filter.roomId
                  : null,
              hint: Text(l10n.tenantFilterRoom),
              items: [
                DropdownMenuItem<String?>(
                  value: null,
                  child: Text(l10n.tenantFilterRoom),
                ),
                for (final r in propRooms)
                  DropdownMenuItem<String?>(
                    value: r.roomId,
                    child: Text(r.roomNumber),
                  ),
              ],
              onChanged: (id) =>
                  ref.read(reportSelectionProvider.notifier).setRoom(id),
            ),
            DropdownButton<String?>(
              value: allTenants
                      .any((t) => t.tenant.tenantId == selection.filter.tenantId)
                  ? selection.filter.tenantId
                  : null,
              hint: Text(l10n.navTenants),
              items: [
                DropdownMenuItem<String?>(
                  value: null,
                  child: Text(l10n.tenantFilterAll),
                ),
                for (final t in allTenants)
                  DropdownMenuItem<String?>(
                    value: t.tenant.tenantId,
                    child: Text(t.tenant.fullName),
                  ),
              ],
              onChanged: (id) =>
                  ref.read(reportSelectionProvider.notifier).setTenant(id),
            ),
            DropdownButton<int?>(
              value: selection.filter.month,
              items: [
                DropdownMenuItem<int?>(
                  value: null,
                  child: Text(l10n.reportAllMonths),
                ),
                for (var m = 1; m <= 12; m++)
                  DropdownMenuItem<int?>(
                    value: m,
                    child: Text(DateFormat.MMM().format(DateTime(2026, m))),
                  ),
              ],
              onChanged: (m) =>
                  ref.read(reportSelectionProvider.notifier).setMonth(m),
            ),
            DropdownButton<int?>(
              value: selection.filter.year,
              items: [
                DropdownMenuItem<int?>(
                  value: null,
                  child: Text(l10n.reportAllYears),
                ),
                for (var y = 2024; y <= 2030; y++)
                  DropdownMenuItem<int?>(value: y, child: Text('$y')),
              ],
              onChanged: (y) =>
                  ref.read(reportSelectionProvider.notifier).setYear(y),
            ),
            DropdownButton<RentPaymentStatus?>(
              value: selection.filter.paymentStatus,
              items: [
                DropdownMenuItem<RentPaymentStatus?>(
                  value: null,
                  child: Text(l10n.tenantFilterAll),
                ),
                for (final s in RentPaymentStatus.values)
                  DropdownMenuItem<RentPaymentStatus?>(
                    value: s,
                    child: Text(paymentStatusLabel(s, l10n)),
                  ),
              ],
              onChanged: (s) =>
                  ref.read(reportSelectionProvider.notifier).setPaymentStatus(s),
            ),
            ActionChip(
              avatar: const Icon(Icons.date_range, size: 16),
              label: Text(l10n.reportDateRangeLabel),
              onPressed: () async {
                final range = await showDateRangePicker(
                  context: context,
                  firstDate: DateTime(2015),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                );
                if (range != null) {
                  ref.read(reportSelectionProvider.notifier).setDateRange(
                        range.start.toUtc().millisecondsSinceEpoch,
                        range.end
                            .add(const Duration(hours: 23, minutes: 59))
                            .toUtc()
                            .millisecondsSinceEpoch,
                      );
                } else {
                  ref
                      .read(reportSelectionProvider.notifier)
                      .setDateRange(null, null);
                }
              },
            ),
          ],
        ),
        const SizedBox(height: 12),
        reportAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Text(e.toString()),
          data: (data) {
            if (data == null) return const SizedBox.shrink();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.tonalIcon(
                      onPressed: () async {
                        final theme =
                            await ExportPlatformHelper.loadOfflinePdfTheme();
                        final bytes =
                            await PdfExportService.buildReportPdfBytes(
                          title: reportTitle,
                          data: data,
                          theme: theme,
                        );
                        await Printing.layoutPdf(onLayout: (_) async => bytes);
                      },
                      icon: const Icon(Icons.picture_as_pdf_outlined),
                      label: Text(l10n.exportPdfAction),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: () async {
                        final bytes = ExcelExportService.buildReportExcelBytes(
                          sheetTitle: selection.reportType.name,
                          data: data,
                        );
                        final file = await ExportPlatformHelper.saveTempFile(
                          bytes,
                          '${selection.reportType.name}.xlsx',
                        );
                        await SharePlus.instance.share(
                          ShareParams(
                            files: <XFile>[XFile(file.path)],
                            subject: reportTitle,
                          ),
                        );
                      },
                      icon: const Icon(Icons.table_chart_outlined),
                      label: Text(l10n.exportExcelAction),
                    ),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final theme =
                            await ExportPlatformHelper.loadOfflinePdfTheme();
                        final bytes =
                            await PdfExportService.buildReportPdfBytes(
                          title: reportTitle,
                          data: data,
                          theme: theme,
                        );
                        final file = await ExportPlatformHelper.saveTempFile(
                          bytes,
                          '${selection.reportType.name}.pdf',
                        );
                        await SharePlus.instance.share(
                          ShareParams(
                            files: <XFile>[XFile(file.path)],
                            subject: reportTitle,
                          ),
                        );
                      },
                      icon: const Icon(Icons.share_outlined),
                      label: Text(l10n.shareAction),
                    ),
                  ],
                ),
                if (data.summaryTotals.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Wrap(
                        spacing: 16,
                        runSpacing: 8,
                        children: data.summaryTotals.entries
                            .map(
                              (e) => Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    e.key,
                                    style: theme.textTheme.labelSmall,
                                  ),
                                  Text(
                                    e.value,
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: theme.colorScheme.primary,
                                    ),
                                  ),
                                ],
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                if (data.rows.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        l10n.reportEmptyData,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                else
                  Card(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        columns: data.columns
                            .map((c) => DataColumn(label: Text(c)))
                            .toList(),
                        rows: data.rows
                            .map(
                              (r) => DataRow(
                                cells: r.map((v) => DataCell(Text(v))).toList(),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rent_management_app/core/constants/app_enums.dart';
import 'package:rent_management_app/core/utils/money_utils.dart';
import 'package:rent_management_app/database/local/database_providers.dart';
import 'package:rent_management_app/features/check_in/presentation/check_in_screen.dart';
import 'package:rent_management_app/features/check_out/presentation/check_out_screen.dart';
import 'package:rent_management_app/features/room_transfer/presentation/room_transfer_screen.dart';
import 'package:rent_management_app/features/tenants/presentation/tenant_form_screen.dart';
import 'package:rent_management_app/features/tenants/presentation/tenant_l10n.dart';
import 'package:rent_management_app/features/tenants/presentation/tenant_providers.dart';
import 'package:rent_management_app/features/tenants/presentation/widgets/tenant_avatar.dart';
import 'package:rent_management_app/l10n/app_localizations.dart';
import 'package:rent_management_app/services/contact_launcher_service.dart';

/// Displays full tenant profile, contact shortcuts, masked/encrypted ID metadata, and tenancy history.
class TenantDetailScreen extends ConsumerStatefulWidget {
  const TenantDetailScreen({super.key, required this.tenantId});

  final String tenantId;

  @override
  ConsumerState<TenantDetailScreen> createState() => _TenantDetailScreenState();
}

class _TenantDetailScreenState extends ConsumerState<TenantDetailScreen> {
  final Map<String, String> _revealedIds = <String, String>{};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final detailAsync = ref.watch(tenantDetailProvider(widget.tenantId));

    return detailAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (err, _) => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(err.toString())),
      ),
      data: (detail) {
        if (detail == null) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(child: Text(l10n.errOwnerNotFound)),
          );
        }

        final t = detail.tenant;
        final active = detail.activeTenancy;

        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.tenantProfileTitle),
            actions: [
              IconButton(
                tooltip: l10n.actionEdit,
                icon: const Icon(Icons.edit_outlined),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => TenantFormScreen(
                        existingTenant: t,
                        existingDocument: detail.documents.firstOrNull,
                      ),
                    ),
                  );
                },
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
                    children: [
                      TenantAvatar(
                        fullName: t.fullName,
                        photoPath: t.photoPath,
                        radius: 42,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        t.fullName,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(t.mobileNumber),
                      const SizedBox(height: 8),
                      Chip(
                        label: Text(
                          active != null
                              ? '${active.propertyName} · ${active.roomNumber}'
                              : l10n.tenantPastBadge,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          FilledButton.tonalIcon(
                            onPressed: () => ContactLauncherService.callNumber(
                              t.mobileNumber,
                            ),
                            icon: const Icon(Icons.call_outlined),
                            label: Text(l10n.tenantCallAction),
                          ),
                          const SizedBox(width: 12),
                          FilledButton.tonalIcon(
                            onPressed: () =>
                                ContactLauncherService.openWhatsApp(
                              t.mobileNumber,
                            ),
                            icon: const Icon(Icons.chat_outlined),
                            label: Text(l10n.tenantWhatsAppAction),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (active != null)
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          alignment: WrapAlignment.center,
                          children: [
                            OutlinedButton.icon(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => RoomTransferScreen(
                                      preselectedTenancyId:
                                          active.tenancy.tenancyId,
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.swap_horiz_rounded),
                              label: Text(l10n.menuRoomTransfer),
                            ),
                            OutlinedButton.icon(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => CheckOutScreen(
                                      preselectedTenancyId:
                                          active.tenancy.tenancyId,
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.logout_rounded),
                              label: Text(l10n.menuCheckOut),
                            ),
                          ],
                        )
                      else
                        FilledButton.icon(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => CheckInScreen(
                                  preselectedTenantId: t.tenantId,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.login_rounded),
                          label: Text(l10n.checkInRejoinAction),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.tenantAddressLabel,
                        style: theme.textTheme.labelMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${t.residentialAddress}, ${t.city}, ${t.state} - ${t.pinCode}',
                      ),
                      if (t.alternateMobile != null) ...[
                        const SizedBox(height: 10),
                        Text('${l10n.tenantAltMobileLabel}: ${t.alternateMobile}'),
                      ],
                      if (t.emergencyContact != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          '${l10n.tenantEmergencyContactLabel}: ${t.emergencyContact}',
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (detail.documents.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  l10n.tenantIdSectionTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                for (final doc in detail.documents) ...[
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.badge_outlined),
                      title: Text(idTypeLabel(doc.idType, l10n)),
                      subtitle: Text(
                        _revealedIds[doc.docId] ?? doc.maskedIdNumber,
                      ),
                      trailing: doc.idType != IdType.aadhaar &&
                              doc.encryptedIdNumber != null
                          ? TextButton(
                              onPressed: () async {
                                if (_revealedIds.containsKey(doc.docId)) {
                                  setState(
                                    () => _revealedIds.remove(doc.docId),
                                  );
                                } else {
                                  final plain = await ref
                                      .read(cryptoServiceProvider)
                                      .decryptString(doc.encryptedIdNumber!);
                                  if (mounted) {
                                    setState(
                                      () => _revealedIds[doc.docId] = plain,
                                    );
                                  }
                                }
                              },
                              child: Text(
                                _revealedIds.containsKey(doc.docId)
                                    ? l10n.tenantHideId
                                    : l10n.tenantRevealId,
                              ),
                            )
                          : Chip(
                              label: Text(
                                doc.verificationStatus == 'verified'
                                    ? l10n.tenantIdVerifiedLabel
                                    : l10n.tenantIdUnverifiedLabel,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ],
              const SizedBox(height: 16),
              Text(
                l10n.tenantHistoryTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              if (detail.tenancies.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(l10n.tenantNoHistory),
                  ),
                )
              else
                for (final h in detail.tenancies) ...[
                  Card(
                    child: ListTile(
                      leading: Icon(
                        h.tenancy.isActive
                            ? Icons.home_outlined
                            : Icons.history_rounded,
                      ),
                      title: Text(
                        '${h.propertyName} · ${h.floorName} · ${h.roomNumber}',
                      ),
                      subtitle: Text(
                        '${DateFormat.yMMMd().format(DateTime.fromMillisecondsSinceEpoch(h.tenancy.joiningDate))} · ${MoneyUtils.formatPaise(h.tenancy.agreedRentPaise)}/mo',
                      ),
                      trailing: Chip(
                        label: Text(
                          h.tenancy.isActive
                              ? l10n.tenantActiveBadge
                              : l10n.tenantPastBadge,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
            ],
          ),
        );
      },
    );
  }
}

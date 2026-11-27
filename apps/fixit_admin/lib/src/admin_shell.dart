import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'data/admin_api.dart';
import 'sections/area_changes.dart';
import 'sections/bookings.dart';
import 'sections/claims.dart';
import 'sections/content.dart';
import 'sections/dashboard.dart';
import 'sections/people.dart';
import 'sections/store_rewards.dart';
import 'sections/system.dart';
import 'sections/verification.dart';
import 'ui/kit.dart';

/// A console section. [badge] reads a count from the dashboard data.
typedef AdminSection = ({
  String label,
  IconData icon,
  bool superOnly,
  Widget Function() build,
  int Function(J dash)? badge,
});

final adminSections = <AdminSection>[
  (label: 'Dashboard', icon: Icons.dashboard_outlined, superOnly: false, build: DashboardSection.new, badge: null),
  (
    label: 'Verification',
    icon: Icons.fact_check_outlined,
    superOnly: false,
    build: VerificationSection.new,
    badge: (d) => d.i('pending_verifications'),
  ),
  (
    label: 'Dispatch',
    icon: Icons.support_agent_outlined,
    superOnly: false,
    build: DispatchSection.new,
    badge: (d) => d.i('awaiting_dispatch'),
  ),
  (label: 'Bookings', icon: Icons.event_note_outlined, superOnly: false, build: BookingsSection.new, badge: null),
  (
    label: 'Professionals',
    icon: Icons.engineering_outlined,
    superOnly: false,
    build: ProfessionalsSection.new,
    badge: null,
  ),
  (
    label: 'Area changes',
    icon: Icons.edit_location_alt_outlined,
    superOnly: false,
    build: AreaChangesSection.new,
    badge: null,
  ),
  (label: 'Customers', icon: Icons.people_outline, superOnly: false, build: CustomersSection.new, badge: null),
  (
    label: 'Claims & disputes',
    icon: Icons.gavel_outlined,
    superOnly: false,
    build: ClaimsSection.new,
    badge: (d) => d.i('escalated_claims') + d.i('open_disputes'),
  ),
  (label: 'Catalogue', icon: Icons.category_outlined, superOnly: false, build: CatalogueSection.new, badge: null),
  (
    label: 'Store',
    icon: Icons.storefront_outlined,
    superOnly: false,
    build: StoreSection.new,
    badge: (d) => d.l('low_stock').length,
  ),
  (label: 'Rewards & promos', icon: Icons.stars_outlined, superOnly: false, build: RewardsSection.new, badge: null),
  (label: 'Payouts', icon: Icons.payments_outlined, superOnly: false, build: PayoutsSection.new, badge: null),
  (label: 'Content', icon: Icons.campaign_outlined, superOnly: false, build: ContentSection.new, badge: null),
  (label: 'User study', icon: Icons.science_outlined, superOnly: false, build: StudySection.new, badge: null),
  (label: 'Audit log', icon: Icons.history_outlined, superOnly: false, build: AuditSection.new, badge: null),
  (label: 'Settings', icon: Icons.settings_outlined, superOnly: true, build: SettingsSection.new, badge: null),
];

final selectedSectionProvider = NotifierProvider<SelectedSection, String>(SelectedSection.new);

class SelectedSection extends Notifier<String> {
  @override
  String build() => 'Dashboard';
  void select(String label) => state = label;
}

/// Figma admin layout: brand sidebar on the left, header with breadcrumb,
/// date and profile pill, section content on the right. On narrow screens
/// the sidebar becomes a drawer.
class AdminShell extends ConsumerWidget {
  const AdminShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(currentProfileProvider).value;
    final isSuper = profile?.role == UserRole.superAdmin;
    final sections = [
      for (final s in adminSections)
        if (!s.superOnly || isSuper) s,
    ];
    final label = ref.watch(selectedSectionProvider);
    final section = sections.where((s) => s.label == label).firstOrNull ?? sections.first;
    final dash = ref.watch(dashboardProvider).value;

    Widget sidebar(bool inDrawer) => _Sidebar(
      sections: sections,
      selected: section.label,
      dash: dash,
      onSelect: (s) {
        ref.read(selectedSectionProvider.notifier).select(s);
        if (inDrawer) Navigator.of(context).pop();
      },
    );

    return LayoutBuilder(
      builder: (context, c) {
        final wide = c.maxWidth >= 900;
        return Scaffold(
          backgroundColor: FixitColors.background,
          drawer: wide ? null : Drawer(child: sidebar(true)),
          body: Row(
            children: [
              if (wide) SizedBox(width: 250, child: sidebar(false)),
              Expanded(
                child: Column(
                  children: [
                    _Header(section: section.label, showMenu: !wide, isSuper: isSuper, name: profile?.fullName ?? ''),
                    Expanded(
                      child: KeyedSubtree(key: ValueKey(section.label), child: section.build()),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Sidebar extends ConsumerWidget {
  const _Sidebar({required this.sections, required this.selected, required this.dash, required this.onSelect});
  final List<AdminSection> sections;
  final String selected;
  final J? dash;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Container(
      color: FixitColors.ink,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(color: FixitColors.primary, borderRadius: BorderRadius.circular(10)),
                      child: const Icon(Icons.handyman, color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Fixit',
                      style: theme.textTheme.titleLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(color: FixitColors.mint, borderRadius: BorderRadius.circular(20)),
                      child: const Text(
                        'ADMIN',
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: FixitColors.onMint),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  for (final s in sections)
                    () {
                      final count = dash == null ? 0 : (s.badge?.call(dash!) ?? 0);
                      final on = s.label == selected;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 2),
                        child: Material(
                          color: on ? Colors.white.withValues(alpha: 0.12) : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                          child: ListTile(
                            dense: true,
                            selected: on,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            leading: Icon(s.icon, color: on ? FixitColors.mint : Colors.white70, size: 20),
                            title: Text(
                              s.label,
                              style: TextStyle(
                                color: on ? Colors.white : Colors.white70,
                                fontWeight: on ? FontWeight.w700 : FontWeight.w500,
                              ),
                            ),
                            trailing: count > 0
                                ? Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: FixitColors.mint,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      '$count',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: FixitColors.onMint,
                                      ),
                                    ),
                                  )
                                : null,
                            onTap: () => onSelect(s.label),
                          ),
                        ),
                      );
                    }(),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: Colors.white70),
                onPressed: () => ref.read(authRepositoryProvider).signOut(),
                icon: const Icon(Icons.logout, size: 18),
                label: const Text('Sign out'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header({required this.section, required this.showMenu, required this.isSuper, required this.name});
  final String section;
  final bool showMenu;
  final bool isSuper;
  final String name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: FixitColors.outlineSoft)),
      ),
      child: Row(
        children: [
          if (showMenu)
            Builder(
              builder: (context) => IconButton(
                tooltip: 'Menu',
                onPressed: () => Scaffold.of(context).openDrawer(),
                icon: const Icon(Icons.menu),
              ),
            ),
          Text('Admin  /  ', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          Text(section, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
          const Spacer(),
          if (MediaQuery.sizeOf(context).width > 700) ...[
            Text(
              '${DateFormat('EEE, d MMM yyyy').format(now)} · ${fmtBs(now)}',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(width: 12),
          ],
          IconButton(
            tooltip: 'Refresh',
            onPressed: () {
              for (final p in [
                dashboardProvider,
                prosProvider,
                customersProvider,
                bookingsProvider,
                claimsProvider,
                payoutsProvider,
                auditProvider,
                studyProvider,
                ordersAdminProvider,
                productsAdminProvider,
              ]) {
                ref.invalidate(p);
              }
            },
            icon: const Icon(Icons.refresh),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.fromLTRB(6, 4, 14, 4),
            decoration: BoxDecoration(color: FixitColors.surfaceMuted, borderRadius: BorderRadius.circular(30)),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 15,
                  backgroundColor: FixitColors.mint,
                  child: Text(
                    name.isEmpty ? '?' : name[0],
                    style: const TextStyle(color: FixitColors.onMint, fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(name, style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700)),
                    Text(isSuper ? 'Super admin' : 'Admin', style: theme.textTheme.labelSmall),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

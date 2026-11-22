import 'package:fixit_core/fixit_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A console section and the build phase that implements it (docs/PLAN.md).
typedef AdminSection = ({String label, IconData icon, String phase, bool superOnly});

const adminSections = <AdminSection>[
  (label: 'Dashboard', icon: Icons.dashboard_outlined, phase: '4', superOnly: false),
  (label: 'Verification', icon: Icons.fact_check_outlined, phase: '4', superOnly: false),
  (label: 'Dispatch', icon: Icons.support_agent_outlined, phase: '2', superOnly: false),
  (label: 'Bookings', icon: Icons.event_note_outlined, phase: '4', superOnly: false),
  (label: 'Professionals', icon: Icons.engineering_outlined, phase: '4', superOnly: false),
  (label: 'Customers', icon: Icons.people_outline, phase: '4', superOnly: false),
  (label: 'Claims & disputes', icon: Icons.gavel_outlined, phase: '4', superOnly: false),
  (label: 'Catalogue', icon: Icons.category_outlined, phase: '4', superOnly: false),
  (label: 'Store', icon: Icons.storefront_outlined, phase: '5', superOnly: false),
  (label: 'Rewards & promos', icon: Icons.stars_outlined, phase: '5', superOnly: false),
  (label: 'Payouts', icon: Icons.payments_outlined, phase: '4', superOnly: false),
  (label: 'Content', icon: Icons.campaign_outlined, phase: '5', superOnly: false),
  (label: 'User study', icon: Icons.science_outlined, phase: '6', superOnly: false),
  (label: 'Audit log', icon: Icons.history_outlined, phase: '4', superOnly: false),
  (label: 'Settings', icon: Icons.settings_outlined, phase: '4', superOnly: true),
];

final _selectedSectionProvider = NotifierProvider<_SelectedSection, int>(_SelectedSection.new);

class _SelectedSection extends Notifier<int> {
  @override
  int build() => 0;
  void select(int i) => state = i;
}

/// Sidebar layout: a navigation rail on desktop/tablet, a drawer on narrow
/// screens.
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
    final selected = ref.watch(_selectedSectionProvider).clamp(0, sections.length - 1);
    final section = sections[selected];
    void select(int i) => ref.read(_selectedSectionProvider.notifier).select(i);

    final appBar = AppBar(
      title: Text(section.label),
      actions: [
        if (profile != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: FixitSpacing.sm),
            child: Center(
              child: Text('${profile.fullName} · ${isSuper ? 'Super admin' : 'Admin'}'),
            ),
          ),
        IconButton(
          tooltip: 'Sign out',
          icon: const Icon(Icons.logout),
          onPressed: () => ref.read(authRepositoryProvider).signOut(),
        ),
      ],
    );
    final body = _SectionPlaceholder(section: section);

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 800) {
          return Scaffold(
            appBar: appBar,
            drawer: NavigationDrawer(
              selectedIndex: selected,
              onDestinationSelected: (i) {
                select(i);
                Navigator.of(context).pop();
              },
              children: [
                for (final s in sections)
                  NavigationDrawerDestination(icon: Icon(s.icon), label: Text(s.label)),
              ],
            ),
            body: body,
          );
        }
        return Scaffold(
          appBar: appBar,
          body: Row(
            children: [
              SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight - kToolbarHeight),
                  child: IntrinsicHeight(
                    child: NavigationRail(
                      extended: constraints.maxWidth >= 1100,
                      selectedIndex: selected,
                      onDestinationSelected: select,
                      labelType: constraints.maxWidth >= 1100
                          ? NavigationRailLabelType.none
                          : NavigationRailLabelType.all,
                      destinations: [
                        for (final s in sections)
                          NavigationRailDestination(icon: Icon(s.icon), label: Text(s.label)),
                      ],
                    ),
                  ),
                ),
              ),
              const VerticalDivider(width: 1),
              Expanded(child: body),
            ],
          ),
        );
      },
    );
  }
}

class _SectionPlaceholder extends StatelessWidget {
  const _SectionPlaceholder({required this.section});
  final AdminSection section;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(section.icon, size: 56, color: theme.colorScheme.primary),
          const SizedBox(height: FixitSpacing.md),
          Text(section.label, style: theme.textTheme.titleLarge),
          const SizedBox(height: FixitSpacing.sm),
          Text('Coming in phase ${section.phase}'),
        ],
      ),
    );
  }
}

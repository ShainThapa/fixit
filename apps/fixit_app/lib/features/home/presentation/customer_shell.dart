import 'package:fixit_core/fixit_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

/// Floating pill dock (Figma): Home · Shop · Bookings · Rewards · Profile.
/// Records live under Bookings and Profile.
class CustomerShell extends StatelessWidget {
  const CustomerShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = [
      (Icons.home_outlined, Icons.home, l10n.navHome),
      (Icons.shopping_bag_outlined, Icons.shopping_bag, l10n.navStore),
      (Icons.calendar_today_outlined, Icons.calendar_today, l10n.navBookings),
      (Icons.sell_outlined, Icons.sell, l10n.navRewards),
      (Icons.person_outline, Icons.person, l10n.navProfile),
    ];
    return Scaffold(
      body: shell,
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 16),
          child: Center(
            heightFactor: 1,
            child: FixitDock(
              key: const ValueKey('customerDock'),
              children: [
                for (var i = 0; i < items.length; i++)
                  FixitDockButton(
                    icon: items[i].$1,
                    selectedIcon: items[i].$2,
                    label: items[i].$3,
                    selected: shell.currentIndex == i,
                    onTap: () => shell.goBranch(i, initialLocation: i == shell.currentIndex),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class FixitDock extends StatelessWidget {
  const FixitDock({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: dark ? Theme.of(context).colorScheme.surfaceContainerHighest : Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(FixitRadius.pill),
        border: Border.all(color: dark ? Colors.transparent : const Color(0xFFDCE9FF)),
        boxShadow: const [
          BoxShadow(color: Color(0x0D0B1C30), blurRadius: 15, offset: Offset(0, 10)),
          BoxShadow(color: Color(0x0D0B1C30), blurRadius: 6, offset: Offset(0, 4)),
        ],
      ),
      child: Row(mainAxisSize: MainAxisSize.min, spacing: 8, children: children),
    );
  }
}

/// 48 dp round tab; the selected one is filled green.
class FixitDockButton extends StatelessWidget {
  const FixitDockButton({
    super.key,
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      selected: selected,
      button: true,
      label: label,
      excludeSemantics: true,
      child: Tooltip(
        message: label,
        child: Material(
          color: selected ? scheme.primary : Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox.square(
              dimension: kMinTouchTarget,
              child: Icon(
                selected ? selectedIcon : icon,
                size: 20,
                color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

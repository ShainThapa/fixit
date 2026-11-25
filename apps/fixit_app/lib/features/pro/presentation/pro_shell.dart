import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../home/presentation/customer_shell.dart';
import '../pro_common.dart';

/// Pro dock (Figma): Home · Requests · Bookings · Earnings · Profile.
/// Fixit Team members see "Assigned" and "Work log" instead.
/// The shell also keeps data live (Realtime) and runs location sharing.
class ProShell extends ConsumerStatefulWidget {
  const ProShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  ConsumerState<ProShell> createState() => _ProShellState();
}

class _ProShellState extends ConsumerState<ProShell> {
  @override
  void initState() {
    super.initState();
    // Share location only while a job is on the way.
    ref.listenManual(proJobsProvider, (_, next) {
      final travelling = next.value?.where((j) => j.status == BookingStatus.onTheWay).firstOrNull;
      ref.read(locationSharerProvider).sync(travelling);
    }, fireImmediately: true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shell = widget.shell;
    ref.listen(proChangesProvider, (_, _) => refreshPro(ref));
    final team = ref.watch(proDashboardProvider).value?.isFixitTeam ?? false;
    final newRequests = ref.watch(proDashboardProvider).value?.newRequests ?? 0;

    final items = [
      (Icons.home_outlined, Icons.home, l10n.navHome, 0),
      (Icons.handyman_outlined, Icons.handyman, team ? l10n.navAssigned : l10n.navRequests, newRequests),
      (Icons.calendar_today_outlined, Icons.calendar_today, l10n.navBookings, 0),
      (Icons.payments_outlined, Icons.payments, team ? l10n.navWorkLog : l10n.navEarnings, 0),
      (Icons.person_outline, Icons.person, l10n.navProfile, 0),
    ];
    return Scaffold(
      body: shell,
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 16),
          child: Center(
            heightFactor: 1,
            child: FixitDock(
              key: const ValueKey('proDock'),
              children: [
                for (var i = 0; i < items.length; i++)
                  Badge(
                    isLabelVisible: items[i].$4 > 0 && shell.currentIndex != i,
                    label: Text('${items[i].$4}'),
                    child: FixitDockButton(
                      icon: items[i].$1,
                      selectedIcon: items[i].$2,
                      label: items[i].$3,
                      selected: shell.currentIndex == i,
                      onTap: () => shell.goBranch(i, initialLocation: i == shell.currentIndex),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

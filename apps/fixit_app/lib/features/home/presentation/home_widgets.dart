import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/format.dart';
import '../../../common/widgets.dart';
import '../../../router/app_stage.dart';

/// Bell with the unread count, opening the notification centre.
class NotificationBell extends ConsumerWidget {
  const NotificationBell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => CircleIconButton(
    icon: Icons.notifications_none,
    tooltip: context.l10n.notifications,
    badge: ref.watch(unreadNotificationsProvider),
    onPressed: () => context.push(Routes.notifications),
  );
}

/// Figma header: avatar, "Namaste, Aasha 👋", current address (tap to
/// switch), and round actions on the right.
class GreetingHeader extends ConsumerWidget {
  const GreetingHeader({super.key, this.overline, this.actions = const []});
  final String? overline;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final profile = ref.watch(currentProfileProvider).value;
    final addresses = ref.watch(myAddressesProvider).value ?? const <Address>[];
    final areas = ref.watch(serviceAreasProvider).value ?? const <ServiceArea>[];
    final current = addresses.where((a) => a.isDefault).firstOrNull ?? addresses.firstOrNull;
    final area = areas.where((a) => a.id == current?.areaId).firstOrNull;
    final firstName = profile?.firstName ?? '';

    return Row(
      children: [
        InkWell(
          customBorder: const CircleBorder(),
          onTap: () => context.go(Routes.profile),
          child: PersonAvatar(name: profile?.fullName ?? '', size: 44, photoUrl: profile?.avatarUrl),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (overline != null)
                Text(overline!, style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              Text(
                l10n.greeting(firstName),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.4,
                ),
              ),
              if (current != null)
                InkWell(
                  onTap: addresses.length > 1
                      ? () => _switchAddress(context, ref, addresses)
                      : () => context.push(Routes.addresses),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      children: [
                        Icon(Icons.location_on_outlined, size: 14, color: theme.colorScheme.primary),
                        const SizedBox(width: 3),
                        Flexible(
                          child: Text(
                            [?area?.localizedName(context.lang), current.district.label(l10n)].join(', '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                          ),
                        ),
                        Icon(Icons.keyboard_arrow_down, size: 16, color: theme.colorScheme.onSurfaceVariant),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        for (final a in actions) Padding(padding: const EdgeInsets.only(left: 6), child: a),
      ],
    );
  }

  Future<void> _switchAddress(BuildContext context, WidgetRef ref, List<Address> addresses) async {
    final l10n = context.l10n;
    final picked = await showModalBottomSheet<String>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(l10n.chooseAddress, style: Theme.of(context).textTheme.titleMedium),
            ),
            for (final a in addresses)
              ListTile(
                leading: Icon(
                  a.isDefault ? Icons.radio_button_checked : Icons.radio_button_off,
                  color: FixitColors.primary,
                ),
                title: Text(a.label),
                subtitle: Text('${a.wardTole} · ${a.landmark}'),
                onTap: () => Navigator.pop(context, a.id),
              ),
            ListTile(
              leading: const Icon(Icons.edit_location_alt_outlined),
              title: Text(l10n.manageAddresses),
              onTap: () => Navigator.pop(context, '__manage__'),
            ),
          ],
        ),
      ),
    );
    if (picked == null || !context.mounted) return;
    if (picked == '__manage__') {
      context.push(Routes.addresses);
      return;
    }
    await guarded(context, () => ref.read(accountRepositoryProvider).setDefaultAddress(picked));
    ref.invalidate(myAddressesProvider);
  }
}

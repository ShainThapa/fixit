import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/widgets.dart';
import '../../../router/app_stage.dart';
import '../../rewards/presentation/rewards_screen.dart';
import '../../store/mock_payment.dart';
import 'home_widgets.dart';

/// My Profile (Figma): profile card, rewards, warranty coverage and the
/// account menu.
class ProfileTab extends ConsumerWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final profile = ref.watch(currentProfileProvider).value;
    final account = ref.watch(accountDetailsProvider).value;
    final rewards = ref.watch(rewardsSummaryProvider).value;
    final records = ref.watch(myRecordsProvider).value ?? const <ServiceRecord>[];
    final orders = ref.watch(myOrdersProvider).value ?? const <StoreOrder>[];
    final addresses = ref.watch(myAddressesProvider).value ?? const <Address>[];
    final vouchers = (ref.watch(myVouchersProvider).value ?? const <Voucher>[]).where((v) => v.usable(DateTime.now()));
    final now = DateTime.now();
    final covered = records.where((r) => r.warrantyActive(now)).length;
    final openClaims = records.where((r) => r.openClaim != null).length;
    final inTransit = orders.where((o) => o.isOpen).length;
    final home = addresses.where((a) => a.isDefault).firstOrNull;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            PageHeader(
              title: l10n.myProfile,
              onBack: null,
              actions: [
                CircleIconButton(
                  icon: Icons.settings_outlined,
                  tooltip: l10n.settingsTitle,
                  onPressed: () => context.push(Routes.appSettings),
                ),
                const NotificationBell(),
              ],
            ),
            FixitCard(
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PersonAvatar(name: profile?.fullName ?? '', size: 64, photoUrl: profile?.avatarUrl),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    profile?.fullName ?? '',
                                    style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Icon(
                                  Icons.verified,
                                  size: 18,
                                  color: theme.colorScheme.primary,
                                  semanticLabel: l10n.verifiedAccount,
                                ),
                              ],
                            ),
                            if (profile?.phone != null)
                              Row(
                                children: [
                                  const Icon(Icons.call_outlined, size: 14),
                                  const SizedBox(width: 4),
                                  Text(profile!.phone!, style: theme.textTheme.bodySmall),
                                ],
                              ),
                            if (account?.email != null)
                              Row(
                                children: [
                                  const Icon(Icons.mail_outline, size: 14),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      account!.email!,
                                      style: theme.textTheme.bodySmall,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                      CircleIconButton(
                        icon: Icons.edit_outlined,
                        tooltip: l10n.editProfile,
                        onPressed: () => context.push(Routes.editProfile),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  InkWell(
                    onTap: () => context.go(Routes.rewards),
                    child: Row(
                      children: [
                        const IconTile(icon: Icons.military_tech_outlined, size: 36),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${l10n.fixitRewards}: ${l10n.rewardsPoints(rewards?.balance ?? 0)}',
                                style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              if (rewards != null)
                                Text(
                                  tierLabel(context, rewards.tier).toUpperCase(),
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: const Color(0xFF3B5BA9),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Text(
                          l10n.viewPerks,
                          style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.primary),
                        ),
                        Icon(Icons.chevron_right, color: theme.colorScheme.primary),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            FixitCard(
              onTap: () => context.push(Routes.records),
              child: Row(
                children: [
                  const IconTile(icon: Icons.home_repair_service_outlined, size: 40),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.activeCoverage,
                          style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          l10n.coverageLine(covered, openClaims),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
            ),
            const SizedBox(height: 12),
            FixitCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _MenuTile(
                    icon: Icons.badge_outlined,
                    title: l10n.personalInfo,
                    subtitle: l10n.personalInfoBody,
                    onTap: () => context.push(Routes.editProfile),
                  ),
                  _MenuTile(
                    icon: Icons.location_on_outlined,
                    title: l10n.savedAddresses,
                    subtitle: home == null ? l10n.addNewAddress : '${home.label}: ${home.wardTole}',
                    onTap: () => context.push(Routes.addresses),
                  ),
                  _MenuTile(
                    icon: Icons.credit_card_outlined,
                    title: l10n.paymentMethods,
                    subtitle: l10n.preferredIs(paymentLabel(context, account?.preferredPayment ?? PaymentMethod.cash)),
                    onTap: () => context.push(Routes.paymentMethods),
                  ),
                  _MenuTile(
                    icon: Icons.inventory_2_outlined,
                    title: l10n.myOrders,
                    subtitle: l10n.myOrdersBody,
                    badge: inTransit > 0 ? l10n.inTransit(inTransit) : null,
                    onTap: () => context.push(Routes.orders),
                  ),
                  _MenuTile(
                    icon: Icons.receipt_long_outlined,
                    title: l10n.invoicesWarranties,
                    subtitle: l10n.invoicesWarrantiesBody,
                    onTap: () => context.push(Routes.records),
                  ),
                  _MenuTile(
                    icon: Icons.sell_outlined,
                    title: l10n.rewardsVouchers,
                    subtitle: l10n.vouchersAvailable(vouchers.length),
                    onTap: () => context.go(Routes.rewards),
                  ),
                  _MenuTile(
                    icon: Icons.support_agent,
                    title: l10n.helpSupport,
                    subtitle: l10n.helpSupportBody,
                    onTap: () => context.push(Routes.help),
                  ),
                  _MenuTile(
                    icon: Icons.tune,
                    title: l10n.appSettings,
                    subtitle: l10n.appSettingsBody,
                    onTap: () => context.push(Routes.appSettings),
                    last: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: FixitColors.error,
                side: BorderSide(color: FixitColors.error.withValues(alpha: 0.4)),
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: () async {
                final ok = await confirmDialog(context, l10n.signOutQ, l10n.signOutBody, yes: l10n.signOut);
                if (ok) await ref.read(authRepositoryProvider).signOut();
              },
              icon: const Icon(Icons.logout),
              label: Text(l10n.signOut),
            ),
            const SizedBox(height: 12),
            Text(l10n.appVersion('0.1.0'), textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
            Text(l10n.privacyShort, textAlign: TextAlign.center, style: theme.textTheme.labelSmall),
          ],
        ),
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.badge,
    this.last = false,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final String? badge;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        ListTile(
          onTap: onTap,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          leading: IconTile(
            icon: icon,
            size: 40,
            color: Theme.of(context).colorScheme.onSurface,
            background: FixitPalette.of(context).panel,
          ),
          title: Text(title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
          subtitle: Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (badge != null)
                StatusPill(label: badge!, foreground: FixitColors.onMint, background: FixitColors.mint),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
        if (!last) const Divider(height: 1, indent: 68),
      ],
    );
  }
}

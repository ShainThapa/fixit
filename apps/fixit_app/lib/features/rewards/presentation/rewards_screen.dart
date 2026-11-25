import 'package:fixit_core/fixit_core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../common/format.dart';
import '../../../common/widgets.dart';
import '../../../router/app_stage.dart';

String tierLabel(BuildContext context, RewardTier t) => switch (t) {
  RewardTier.bronze => context.l10n.tierBronze,
  RewardTier.silver => context.l10n.tierSilver,
  RewardTier.gold => context.l10n.tierGold,
};

String ledgerReason(BuildContext context, String reason) {
  final l10n = context.l10n;
  final key = reason.split(':').first;
  return switch (key) {
    'booking_completed' => l10n.ledgerBooking,
    'verified_review' => l10n.ledgerReview,
    'referral' => l10n.ledgerReferral,
    'welcome_bonus' => l10n.ledgerWelcome,
    'voucher' => l10n.ledgerVoucher,
    'store_purchase' => l10n.ledgerStore,
    'store_redeem' => l10n.ledgerStoreRedeem,
    'store_refund' => l10n.ledgerStoreRefund,
    _ => reason,
  };
}

/// Fixit Rewards (Figma): balance and tier progress, ways to earn,
/// vouchers to redeem, my vouchers, referral code and points history.
class RewardsScreen extends ConsumerWidget {
  const RewardsScreen({super.key});

  Future<void> _redeem(BuildContext context, WidgetRef ref, RewardItem item) async {
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.redeemQ),
        content: Text(
          l10n.redeemBody(localized(item.title, item.titleNe, context.lang), context.digits(item.pointsCost)),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.redeem)),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final v = await guarded(context, () => ref.read(rewardsRepositoryProvider).redeem(item.id));
    if (v == null || !context.mounted) return;
    ref
      ..invalidate(rewardsSummaryProvider)
      ..invalidate(myVouchersProvider);
    showSnack(context, l10n.redeemed(v.code));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final summary = ref.watch(rewardsSummaryProvider);
    final catalog = ref.watch(rewardCatalogProvider).value ?? const <RewardItem>[];
    final now = DateTime.now();
    final vouchers = (ref.watch(myVouchersProvider).value ?? const <Voucher>[]).where((v) => v.usable(now)).toList();
    final referral = ref.watch(accountDetailsProvider).value?.referralCode;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref
              ..invalidate(rewardCatalogProvider)
              ..invalidate(myVouchersProvider);
            ref.invalidate(rewardsSummaryProvider);
            await ref.read(rewardsSummaryProvider.future);
          },
          child: switch (summary) {
            AsyncError(:final error) => ListView(
              children: [ErrorRetry(error: error, onRetry: () => ref.invalidate(rewardsSummaryProvider))],
            ),
            AsyncData(:final value) => ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                PageHeader(
                  title: l10n.fixitRewards,
                  subtitle: l10n.fixitRewardsBody,
                  onBack: Navigator.of(context).canPop() ? () => context.pop() : null,
                ),
                _BalanceCard(summary: value),
                const SizedBox(height: 20),
                SectionTitle(title: l10n.earnMorePoints),
                const SizedBox(height: 8),
                _EarnTile(
                  icon: Icons.home_repair_service_outlined,
                  title: l10n.earnBooking,
                  body: l10n.earnBookingBody,
                  points: l10n.ptsPer100(context.digits(value.rule('booking_completed', 1))),
                  onTap: () => context.go(Routes.home),
                ),
                _EarnTile(
                  icon: Icons.shopping_basket_outlined,
                  title: l10n.earnStore,
                  body: l10n.earnStoreBody,
                  points: l10n.ptsPer100(context.digits(value.rule('store_purchase', 1))),
                  onTap: () => context.go(Routes.store),
                ),
                _EarnTile(
                  icon: Icons.rate_review_outlined,
                  title: l10n.earnReview,
                  body: l10n.earnReviewBody,
                  points: '+${context.digits(value.rule('verified_review', 20))} ${l10n.pts}',
                  onTap: () => context.go(Routes.bookings),
                ),
                _EarnTile(
                  icon: Icons.group_add_outlined,
                  title: l10n.earnReferral,
                  body: referral == null ? l10n.earnReferralBody : l10n.yourCode(referral),
                  points: '+${context.digits(value.rule('referral', 100))} ${l10n.pts}',
                  onTap: referral == null
                      ? null
                      : () {
                          Clipboard.setData(ClipboardData(text: referral));
                          SharePlus.instance.share(ShareParams(text: l10n.referralShare(referral)));
                        },
                ),
                const SizedBox(height: 16),
                if (vouchers.isNotEmpty) ...[
                  SectionTitle(title: l10n.myVouchers),
                  const SizedBox(height: 8),
                  for (final v in vouchers)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: FixitCard(
                        color: FixitColors.mint.withValues(alpha: 0.15),
                        child: Row(
                          children: [
                            const IconTile(icon: Icons.confirmation_number_outlined),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.voucherOff(context.npr(v.value)),
                                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  Text(
                                    '${v.kind == 'store' ? l10n.useInStore : l10n.useOnBooking} · ${l10n.expiresOn(context.shortDate(v.expiresAt))}',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            SelectableText(
                              v.code,
                              style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800),
                            ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 8),
                ],
                Row(
                  children: [
                    Expanded(child: SectionTitle(title: l10n.availableRewards)),
                    StatusPill(label: l10n.itemsCount(catalog.length), foreground: const Color(0xFF3B5BA9)),
                  ],
                ),
                const SizedBox(height: 8),
                for (final item in catalog)
                  _RewardCard(item: item, summary: value, onRedeem: () => _redeem(context, ref, item)),
                const SizedBox(height: 16),
                SectionTitle(title: l10n.pointsHistory),
                const SizedBox(height: 8),
                if (value.ledger.isEmpty)
                  Text(l10n.noPointsYet)
                else
                  FixitCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        for (final e in value.ledger.take(30))
                          ListTile(
                            leading: IconTile(
                              icon: e.points >= 0 ? Icons.add_circle_outline : Icons.remove_circle_outline,
                              size: 36,
                              color: e.points >= 0 ? FixitColors.primary : FixitColors.error,
                              background: (e.points >= 0 ? FixitColors.primary : FixitColors.error).withValues(
                                alpha: 0.1,
                              ),
                            ),
                            title: Text(ledgerReason(context, e.reason)),
                            subtitle: Text(context.longDate(e.at)),
                            trailing: Text(
                              '${e.points >= 0 ? '+' : '−'}${context.digits(e.points.abs())} ${l10n.pts}',
                              style: theme.textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: e.points >= 0 ? FixitColors.primary : FixitColors.error,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
            _ => const Padding(padding: EdgeInsets.all(16), child: SkeletonList(count: 4)),
          },
        ),
      ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.summary});
  final RewardsSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final s = summary;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          colors: [Color(0xFF0B7A55), Color(0xFF00573A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.currentBalance.toUpperCase(),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: FixitColors.mint,
                    letterSpacing: 0.8,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              StatusPill(
                label: l10n.tierMember(tierLabel(context, s.tier)),
                icon: Icons.verified,
                foreground: Colors.white,
                background: Colors.white.withValues(alpha: 0.18),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Semantics(
            label: l10n.rewardsPoints(s.balance),
            excludeSemantics: true,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  context.digits(s.balance),
                  style: theme.textTheme.displaySmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
                ),
                const SizedBox(width: 6),
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(l10n.points, style: theme.textTheme.titleMedium?.copyWith(color: FixitColors.mint)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  s.nextTier == null ? l10n.topTier : l10n.progressTo(tierLabel(context, s.nextTier!)),
                  style: theme.textTheme.labelMedium?.copyWith(color: Colors.white),
                ),
              ),
              if (s.nextTier != null)
                Text(
                  l10n.pointsToGo(context.digits(s.pointsToNextTier)),
                  style: theme.textTheme.labelMedium?.copyWith(color: FixitColors.mint),
                ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: s.tierProgress,
              minHeight: 8,
              color: FixitColors.mint,
              backgroundColor: Colors.white.withValues(alpha: 0.2),
            ),
          ),
          const Divider(color: Colors.white24, height: 24),
          Text(l10n.pointValue, style: theme.textTheme.labelSmall?.copyWith(color: Colors.white70)),
        ],
      ),
    );
  }
}

class _EarnTile extends StatelessWidget {
  const _EarnTile({required this.icon, required this.title, required this.body, required this.points, this.onTap});
  final IconData icon;
  final String title;
  final String body;
  final String points;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: FixitCard(
        onTap: onTap,
        child: Row(
          children: [
            IconTile(icon: icon, size: 40, color: const Color(0xFF3B5BA9), background: FixitPalette.of(context).tint),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                  Text(body, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            const SizedBox(width: 8),
            StatusPill(
              label: points,
              foreground: FixitColors.onMint,
              background: FixitColors.mint.withValues(alpha: 0.45),
            ),
          ],
        ),
      ),
    );
  }
}

class _RewardCard extends StatelessWidget {
  const _RewardCard({required this.item, required this.summary, required this.onRedeem});
  final RewardItem item;
  final RewardsSummary summary;
  final VoidCallback onRedeem;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locked = !item.unlockedFor(summary.tier);
    final short = item.pointsCost - summary.balance;
    final canRedeem = !locked && short <= 0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Opacity(
        opacity: locked ? 0.7 : 1,
        child: FixitCard(
          borderColor: locked ? FixitColors.outline : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconTile(
                    icon: locked
                        ? Icons.lock_outline
                        : item.kind == 'store'
                        ? Icons.storefront_outlined
                        : Icons.handyman_outlined,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        StatusPill(
                          label: locked
                              ? l10n.lockedFor(tierLabel(context, item.minTier!))
                              : item.kind == 'store'
                              ? l10n.storeVoucher
                              : l10n.serviceVoucher,
                          foreground: locked ? FixitColors.error : const Color(0xFF3B5BA9),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          localized(item.title, item.titleNe, context.lang),
                          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        if (item.description != null)
                          Text(
                            localized(item.description!, item.descriptionNe, context.lang),
                            style: theme.textTheme.bodySmall,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(Icons.sell_outlined, size: 18, color: FixitColors.primary),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      '${context.digits(item.pointsCost)} ${l10n.points}',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: FixitColors.primary,
                      ),
                    ),
                  ),
                  if (canRedeem)
                    FilledButton(onPressed: onRedeem, child: Text(l10n.redeem))
                  else
                    StatusPill(
                      label: locked ? l10n.lockedShort : l10n.needMorePoints(context.digits(short)),
                      foreground: theme.colorScheme.onSurfaceVariant,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

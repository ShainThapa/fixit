import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../features/booking/presentation/booking_finish.dart' show appSettingsProvider;
import 'format.dart';
import 'widgets.dart';

/// Customer home: the one-time welcome gift. Shows a Redeem button while it
/// can be redeemed, then a reminder until the voucher is used or expires.
class WelcomeOfferCard extends ConsumerStatefulWidget {
  const WelcomeOfferCard({super.key});

  @override
  ConsumerState<WelcomeOfferCard> createState() => _WelcomeOfferCardState();
}

class _WelcomeOfferCardState extends ConsumerState<WelcomeOfferCard> {
  bool _busy = false;

  Future<void> _redeem() async {
    setState(() => _busy = true);
    final ok = await guarded(context, () async {
      await ref.read(rewardsRepositoryProvider).claimWelcomeOffer();
      return true;
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok == true) {
      ref
        ..invalidate(welcomeOfferProvider)
        ..invalidate(myVouchersProvider);
      showSnack(context, context.l10n.welcomeOfferRedeemed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final offer = ref.watch(welcomeOfferProvider).value;
    final now = DateTime.now();
    if (offer == null || !(offer.eligible || offer.readyToUse(now))) return const SizedBox.shrink();

    final amount = context.npr(offer.value);
    final ready = offer.readyToUse(now);
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: FixitCard(
        color: FixitColors.mint.withValues(alpha: 0.25),
        borderColor: theme.colorScheme.primary,
        child: Row(
          children: [
            const IconTile(icon: Icons.card_giftcard),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ready ? l10n.welcomeOfferReady(amount) : l10n.welcomeOfferTitle(amount),
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    ready
                        ? l10n.welcomeOfferReadyBody(context.shortDate(offer.voucherExpiresAt!))
                        : l10n.welcomeOfferBody(amount, context.shortDate(offer.endsAt!)),
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            if (!ready) ...[
              const SizedBox(width: 8),
              FilledButton(onPressed: _busy ? null : _redeem, child: Text(l10n.redeem)),
            ],
          ],
        ),
      ),
    );
  }
}

/// Pro home: progress to the one-time bonus (independent pros only).
class ProBonusCard extends ConsumerWidget {
  const ProBonusCard({super.key, required this.jobsCompleted});
  final int jobsCompleted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final settings = ref.watch(appSettingsProvider).value;
    final goal = (settings?['pro_bonus_jobs'] as num?)?.toInt() ?? 30;
    final amount = context.npr((settings?['pro_bonus_amount'] as num?)?.toInt() ?? 3000);
    final earned = (ref.watch(proBonusesProvider).value ?? const <int>[]).isNotEmpty;
    final done = jobsCompleted.clamp(0, goal);

    return FixitCard(
      color: earned ? FixitColors.mint.withValues(alpha: 0.25) : null,
      child: Row(
        children: [
          IconTile(icon: earned ? Icons.emoji_events : Icons.emoji_events_outlined),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  earned ? l10n.proBonusEarned(amount) : l10n.proBonusTitle(amount, context.digits(goal)),
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                if (earned)
                  Text(l10n.proBonusEarnedBody, style: theme.textTheme.bodySmall)
                else ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(FixitRadius.pill),
                    child: LinearProgressIndicator(value: done / goal, minHeight: 8),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.proBonusProgress(context.digits(done), context.digits(goal)),
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

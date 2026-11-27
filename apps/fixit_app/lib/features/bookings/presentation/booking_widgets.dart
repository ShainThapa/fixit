import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../common/format.dart';
import '../../../common/widgets.dart';
import '../../../router/app_stage.dart';

String bookingStatusLabel(BuildContext context, BookingStatus s) {
  final l10n = context.l10n;
  return switch (s) {
    BookingStatus.requested => l10n.statusRequested,
    BookingStatus.awaitingDispatch => l10n.statusAwaitingDispatch,
    BookingStatus.accepted => l10n.statusAccepted,
    BookingStatus.rejected => l10n.statusRejected,
    BookingStatus.expired => l10n.statusExpired,
    BookingStatus.onTheWay => l10n.statusOnTheWay,
    BookingStatus.arrived => l10n.statusArrived,
    BookingStatus.inProgress => l10n.statusInProgress,
    BookingStatus.completed => l10n.statusCompleted,
    BookingStatus.cancelledByCustomer => l10n.statusCancelledByCustomer,
    BookingStatus.cancelledByPro => l10n.statusCancelledByPro,
    BookingStatus.disputed => l10n.statusDisputed,
    BookingStatus.closed => l10n.statusClosed,
  };
}

/// One short sentence explaining what is happening now.
String bookingStatusHelp(BuildContext context, Booking b) {
  final l10n = context.l10n;
  final name = b.pro?.firstName ?? '';
  return switch (b.status) {
    BookingStatus.requested => l10n.helpRequested,
    BookingStatus.awaitingDispatch => l10n.helpAwaitingDispatch,
    BookingStatus.accepted => l10n.helpAccepted(name),
    BookingStatus.rejected || BookingStatus.expired || BookingStatus.cancelledByPro => l10n.helpFindingAnother,
    BookingStatus.onTheWay => l10n.helpOnTheWay(name),
    BookingStatus.arrived => l10n.helpArrived(name),
    BookingStatus.inProgress => l10n.helpInProgress(name),
    BookingStatus.completed || BookingStatus.closed => l10n.helpCompleted,
    BookingStatus.cancelledByCustomer => l10n.helpCancelled,
    BookingStatus.disputed => l10n.helpDisputed,
  };
}

Color bookingStatusColor(BookingStatus s) => switch (s) {
  BookingStatus.cancelledByCustomer || BookingStatus.cancelledByPro => FixitColors.error,
  BookingStatus.disputed => const Color(0xFF8A5300),
  BookingStatus.requested ||
  BookingStatus.awaitingDispatch ||
  BookingStatus.rejected ||
  BookingStatus.expired => const Color(0xFF3B5BA9),
  _ => FixitColors.primary,
};

class BookingStatusPill extends StatelessWidget {
  const BookingStatusPill({super.key, required this.status});
  final BookingStatus status;

  @override
  Widget build(BuildContext context) =>
      StatusPill(label: bookingStatusLabel(context, status), foreground: bookingStatusColor(status), dot: true);
}

/// The professional row with call and chat buttons (Figma "Ram Shrestha").
class ProContactCard extends ConsumerWidget {
  const ProContactCard({super.key, required this.booking, this.compact = false});
  final Booking booking;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final pro = booking.pro!;
    final phone = booking.proPhone;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: FixitPalette.of(context).panel,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: FixitColors.outlineSoft),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: pro.isFixitTeam ? null : () => context.push(Routes.proProfile(pro.id)),
            child: PersonAvatar(name: pro.fullName, size: 48, fixitTeam: pro.isFixitTeam, photoUrl: pro.avatarUrl),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(pro.fullName, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                    RatingPill(rating: pro.ratingAvg),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  pro.isFixitTeam
                      ? l10n.fixitTeamBadgeLong
                      : l10n.proSubtitle(l10n.yearsExp(pro.experienceYears), l10n.jobsDone(pro.jobsCompleted)),
                  style: theme.textTheme.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (phone != null)
            IconButton.outlined(
              tooltip: l10n.callPro(pro.firstName),
              onPressed: () => launchUrl(Uri(scheme: 'tel', path: phone)),
              icon: const Icon(Icons.call_outlined, size: 20),
            ),
          if (booking.conversationId != null)
            Badge(
              isLabelVisible: booking.unread > 0,
              label: Text('${booking.unread}'),
              child: IconButton.outlined(
                tooltip: l10n.chatWith(pro.firstName),
                onPressed: () => context.push(Routes.chat(booking.id)),
                icon: const Icon(Icons.chat_bubble_outline, size: 20),
              ),
            ),
        ],
      ),
    );
  }
}

/// Card for the "My Bookings" lists.
class BookingCard extends StatelessWidget {
  const BookingCard({super.key, required this.booking});
  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final b = booking;
    final now = DateTime.now();
    final active = b.tab == BookingTab.active;
    final past = b.tab == BookingTab.past;
    final cancelled = b.tab == BookingTab.cancelled;

    return FixitCard(
      padding: EdgeInsets.zero,
      onTap: () => context.push(Routes.booking(b.id)),
      borderColor: active ? FixitColors.primary.withValues(alpha: 0.4) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (active) Container(height: 4, color: FixitColors.primary),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: BookingStatusPill(status: b.status),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: FixitPalette.of(context).tint,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '#${b.ref}',
                        style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            localized(b.categoryName, b.categoryNameNe, context.lang).toUpperCase(),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.6,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            localized(b.serviceName, b.serviceNameNe, context.lang),
                            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                    IconTile(icon: past ? Icons.check_circle_outline : categoryIcon(b.categoryIcon), size: 40),
                  ],
                ),
                const SizedBox(height: 8),
                _Meta(
                  icon: Icons.schedule,
                  text: past
                      ? l10n.completedOn(context.shortDate(b.scheduledEnd))
                      : b.asap && b.status.index <= BookingStatus.accepted.index
                      ? l10n.asapWindow(context.window(b.scheduledStart, b.scheduledEnd))
                      : context.window(b.scheduledStart, b.scheduledEnd),
                ),
                _Meta(
                  icon: Icons.place_outlined,
                  text: '${localized(b.areaName, b.areaNameNe, context.lang)} · ${b.landmark}',
                ),
                if (b.fixitTeam && !past && !cancelled) ...[const SizedBox(height: 8), const FixitTeamTag()],
                if (active && b.pro != null) ...[const SizedBox(height: 12), ProContactCard(booking: b)],
                if (!active && !past && !cancelled && b.pro != null) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      PersonAvatar(
                        name: b.pro!.fullName,
                        size: 32,
                        fixitTeam: b.pro!.isFixitTeam,
                        photoUrl: b.pro!.avatarUrl,
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: Text(l10n.assignedTo(b.pro!.fullName), style: theme.textTheme.bodySmall)),
                    ],
                  ),
                ],
                if (past) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      if (b.warrantyExpiresAt != null) WarrantyChip(expiresAt: b.warrantyExpiresAt!, now: now),
                      if (b.recordId != null)
                        StatusPill(
                          label: l10n.invoiceAvailable,
                          icon: Icons.description_outlined,
                          foreground: const Color(0xFF3B5BA9),
                        ),
                    ],
                  ),
                ],
                if (cancelled && b.cancellationFee > 0) ...[
                  const SizedBox(height: 8),
                  Text(l10n.cancelFeeCharged(context.npr(b.cancellationFee)), style: theme.textTheme.bodySmall),
                ],
                const Divider(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(past ? l10n.paid : l10n.estimatedCost, style: theme.textTheme.labelSmall),
                          Text(
                            past && b.recordTotal != null
                                ? context.npr(b.recordTotal!)
                                : context.nprRange(b.estimatedMin - b.discount, b.estimatedMax - b.discount),
                            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                    ),
                    if (b.canTrack)
                      FilledButton.icon(
                        onPressed: () => context.push(Routes.track(b.id)),
                        icon: const Icon(Icons.near_me_outlined, size: 18),
                        label: Text(l10n.liveTracking),
                      )
                    else if (past && b.recordId != null)
                      TextButton(
                        onPressed: () => context.push(Routes.record(b.recordId!)),
                        child: Text(l10n.viewWarrantyInvoice),
                      )
                    else
                      OutlinedButton(
                        onPressed: () => context.push(Routes.booking(b.id)),
                        child: Text(l10n.viewDetails),
                      ),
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

class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: Theme.of(context).colorScheme.onSurfaceVariant),
        const SizedBox(width: 6),
        Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyMedium)),
      ],
    ),
  );
}

/// "Active · 12 days left" / "Expired".
class WarrantyChip extends StatelessWidget {
  const WarrantyChip({super.key, required this.expiresAt, required this.now});
  final DateTime expiresAt;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final left = expiresAt.difference(now);
    if (left.isNegative) {
      return StatusPill(
        label: l10n.warrantyExpired,
        icon: Icons.shield_outlined,
        foreground: Theme.of(context).colorScheme.onSurfaceVariant,
      );
    }
    final days = (left.inMinutes / (24 * 60)).ceil();
    return StatusPill(
      label: l10n.warrantyActiveDays(days),
      icon: Icons.shield,
      foreground: days <= 7 ? const Color(0xFF8A5300) : FixitColors.onMint,
      background: days <= 7 ? const Color(0xFFFFF1D6) : FixitColors.mint.withValues(alpha: 0.5),
    );
  }
}

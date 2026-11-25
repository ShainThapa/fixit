import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../common/fixit_ui.dart';
import '../../../common/format.dart';
import '../../../common/widgets.dart';
import '../../../router/app_stage.dart';
import '../../booking/presentation/booking_finish.dart';
import '../../booking/presentation/booking_steps.dart';
import '../../store/mock_payment.dart';
import 'booking_widgets.dart';

/// Booking detail: status timeline, professional (call + chat), schedule,
/// address, problem, cost, and the actions allowed in the current status.
class BookingDetailScreen extends ConsumerWidget {
  const BookingDetailScreen({super.key, required this.bookingId});
  final String bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    // Realtime: refresh when the booking or the pro's location changes.
    ref.listen(bookingChangesProvider, (_, _) => ref.invalidate(bookingDetailProvider(bookingId)));
    final detail = ref.watch(bookingDetailProvider(bookingId));

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(
              title: detail.value?.ref ?? l10n.booking,
              subtitle: detail.value == null
                  ? null
                  : localized(detail.value!.serviceName, detail.value!.serviceNameNe, context.lang),
              actions: [
                if (detail.value != null && detail.value!.pro != null)
                  CircleIconButton(
                    icon: Icons.share_outlined,
                    tooltip: l10n.shareJob,
                    onPressed: () => _share(context, detail.value!),
                  ),
                CircleIconButton(
                  icon: Icons.emergency_outlined,
                  tooltip: l10n.emergencyHelp,
                  onPressed: () => showEmergencySheet(context),
                ),
              ],
            ),
            Expanded(
              child: switch (detail) {
                AsyncData(:final value) when value == null => EmptyState(
                  icon: Icons.search_off,
                  title: l10n.bookingNotFound,
                ),
                AsyncData(:final value) => RefreshIndicator(
                  onRefresh: () => ref.refresh(bookingDetailProvider(bookingId).future),
                  child: _Body(booking: value!),
                ),
                AsyncError(:final error) => ErrorRetry(
                  error: error,
                  onRetry: () => ref.invalidate(bookingDetailProvider(bookingId)),
                ),
                _ => const Padding(padding: EdgeInsets.all(16), child: SkeletonList(count: 4)),
              },
            ),
          ],
        ),
      ),
    );
  }

  static void _share(BuildContext context, Booking b) {
    final l10n = context.l10n;
    final pro = b.pro!;
    final id = pro.badges.where((x) => x.type == BadgeType.idVerified).firstOrNull?.referenceNo;
    final text = l10n.shareText(
      pro.fullName,
      id ?? l10n.notChecked,
      localized(b.serviceName, b.serviceNameNe, context.lang),
      context.window(b.scheduledStart, b.scheduledEnd),
      b.ref,
    );
    SharePlus.instance.share(ShareParams(text: pro.isFixitTeam ? '$text\n${l10n.fixitTeamBadgeLong}' : text));
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.booking});
  final Booking booking;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final b = booking;
    final fee = (ref.watch(appSettingsProvider).value?['cancellation_fee'] as num?)?.toInt() ?? 200;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      children: [
        // Status hero
        FixitCard(
          color: bookingStatusColor(b.status).withValues(alpha: 0.06),
          borderColor: bookingStatusColor(b.status).withValues(alpha: 0.3),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BookingStatusPill(status: b.status),
              const SizedBox(height: 8),
              Text(bookingStatusHelp(context, b), style: theme.textTheme.bodyMedium),
              if (b.fixitTeam) ...[const SizedBox(height: 10), const FixitTeamTag(long: true)],
              if (b.canTrack) ...[
                const SizedBox(height: 12),
                ActionButton(label: l10n.liveTracking, onPressed: () => context.push(Routes.track(b.id))),
              ],
              if (b.canReview) ...[
                const SizedBox(height: 12),
                ActionButton(label: l10n.rateJob, onPressed: () => context.push(Routes.review(b.id))),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (b.pro != null) ...[ProContactCard(booking: b), const SizedBox(height: 12)],
        // Timeline
        FixitCard(child: StatusTimeline(booking: b)),
        const SizedBox(height: 12),
        FixitCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _InfoRow(
                icon: Icons.schedule,
                label: l10n.when,
                value:
                    '${context.window(b.scheduledStart, b.scheduledEnd)}\n${l10n.bsLabel(context.bs(b.scheduledStart))}',
              ),
              _InfoRow(
                icon: Icons.place_outlined,
                label: l10n.serviceAddress,
                value: b.address == null
                    ? '${localized(b.areaName, b.areaNameNe, context.lang)} · ${b.landmark}'
                    : '${b.address!.wardTole}, ${localized(b.areaName, b.areaNameNe, context.lang)}\n${b.address!.landmark}',
              ),
              if (b.chips.isNotEmpty || (b.problemText ?? '').isNotEmpty)
                _InfoRow(
                  icon: Icons.notes,
                  label: l10n.problem,
                  value: [if (b.chips.isNotEmpty) b.chips.join(', '), ?b.problemText].join('\n'),
                ),
              if (b.photos.isNotEmpty) _PhotoThumbs(paths: b.photos, bucket: 'booking-photos'),
            ],
          ),
        ),
        const SizedBox(height: 12),
        FixitCard(
          color: FixitPalette.of(context).panel,
          child: Column(
            children: [
              if (b.recordTotal != null)
                SummaryRow(label: l10n.paid, value: context.npr(b.recordTotal!), bold: true)
              else ...[
                SummaryRow(label: l10n.estimatedCost, value: context.nprRange(b.estimatedMin, b.estimatedMax)),
                if (b.discount > 0) SummaryRow(label: l10n.voucher, value: '− ${context.npr(b.discount)}'),
              ],
              SummaryRow(label: l10n.paymentMethod, value: paymentLabel(context, b.payment)),
              if (b.cancellationFee > 0) SummaryRow(label: l10n.cancellationFee, value: context.npr(b.cancellationFee)),
              if ((b.cancelReason ?? '').isNotEmpty) SummaryRow(label: l10n.reason, value: b.cancelReason!),
            ],
          ),
        ),
        if (b.recordId != null) ...[
          const SizedBox(height: 12),
          FixitCard(
            onTap: () => context.push(Routes.record(b.recordId!)),
            child: Row(
              children: [
                const IconTile(icon: Icons.verified_outlined),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.serviceRecord,
                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      if (b.warrantyExpiresAt != null)
                        WarrantyChip(expiresAt: b.warrantyExpiresAt!, now: DateTime.now()),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
        ],
        if (b.openDispute) ...[
          const SizedBox(height: 12),
          FixitCard(
            color: FixitPalette.of(context).warningContainer,
            borderColor: FixitPalette.of(context).warningBorder,
            child: Row(
              children: [
                Icon(Icons.report_outlined, color: FixitPalette.of(context).warning),
                const SizedBox(width: 10),
                Expanded(child: Text(l10n.reportOpen)),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
        // Actions allowed for this status
        if (b.canChat && b.status != BookingStatus.closed)
          _ActionTile(icon: Icons.chat_bubble_outline, label: l10n.chat, onTap: () => context.push(Routes.chat(b.id))),
        if (b.canReschedule)
          _ActionTile(
            icon: Icons.edit_calendar_outlined,
            label: l10n.reschedule,
            onTap: () => showRescheduleSheet(context, ref, b),
          ),
        if (b.canReport)
          _ActionTile(
            icon: Icons.report_gmailerrorred_outlined,
            label: l10n.reportProblem,
            onTap: () => _report(context, ref, b),
          ),
        if (b.canCancel)
          _ActionTile(
            icon: Icons.cancel_outlined,
            label: l10n.cancelBooking,
            subtitle: b.cancelHasFee ? l10n.cancelFeeApplies(context.npr(fee)) : l10n.cancelFree,
            destructive: true,
            onTap: () => _cancel(context, ref, b, fee),
          ),
        _ActionTile(
          icon: Icons.emergency_outlined,
          label: l10n.emergencyHelp,
          onTap: () => showEmergencySheet(context),
        ),
      ],
    );
  }

  Future<void> _cancel(BuildContext context, WidgetRef ref, Booking b, int fee) async {
    final l10n = context.l10n;
    final reasons = [
      l10n.reasonChangedMind,
      l10n.reasonFixedMyself,
      l10n.reasonWrongTime,
      l10n.reasonTooLong,
      l10n.reasonOther,
    ];
    var reason = reasons.first;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(l10n.cancelBookingQ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(b.cancelHasFee ? l10n.cancelFeeApplies(context.npr(fee)) : l10n.cancelFree),
                const SizedBox(height: 8),
                for (final r in reasons)
                  RadioListTile<String>(
                    contentPadding: EdgeInsets.zero,
                    value: r,
                    // ignore: deprecated_member_use
                    groupValue: reason,
                    // ignore: deprecated_member_use
                    onChanged: (v) => setState(() => reason = v!),
                    title: Text(r),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.keepBooking)),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: FixitColors.error),
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.cancelBooking),
            ),
          ],
        ),
      ),
    );
    if (ok != true || !context.mounted) return;
    final charged = await guarded(context, () => ref.read(bookingRepositoryProvider).cancel(b.id, reason));
    if (charged == null || !context.mounted) return;
    ref
      ..invalidate(bookingDetailProvider(b.id))
      ..invalidate(myBookingsProvider)
      ..invalidate(myVouchersProvider);
    showSnack(context, charged > 0 ? l10n.cancelledWithFee(context.npr(charged)) : l10n.bookingCancelled);
  }

  Future<void> _report(BuildContext context, WidgetRef ref, Booking b) async {
    final l10n = context.l10n;
    final text = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.reportProblem),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.reportProblemBody),
            const SizedBox(height: 12),
            TextField(
              controller: text,
              maxLines: 4,
              maxLength: 1000,
              decoration: InputDecoration(hintText: l10n.reportHint),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.send)),
        ],
      ),
    );
    final value = text.text;
    text.dispose();
    if (ok != true || !context.mounted) return;
    final done = await guarded(context, () async {
      await ref.read(bookingRepositoryProvider).reportProblem(b.id, value);
      return true;
    });
    if (done == true && context.mounted) {
      ref
        ..invalidate(bookingDetailProvider(b.id))
        ..invalidate(myBookingsProvider);
      showSnack(context, l10n.reportSent);
    }
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label, required this.value});
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                Text(value, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.subtitle,
    this.destructive = false,
  });
  final IconData icon;
  final String label;
  final String? subtitle;
  final VoidCallback onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final color = destructive ? FixitColors.error : null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: FixitCard(
        padding: EdgeInsets.zero,
        child: ListTile(
          onTap: onTap,
          leading: Icon(icon, color: color),
          title: Text(
            label,
            style: TextStyle(color: color, fontWeight: FontWeight.w600),
          ),
          subtitle: subtitle == null ? null : Text(subtitle!),
          trailing: const Icon(Icons.chevron_right),
        ),
      ),
    );
  }
}

/// requested → accepted → on the way → arrived → in progress → completed.
class StatusTimeline extends StatelessWidget {
  const StatusTimeline({super.key, required this.booking});
  final Booking booking;

  static const _steps = [
    BookingStatus.requested,
    BookingStatus.accepted,
    BookingStatus.onTheWay,
    BookingStatus.arrived,
    BookingStatus.inProgress,
    BookingStatus.completed,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final b = booking;
    final reached = <BookingStatus, DateTime>{};
    for (final e in b.events) {
      reached.putIfAbsent(e.to, () => e.at);
    }
    final cancelled = b.status == BookingStatus.cancelledByCustomer;
    final rescheduled = b.events.where((e) => e.note == 'rescheduled').toList();
    int current = _steps.indexOf(switch (b.status) {
      BookingStatus.awaitingDispatch ||
      BookingStatus.rejected ||
      BookingStatus.expired ||
      BookingStatus.cancelledByPro => BookingStatus.requested,
      BookingStatus.closed ||
      BookingStatus.disputed when reached.containsKey(BookingStatus.completed) => BookingStatus.completed,
      BookingStatus.disputed => _steps.lastWhere(reached.containsKey, orElse: () => BookingStatus.requested),
      BookingStatus.cancelledByCustomer => _steps.lastWhere(reached.containsKey, orElse: () => BookingStatus.requested),
      final s => s,
    });
    if (current < 0) current = 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.timeline, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        for (var i = 0; i < _steps.length; i++)
          _TimelineRow(
            label: bookingStatusLabel(context, _steps[i]),
            time: reached[_steps[i]],
            done: i <= current && !(cancelled && i > current),
            current: i == current && !cancelled,
            last: i == _steps.length - 1,
          ),
        if (cancelled)
          _TimelineRow(
            label: bookingStatusLabel(context, BookingStatus.cancelledByCustomer),
            time: reached[BookingStatus.cancelledByCustomer],
            done: true,
            current: true,
            last: true,
            color: FixitColors.error,
          ),
        for (final r in rescheduled)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text('↻ ${l10n.rescheduledOn(context.shortDate(r.at))}', style: theme.textTheme.bodySmall),
          ),
      ],
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.label,
    required this.time,
    required this.done,
    required this.current,
    required this.last,
    this.color,
  });
  final String label;
  final DateTime? time;
  final bool done;
  final bool current;
  final bool last;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = color ?? theme.colorScheme.primary;
    final grey = FixitColors.outline;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 24,
            child: Column(
              children: [
                Icon(
                  done ? (current ? Icons.radio_button_checked : Icons.check_circle) : Icons.radio_button_unchecked,
                  size: 20,
                  color: done ? c : grey,
                ),
                if (!last) Expanded(child: Container(width: 2, color: done ? c : grey.withValues(alpha: 0.4))),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: current ? FontWeight.w700 : FontWeight.w500,
                        color: done ? null : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  if (time != null)
                    Text('${context.shortDate(time!)}, ${context.time(time!)}', style: theme.textTheme.labelSmall),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Thumbnails of private photos (signed URLs).
class _PhotoThumbs extends ConsumerWidget {
  const _PhotoThumbs({required this.paths, required this.bucket});
  final List<String> paths;
  final String bucket;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final p in paths)
          FutureBuilder<String?>(
            future: ref.read(bookingRepositoryProvider).signedUrl(bucket, p).catchError((_) => null),
            builder: (context, snap) => ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: snap.data == null
                  ? Container(
                      width: 72,
                      height: 72,
                      color: FixitPalette.of(context).tint,
                      child: const Icon(Icons.photo_outlined),
                    )
                  : Image.network(
                      snap.data!,
                      width: 72,
                      height: 72,
                      fit: BoxFit.cover,
                      semanticLabel: context.l10n.problemPhoto,
                      errorBuilder: (_, _, _) => Container(width: 72, height: 72, color: FixitPalette.of(context).tint),
                    ),
            ),
          ),
      ],
    );
  }
}

/// Safety: Police 100, plus Fixit support.
Future<void> showEmergencySheet(BuildContext context) {
  final l10n = context.l10n;
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.emergencyHelp,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(l10n.emergencyBody),
            const SizedBox(height: 16),
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: FixitColors.error, minimumSize: const Size.fromHeight(52)),
              onPressed: () => launchUrl(Uri(scheme: 'tel', path: '100')),
              icon: const Icon(Icons.local_police_outlined),
              label: Text(l10n.callPolice),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => launchUrl(Uri(scheme: 'tel', path: supportPhone)),
              icon: const Icon(Icons.support_agent),
              label: Text(l10n.callFixitSupport),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Fixit's support line (demo number).
const supportPhone = '+9779801000000';
const supportEmail = 'support@fixit.test';

/// Pick a new date and slot. For an assigned pro, the server checks they
/// are still free at the new time.
Future<void> showRescheduleSheet(BuildContext context, WidgetRef ref, Booking b) async {
  final picked = await showModalBottomSheet<DateTime>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => _RescheduleSheet(booking: b),
  );
  if (picked == null || !context.mounted) return;
  final ok = await guarded(context, () async {
    await ref.read(bookingRepositoryProvider).reschedule(b.id, picked);
    return true;
  });
  if (ok == true && context.mounted) {
    ref
      ..invalidate(bookingDetailProvider(b.id))
      ..invalidate(myBookingsProvider);
    showSnack(context, context.l10n.rescheduledTo('${context.dayLabel(picked)}, ${context.time(picked)}'));
  }
}

class _RescheduleSheet extends ConsumerStatefulWidget {
  const _RescheduleSheet({required this.booking});
  final Booking booking;

  @override
  ConsumerState<_RescheduleSheet> createState() => _RescheduleSheetState();
}

class _RescheduleSheetState extends ConsumerState<_RescheduleSheet> {
  DateTime _day = DateUtils.dateOnly(DateTime.now());

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final today = DateUtils.dateOnly(DateTime.now());
    final q = (serviceId: widget.booking.serviceId, areaId: widget.booking.areaId, day: _day);
    final slots = ref.watch(slotsProvider(q));
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.7,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(l10n.reschedule, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 48,
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                children: [
                  for (var i = 0; i < 14; i++)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(context.dayLabel(today.add(Duration(days: i)))),
                        selected: DateUtils.isSameDay(_day, today.add(Duration(days: i))),
                        onSelected: (_) => setState(() => _day = today.add(Duration(days: i))),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Text(l10n.bsLabel(context.bs(_day)), style: theme.textTheme.bodySmall),
            ),
            Expanded(
              child: switch (slots) {
                AsyncData(:final value) when value.isEmpty => EmptyState(
                  icon: Icons.event_busy,
                  title: l10n.noSlotsLeft,
                ),
                AsyncData(:final value) => ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    for (final s in value)
                      ListTile(
                        enabled: s.bookable,
                        leading: const Icon(Icons.schedule),
                        title: Text('${context.time(s.start)} – ${context.time(s.end)}'),
                        subtitle: Text(
                          s.proCount > 0
                              ? l10n.prosFree(s.proCount)
                              : s.teamAvailable
                              ? l10n.fixitTeamBadge
                              : l10n.slotFull,
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.pop(context, s.start),
                      ),
                  ],
                ),
                AsyncError(:final error) => ErrorRetry(error: error, onRetry: () => ref.invalidate(slotsProvider(q))),
                _ => const Center(child: CircularProgressIndicator()),
              },
            ),
          ],
        ),
      ),
    );
  }
}

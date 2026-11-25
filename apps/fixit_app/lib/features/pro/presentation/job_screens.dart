import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_map/flutter_map.dart' show Marker;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../common/fixit_ui.dart';
import '../../../common/format.dart';
import '../../../common/maps.dart';
import '../../../common/photo_picker.dart';
import '../../../common/widgets.dart';
import '../../../router/app_stage.dart';
import '../../booking/presentation/booking_finish.dart' show StarRow, reviewTagLabel;
import '../../store/mock_payment.dart';
import '../pro_common.dart';
import 'requests_screen.dart';

// ------------------------------------------------------------ schedule ------

/// Bookings tab: my jobs grouped by day (upcoming first), then history.
class ProScheduleScreen extends ConsumerWidget {
  const ProScheduleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final jobs = ref.watch(proJobsProvider);
    final all = jobs.value ?? const <ProJob>[];
    final live = all.where((j) => j.isLive).toList()..sort((a, b) => a.scheduledStart.compareTo(b.scheduledStart));
    final past = all.where((j) => !j.isLive).toList()..sort((a, b) => b.scheduledStart.compareTo(a.scheduledStart));
    final byDay = <DateTime, List<ProJob>>{};
    for (final j in live) {
      byDay.putIfAbsent(DateUtils.dateOnly(j.scheduledStart), () => []).add(j);
    }

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            refreshPro(ref);
            await ref.read(proJobsProvider.future);
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              const ProHeader(),
              const SizedBox(height: 16),
              Text(l10n.mySchedule, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
              Text(
                l10n.myScheduleBody,
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 12),
              if (jobs.hasError && all.isEmpty)
                ErrorRetry(error: jobs.error, onRetry: () => ref.invalidate(proJobsProvider))
              else if (jobs.isLoading && all.isEmpty)
                const SkeletonList()
              else if (live.isEmpty)
                EmptyState(
                  icon: Icons.event_available_outlined,
                  title: l10n.noUpcomingJobs,
                  body: l10n.noUpcomingJobsBody,
                ),
              for (final e in byDay.entries) ...[
                Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 6),
                  child: Text(
                    '${context.dayLabel(e.key)} · ${context.bs(e.key)}',
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
                for (final j in e.value)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _ScheduleTile(job: j),
                  ),
              ],
              if (past.isNotEmpty) ...[
                const SizedBox(height: 16),
                SectionTitle(title: l10n.jobHistory),
                const SizedBox(height: 6),
                for (final j in past.take(30))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _ScheduleTile(job: j),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ScheduleTile extends StatelessWidget {
  const _ScheduleTile({required this.job});
  final ProJob job;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final j = job;
    return FixitCard(
      onTap: () => context.push(Routes.proJob(j.id)),
      child: Row(
        children: [
          SizedBox(
            width: 64,
            child: Column(
              children: [
                Text(
                  context.time(j.scheduledStart),
                  style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
                if (!j.isLive) Text(context.shortDate(j.scheduledStart), style: theme.textTheme.labelSmall),
              ],
            ),
          ),
          Container(width: 3, height: 44, color: j.isLive ? FixitColors.primary : FixitColors.outline),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  localized(j.serviceName, j.serviceNameNe, context.lang),
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                Text(
                  '${j.customer.firstName} · ${localized(j.areaName, j.areaNameNe, context.lang)} · ${payoutText(context, j)}',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          proStatusPill(context, j.status),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------- job detail ------

/// One job (or open request): steps, customer, problem, photos, address,
/// payout, and the action for the current status.
class ProJobScreen extends ConsumerWidget {
  const ProJobScreen({super.key, required this.bookingId});
  final String bookingId;

  Future<void> _step(BuildContext context, WidgetRef ref, ProJob job, BookingStatus next) async {
    if (next == BookingStatus.completed) {
      context.push(Routes.proComplete(job.id));
      return;
    }
    final code = switch (next) {
      BookingStatus.onTheWay => 'on_the_way',
      BookingStatus.arrived => 'arrived',
      _ => 'in_progress',
    };
    final ok = await guarded(context, () async {
      await ref.read(proRepositoryProvider).setStatus(job.id, code);
      return true;
    });
    // No snackbar here: it would cover the next-step button. The status card
    // already says when location sharing is on.
    if (ok == true && context.mounted) refreshPro(ref, jobId: job.id);
  }

  Future<void> _handBack(BuildContext context, WidgetRef ref, ProJob job, bool team) async {
    final l10n = context.l10n;
    final text = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(team ? l10n.flagProblem : l10n.cancelJob),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(team ? l10n.flagProblemBody : l10n.cancelJobBody),
            const SizedBox(height: 12),
            TextField(
              controller: text,
              decoration: InputDecoration(hintText: l10n.handBackHint),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.keepJob)),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: FixitColors.error),
            onPressed: () => Navigator.pop(context, true),
            child: Text(team ? l10n.sendToDispatch : l10n.cancelJob),
          ),
        ],
      ),
    );
    final reason = text.text;
    text.dispose();
    if (ok != true || !context.mounted) return;
    final done = await guarded(context, () async {
      await ref.read(proRepositoryProvider).handBack(job.id, reason);
      return true;
    });
    if (done == true && context.mounted) {
      refreshPro(ref, jobId: job.id);
      showSnack(context, l10n.handedBackDone);
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    ref.listen(proChangesProvider, (_, _) => ref.invalidate(proJobProvider(bookingId)));
    final job = ref.watch(proJobProvider(bookingId));
    final team = ref.watch(proDashboardProvider).value?.isFixitTeam ?? false;
    final now = DateTime.now();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(
              title: job.value?.ref ?? l10n.job,
              subtitle: job.value == null
                  ? null
                  : localized(job.value!.serviceName, job.value!.serviceNameNe, context.lang),
            ),
            Expanded(
              child: switch (job) {
                AsyncData(:final value) when value == null => EmptyState(
                  icon: Icons.search_off,
                  title: l10n.jobNotFound,
                ),
                AsyncData(:final value) => RefreshIndicator(
                  onRefresh: () => ref.refresh(proJobProvider(bookingId).future),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    children: [
                      _StatusHeader(job: value!),
                      const SizedBox(height: 12),
                      _CustomerCard(job: value),
                      const SizedBox(height: 12),
                      FixitCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.issueDescription.toUpperCase(),
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.6,
                              ),
                            ),
                            const SizedBox(height: 6),
                            if (value.chips.isNotEmpty)
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [for (final c in value.chips) Chip(label: Text(c))],
                              ),
                            if ((value.problemText ?? '').isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text('“${value.problemText}”', style: const TextStyle(fontStyle: FontStyle.italic)),
                            ],
                            if (value.photos.isNotEmpty) ...[
                              const SizedBox(height: 10),
                              _Photos(paths: value.photos, bucket: 'booking-photos'),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      _AddressCard(job: value),
                      const SizedBox(height: 12),
                      _MoneyCard(job: value),
                      if (value.customerReview != null) ...[
                        const SizedBox(height: 12),
                        FixitCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.customerReview,
                                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 4),
                              StarRow(rating: value.customerReview!.rating),
                              if ((value.customerReview!.body ?? '').isNotEmpty) Text(value.customerReview!.body!),
                              if (value.customerReview!.tags.isNotEmpty)
                                Text(
                                  value.customerReview!.tags.map((t) => reviewTagLabel(context, t)).join(' · '),
                                  style: theme.textTheme.bodySmall,
                                ),
                            ],
                          ),
                        ),
                      ],
                      if (value.isDone && !value.customerRated) ...[
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: () => showRateCustomer(context, ref, value),
                          icon: const Icon(Icons.star_outline),
                          label: Text(l10n.rateCustomer(value.customer.firstName)),
                        ),
                      ],
                      if (value.canHandBack) ...[
                        const SizedBox(height: 16),
                        TextButton.icon(
                          style: TextButton.styleFrom(foregroundColor: FixitColors.error),
                          onPressed: () => _handBack(context, ref, value, team),
                          icon: const Icon(Icons.report_outlined),
                          label: Text(team ? l10n.flagProblem : l10n.cancelJob),
                        ),
                      ],
                    ],
                  ),
                ),
                AsyncError(:final error) => ErrorRetry(
                  error: error,
                  onRetry: () => ref.invalidate(proJobProvider(bookingId)),
                ),
                _ => const Padding(padding: EdgeInsets.all(16), child: SkeletonList()),
              },
            ),
            if (job.value case final j? when j.isOpenRequest(now))
              BottomDock(
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: FixitColors.error,
                          minimumSize: const Size.fromHeight(52),
                        ),
                        onPressed: () => showRejectSheet(context, ref, j),
                        child: Text(l10n.reject),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: FixitColors.primary,
                          minimumSize: const Size.fromHeight(52),
                        ),
                        onPressed: () => showAcceptSheet(context, ref, j),
                        child: Text(l10n.accept),
                      ),
                    ),
                  ],
                ),
              )
            else if (job.value case final j? when j.nextStep != null && j.isLive)
              BottomDock(
                child: ActionButton(
                  label: nextStepLabel(context, j.nextStep!),
                  onPressed: () => _step(context, ref, j, j.nextStep!),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StatusHeader extends StatelessWidget {
  const _StatusHeader({required this.job});
  final ProJob job;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    const steps = [
      BookingStatus.accepted,
      BookingStatus.onTheWay,
      BookingStatus.arrived,
      BookingStatus.inProgress,
      BookingStatus.completed,
    ];
    final idx = steps.indexOf(job.isDone ? BookingStatus.completed : job.status);
    return FixitCard(
      color: FixitColors.mint.withValues(alpha: 0.1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: proStatusPill(context, job.status)),
              if (job.offerExpiresAt != null && job.isOpenRequest(DateTime.now()))
                OfferCountdown(expiresAt: job.offerExpiresAt!),
              if (job.fixitTeam) const FixitTeamTag(),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            context.window(job.scheduledStart, job.scheduledEnd),
            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          Text(l10n.bsLabel(context.bs(job.scheduledStart)), style: theme.textTheme.bodySmall),
          if (idx >= 0) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                for (var i = 0; i < steps.length; i++)
                  Expanded(
                    child: Column(
                      children: [
                        Container(
                          height: 6,
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          decoration: BoxDecoration(
                            color: i <= idx ? FixitColors.primary : FixitColors.outlineSoft,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          proStatusLabel(context, steps[i]),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontWeight: i == idx ? FontWeight.w800 : FontWeight.w400,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
          if (job.status == BookingStatus.onTheWay) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.share_location, size: 18, color: FixitColors.primary),
                const SizedBox(width: 6),
                Expanded(child: Text(l10n.sharingLocation, style: theme.textTheme.bodySmall)),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _CustomerCard extends StatelessWidget {
  const _CustomerCard({required this.job});
  final ProJob job;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return FixitCard(
      child: Row(
        children: [
          PersonAvatar(name: job.customer.fullName),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  job.address == null ? job.customer.firstName : job.customer.fullName,
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                Text(
                  job.customer.jobs > 0 ? l10n.customerJobs(job.customer.jobs) : l10n.newCustomer,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          if (job.customerPhone != null)
            IconButton.outlined(
              tooltip: l10n.callCustomer,
              onPressed: () => launchUrl(Uri(scheme: 'tel', path: job.customerPhone)),
              icon: const Icon(Icons.call_outlined),
            ),
          if (job.conversationId != null)
            Badge(
              isLabelVisible: job.unread > 0,
              label: Text('${job.unread}'),
              child: IconButton.outlined(
                tooltip: l10n.chatWith(job.customer.firstName),
                onPressed: () => context.push(Routes.proChat(job.id)),
                icon: const Icon(Icons.chat_bubble_outline),
              ),
            ),
        ],
      ),
    );
  }
}

class _AddressCard extends StatelessWidget {
  const _AddressCard({required this.job});
  final ProJob job;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final a = job.address;
    final dest = job.destination;
    return FixitCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.place_outlined, color: theme.colorScheme.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      a == null
                          ? localized(job.areaName, job.areaNameNe, context.lang)
                          : '${a.wardTole}, ${localized(job.areaName, job.areaNameNe, context.lang)}',
                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(l10n.landmarkIs(a?.landmark ?? job.landmark), style: theme.textTheme.bodySmall),
                    if (a == null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(l10n.exactAddressAfterAccept, style: theme.textTheme.labelSmall),
                      ),
                  ],
                ),
              ),
              if (job.distanceKm != null)
                StatusPill(
                  label: l10n.kmAway(context.digits(job.distanceKm!.toStringAsFixed(1))),
                  icon: Icons.near_me_outlined,
                ),
            ],
          ),
          if (dest != null) ...[
            const SizedBox(height: 12),
            MiniMap(
              center: dest,
              height: 150,
              zoom: a?.lat != null ? 17 : 14,
              markers: [
                Marker(
                  point: toLatLng(dest),
                  width: 44,
                  height: 44,
                  child: Semantics(
                    label: a?.lat != null ? l10n.exactPin : l10n.approximateArea,
                    child: MapPin(
                      icon: a?.lat != null ? Icons.home : Icons.blur_circular,
                      color: a?.lat != null ? FixitColors.ink : FixitColors.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              a == null
                  ? l10n.approximateArea
                  : a.lat != null
                  ? l10n.exactPin
                  : l10n.noPinYet,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
          if (a != null && dest != null) ...[
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => launchUrl(
                Uri.parse('https://www.google.com/maps/dir/?api=1&destination=${dest.lat},${dest.lng}'),
                mode: LaunchMode.externalApplication,
              ),
              icon: const Icon(Icons.map_outlined),
              label: Text(l10n.openInMaps),
            ),
          ],
        ],
      ),
    );
  }
}

class _MoneyCard extends StatelessWidget {
  const _MoneyCard({required this.job});
  final ProJob job;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final j = job;
    return FixitCard(
      color: FixitPalette.of(context).panel,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.costPayout.toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.6),
          ),
          const SizedBox(height: 6),
          if (j.recordTotal != null) ...[
            SummaryRow(label: l10n.invoiceTotal, value: context.npr(j.recordTotal!)),
            SummaryRow(label: l10n.commission, value: '− ${context.npr(j.recordCommission ?? 0)}'),
            SummaryRow(
              label: l10n.yourEarning,
              value: context.npr(j.recordTotal! - (j.recordCommission ?? 0)),
              bold: true,
            ),
            if (j.invoiceNo != null) SummaryRow(label: l10n.invoiceNo, value: j.invoiceNo!),
          ] else if (j.isWarrantyRevisit)
            Text(l10n.warrantyRevisitBody)
          else if (j.fixitTeam)
            Text(l10n.salariedBody)
          else ...[
            SummaryRow(label: l10n.customerEstimate, value: context.nprRange(j.estimatedMin, j.estimatedMax)),
            SummaryRow(label: l10n.yourPayout, value: context.nprRange(j.payoutMin, j.payoutMax), bold: true),
          ],
          SummaryRow(label: l10n.customerPays, value: paymentLabel(context, j.payment)),
        ],
      ),
    );
  }
}

class _Photos extends ConsumerWidget {
  const _Photos({required this.paths, required this.bucket});
  final List<String> paths;
  final String bucket;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final p in paths)
        FutureBuilder<String?>(
          future: ref.read(proRepositoryProvider).signedUrl(bucket, p).catchError((_) => null),
          builder: (context, s) => ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: s.data == null
                ? Container(
                    width: 80,
                    height: 80,
                    color: FixitPalette.of(context).tint,
                    child: const Icon(Icons.photo_outlined),
                  )
                : Image.network(
                    s.data!,
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                    semanticLabel: context.l10n.problemPhoto,
                  ),
          ),
        ),
    ],
  );
}

Future<void> showRateCustomer(BuildContext context, WidgetRef ref, ProJob job) async {
  final l10n = context.l10n;
  var rating = 5;
  final body = TextEditingController();
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: Text(l10n.rateCustomer(job.customer.firstName)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.rateCustomerBody, style: Theme.of(context).textTheme.bodySmall),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 1; i <= 5; i++)
                  IconButton(
                    tooltip: l10n.starsLabel(i),
                    onPressed: () => setState(() => rating = i),
                    icon: Icon(
                      i <= rating ? Icons.star_rounded : Icons.star_outline_rounded,
                      color: const Color(0xFFB7791F),
                    ),
                  ),
              ],
            ),
            TextField(
              controller: body,
              decoration: InputDecoration(hintText: l10n.optionalNote),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.send)),
        ],
      ),
    ),
  );
  final text = body.text;
  body.dispose();
  if (ok != true || !context.mounted) return;
  final done = await guarded(context, () async {
    await ref
        .read(proRepositoryProvider)
        .rateCustomer(bookingId: job.id, customerId: job.customer.id, rating: rating, body: text);
    return true;
  });
  if (done == true && context.mounted) {
    ref.invalidate(proJobProvider(job.id));
    showSnack(context, l10n.thanksForRating);
  }
}

// --------------------------------------------------------- completion -------

typedef _Part = ({String name, int qty, int unitPrice, String? productId});

/// Completion form: fast to fill on site. It creates the customer's
/// service record, invoice and warranty in one step (complete_job SQL).
class CompleteJobScreen extends ConsumerStatefulWidget {
  const CompleteJobScreen({super.key, required this.bookingId});
  final String bookingId;

  @override
  ConsumerState<CompleteJobScreen> createState() => _CompleteJobScreenState();
}

class _CompleteJobScreenState extends ConsumerState<CompleteJobScreen> {
  final _scope = <String>{};
  final _text = TextEditingController();
  final _notes = TextEditingController();
  final _labour = TextEditingController();
  final _visit = TextEditingController(text: '0');
  final _parts = <_Part>[];
  final _before = <PickedPhoto>[];
  final _after = <PickedPhoto>[];
  int? _warranty;
  PaymentMethod _payment = PaymentMethod.cash;
  bool _busy = false;

  static const _commonScope = [
    'inspected',
    'part replaced',
    'leak sealed',
    'cleaned',
    'tested',
    'installed',
    'wiring fixed',
  ];

  @override
  void dispose() {
    _text.dispose();
    _notes.dispose();
    _labour.dispose();
    _visit.dispose();
    super.dispose();
  }

  int get _labourValue => int.tryParse(_labour.text.trim()) ?? 0;
  int get _visitValue => int.tryParse(_visit.text.trim()) ?? 0;
  int get _partsTotal => _parts.fold(0, (s, p) => s + p.qty * p.unitPrice);

  Future<void> _addPart() async {
    final products = ref.read(productsProvider).value ?? const <Product>[];
    final part = await showModalBottomSheet<_Part>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => _PartSheet(products: products),
    );
    if (part != null) setState(() => _parts.add(part));
  }

  Future<void> _submit(ProJob job) async {
    final l10n = context.l10n;
    if (_after.isEmpty) return showSnack(context, l10n.needAfterPhoto);
    if (_scope.isEmpty && _text.text.trim().length < 3) return showSnack(context, l10n.describeWorkDone);
    setState(() => _busy = true);
    final repo = ref.read(proRepositoryProvider);
    final result = await guarded(context, () async {
      final photos = [
        for (final p in _before) (kind: 'before', photo: p),
        for (final p in _after) (kind: 'after', photo: p),
      ];
      final paths = await repo.uploadRecordPhotos(job.id, photos);
      return repo.completeJob(
        bookingId: job.id,
        scopeChips: _scope.toList(),
        scopeText: _text.text,
        parts: _parts,
        labour: _labourValue,
        visit: _visitValue,
        warrantyDays: _warranty ?? job.defaultWarrantyDays,
        photos: [for (var i = 0; i < photos.length; i++) (kind: photos[i].kind, path: paths[i])],
        notes: _notes.text,
        payment: _payment,
      );
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (result == null) return;
    refreshPro(ref, jobId: job.id);
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.check_circle, color: FixitColors.primary, size: 48),
        title: Text(l10n.jobCompleted),
        content: Text(l10n.jobCompletedBody(result.invoiceNo, context.npr(result.total))),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.ok))],
      ),
    );
    if (!mounted) return;
    context.pop();
    final fresh = await ref.read(proJobProvider(job.id).future);
    if (fresh != null && mounted) await showRateCustomer(context, ref, fresh);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final job = ref.watch(proJobProvider(widget.bookingId)).value;
    if (job == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final minWarranty = job.defaultWarrantyDays;
    final warranty = _warranty ?? minWarranty;
    final subtotal = _labourValue + _visitValue + _partsTotal;
    final chips = {...job.quickChips, ..._commonScope};

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(
              title: l10n.completeJob,
              subtitle: '${job.ref} · ${localized(job.serviceName, job.serviceNameNe, context.lang)}',
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                children: [
                  SectionTitle(title: l10n.scopeOfWork),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final c in chips)
                        FilterChip(
                          label: Text(c),
                          selected: _scope.contains(c),
                          onSelected: (on) => setState(() => on ? _scope.add(c) : _scope.remove(c)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _text,
                    maxLines: 3,
                    decoration: InputDecoration(hintText: l10n.workDoneHint),
                  ),
                  const SizedBox(height: 18),
                  SectionTitle(title: l10n.partsUsed, action: l10n.addPart, onAction: _addPart),
                  if (_parts.isEmpty)
                    Text(l10n.noPartsUsed, style: theme.textTheme.bodySmall)
                  else
                    FixitCard(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          for (var i = 0; i < _parts.length; i++)
                            ListTile(
                              title: Text(_parts[i].name),
                              subtitle: Text('${context.digits(_parts[i].qty)} × ${context.npr(_parts[i].unitPrice)}'),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    context.npr(_parts[i].qty * _parts[i].unitPrice),
                                    style: const TextStyle(fontWeight: FontWeight.w700),
                                  ),
                                  IconButton(
                                    tooltip: l10n.remove,
                                    onPressed: () => setState(() => _parts.removeAt(i)),
                                    icon: const Icon(Icons.delete_outline),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: LabeledField(
                          label: l10n.labourCharge,
                          child: TextField(
                            key: const ValueKey('labour'),
                            controller: _labour,
                            keyboardType: TextInputType.number,
                            onChanged: (_) => setState(() {}),
                            decoration: const InputDecoration(prefixText: 'रु '),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: LabeledField(
                          label: l10n.visitCharge,
                          child: TextField(
                            controller: _visit,
                            keyboardType: TextInputType.number,
                            onChanged: (_) => setState(() {}),
                            decoration: const InputDecoration(prefixText: 'रु '),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  FixitCard(
                    color: FixitPalette.of(context).panel,
                    child: Column(
                      children: [
                        SummaryRow(label: l10n.labour, value: context.npr(_labourValue)),
                        SummaryRow(label: l10n.visitCharge, value: context.npr(_visitValue)),
                        SummaryRow(label: l10n.parts, value: context.npr(_partsTotal)),
                        const Divider(height: 14),
                        SummaryRow(
                          label: job.isWarrantyRevisit ? l10n.freeUnderWarranty : l10n.total,
                          value: context.npr(job.isWarrantyRevisit ? 0 : subtotal),
                          bold: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  SectionTitle(title: l10n.photosBefore),
                  const SizedBox(height: 6),
                  PhotoStrip(
                    photos: _before,
                    max: 3,
                    onAdd: () async {
                      final p = await PhotoPicker.pick(context, max: 3 - _before.length);
                      setState(() => _before.addAll(p));
                    },
                    onRemove: (i) => setState(() => _before.removeAt(i)),
                  ),
                  const SizedBox(height: 12),
                  SectionTitle(title: l10n.photosAfter, subtitle: l10n.photosAfterRequired),
                  const SizedBox(height: 6),
                  PhotoStrip(
                    photos: _after,
                    max: 3,
                    onAdd: () async {
                      final p = await PhotoPicker.pick(context, max: 3 - _after.length);
                      setState(() => _after.addAll(p));
                    },
                    onRemove: (i) => setState(() => _after.removeAt(i)),
                  ),
                  const SizedBox(height: 18),
                  FixitCard(
                    child: Row(
                      children: [
                        const Icon(Icons.shield_outlined, color: FixitColors.primary),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.warrantyPeriod,
                                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              Text(l10n.warrantyMin(minWarranty), style: theme.textTheme.bodySmall),
                            ],
                          ),
                        ),
                        QtyStepper(
                          value: warranty,
                          min: minWarranty,
                          max: 365,
                          onChanged: (v) => setState(() => _warranty = v),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 4, left: 4),
                    child: Text(l10n.warrantyDaysValue(warranty), style: theme.textTheme.bodySmall),
                  ),
                  const SizedBox(height: 18),
                  SectionTitle(title: l10n.paymentReceived),
                  const SizedBox(height: 6),
                  PaymentMethodPicker(value: _payment, onChanged: (m) => setState(() => _payment = m)),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _notes,
                    maxLines: 2,
                    decoration: InputDecoration(hintText: l10n.notesForCustomer),
                  ),
                ],
              ),
            ),
            BottomDock(
              child: ActionButton(
                label: l10n.submitCompletion,
                busy: _busy,
                onPressed: _labour.text.trim().isEmpty && !job.isWarrantyRevisit ? null : () => _submit(job),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pick a part from the store catalogue or type one in.
class _PartSheet extends StatefulWidget {
  const _PartSheet({required this.products});
  final List<Product> products;

  @override
  State<_PartSheet> createState() => _PartSheetState();
}

class _PartSheetState extends State<_PartSheet> {
  final _name = TextEditingController();
  final _price = TextEditingController();
  int _qty = 1;
  String? _productId;

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final valid = _name.text.trim().isNotEmpty && int.tryParse(_price.text.trim()) != null;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, MediaQuery.viewInsetsOf(context).bottom + 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.addPart, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          if (widget.products.isNotEmpty)
            DropdownButtonFormField<String?>(
              initialValue: _productId,
              isExpanded: true,
              decoration: InputDecoration(labelText: l10n.fromCatalogue),
              items: [
                DropdownMenuItem(value: null, child: Text(l10n.otherPart)),
                for (final p in widget.products)
                  DropdownMenuItem(
                    value: p.id,
                    child: Text('${p.name} · ${context.npr(p.price)}', overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (id) => setState(() {
                _productId = id;
                final p = widget.products.where((x) => x.id == id).firstOrNull;
                if (p != null) {
                  _name.text = p.name;
                  _price.text = '${p.price}';
                }
              }),
            ),
          const SizedBox(height: 10),
          TextField(
            controller: _name,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(labelText: l10n.partName),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _price,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(labelText: l10n.unitPrice, prefixText: 'रु '),
                ),
              ),
              const SizedBox(width: 10),
              QtyStepper(value: _qty, onChanged: (v) => setState(() => _qty = v)),
            ],
          ),
          const SizedBox(height: 14),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            onPressed: valid
                ? () => Navigator.pop(context, (
                    name: _name.text.trim(),
                    qty: _qty,
                    unitPrice: int.parse(_price.text.trim()),
                    productId: _productId,
                  ))
                : null,
            child: Text(l10n.addPart),
          ),
        ],
      ),
    );
  }
}

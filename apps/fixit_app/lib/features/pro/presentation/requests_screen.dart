import 'dart:async';

import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../common/fixit_ui.dart';
import '../../../common/format.dart';
import '../../../common/widgets.dart';
import '../../../router/app_stage.dart';
import '../../store/mock_payment.dart';
import '../pro_common.dart';

enum _Tab { fresh, accepted, rejected, completed }

/// Customer Requests (Figma): New · Accepted · Rejected · Completed.
/// Fixit Team members get "Assigned" and "Completed" (no offers to answer).
class RequestsScreen extends ConsumerStatefulWidget {
  const RequestsScreen({super.key});

  @override
  ConsumerState<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends ConsumerState<RequestsScreen> {
  _Tab? _tab;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final now = DateTime.now();
    final dash = ref.watch(proDashboardProvider).value;
    final team = dash?.isFixitTeam ?? false;
    final requests = ref.watch(proRequestsProvider);
    final jobs = ref.watch(proJobsProvider);

    final fresh = (requests.value ?? const <ProJob>[]).where((j) => j.isOpenRequest(now)).toList();
    final rejected = (requests.value ?? const <ProJob>[])
        .where((j) => j.offerStatus == OfferStatus.rejected || j.offerStatus == OfferStatus.expired)
        .toList();
    final accepted = (jobs.value ?? const <ProJob>[]).where((j) => j.isLive).toList()
      ..sort((a, b) => a.scheduledStart.compareTo(b.scheduledStart));
    final completed = (jobs.value ?? const <ProJob>[]).where((j) => j.isDone).toList()
      ..sort((a, b) => b.scheduledStart.compareTo(a.scheduledStart));

    final tabs = team
        ? [(_Tab.accepted, l10n.tabAssigned, accepted.length), (_Tab.completed, l10n.tabCompleted, completed.length)]
        : [
            (_Tab.fresh, l10n.tabNew, fresh.length),
            (_Tab.accepted, l10n.tabAccepted, accepted.length),
            (_Tab.rejected, l10n.tabRejected, rejected.length),
            (_Tab.completed, l10n.tabCompleted, completed.length),
          ];
    final tab = _tab ?? (team || fresh.isEmpty ? _Tab.accepted : _Tab.fresh);
    final list = switch (tab) {
      _Tab.fresh => fresh,
      _Tab.accepted => accepted,
      _Tab.rejected => rejected,
      _Tab.completed => completed,
    };
    final loading = requests.isLoading && requests.value == null || jobs.isLoading && jobs.value == null;
    final error = requests.error ?? jobs.error;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            refreshPro(ref);
            await ref.read(proRequestsProvider.future);
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              const ProHeader(),
              const SizedBox(height: 16),
              Semantics(
                header: true,
                child: Text(
                  team ? l10n.assignedJobs : l10n.customerRequests,
                  style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                team ? l10n.assignedJobsBody : l10n.customerRequestsBody,
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: FixitPalette.of(context).tint,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    for (final (t, label, count) in tabs)
                      Expanded(
                        child: Semantics(
                          selected: t == tab,
                          button: true,
                          child: Material(
                            color: t == tab ? FixitPalette.of(context).card : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(10),
                              onTap: () => setState(() => _tab = t),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
                                child: Text(
                                  count > 0 ? '$label ${context.digits(count)}' : label,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    fontWeight: t == tab ? FontWeight.w800 : FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (dash != null && !dash.approved)
                EmptyState(
                  icon: Icons.verified_user_outlined,
                  title: l10n.notApprovedYet,
                  body: l10n.notApprovedYetBody,
                  action: dash.canSubmit ? l10n.startVerification : null,
                  onAction: () => context.push(Routes.proVerify),
                )
              else if (error != null && list.isEmpty)
                ErrorRetry(error: error, onRetry: () => refreshPro(ref))
              else if (loading)
                const SkeletonList(count: 2, height: 220)
              else if (list.isEmpty)
                EmptyState(
                  icon: Icons.inbox_outlined,
                  title: switch (tab) {
                    _Tab.fresh => dash?.online == false ? l10n.offlineNoRequests : l10n.noNewRequests,
                    _Tab.accepted => l10n.noAcceptedJobs,
                    _Tab.rejected => l10n.noRejected,
                    _Tab.completed => l10n.noCompletedJobs,
                  },
                  body: tab == _Tab.fresh ? l10n.noNewRequestsBody : null,
                )
              else
                for (final j in list)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: switch (tab) {
                      _Tab.fresh => _RequestCard(job: j),
                      _Tab.accepted => _AcceptedCard(job: j),
                      _Tab.rejected => ProJobCard(
                        job: j,
                        status: StatusPill(
                          label: j.offerStatus == OfferStatus.expired
                              ? l10n.expiredTag
                              : l10n.rejectedBecause(rejectReasonLabel(context, j.offerReason)),
                          foreground: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      _Tab.completed => ProJobCard(job: j, status: proStatusPill(context, j.status)),
                    },
                  ),
              if (tab == _Tab.accepted && accepted.isNotEmpty)
                FixitCard(
                  color: FixitPalette.of(context).tint,
                  onTap: () => context.go(Routes.proJobs),
                  child: Row(
                    children: [
                      const Icon(Icons.event_note_outlined, color: FixitColors.primary),
                      const SizedBox(width: 10),
                      Expanded(child: Text(l10n.syncedWithSchedule, style: theme.textTheme.bodySmall)),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Expires in 12:34", ticking every second.
class OfferCountdown extends StatefulWidget {
  const OfferCountdown({super.key, required this.expiresAt});
  final DateTime expiresAt;

  @override
  State<OfferCountdown> createState() => _OfferCountdownState();
}

class _OfferCountdownState extends State<OfferCountdown> {
  late final Timer _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final left = widget.expiresAt.difference(DateTime.now());
    final l10n = context.l10n;
    if (left.isNegative) return StatusPill(label: l10n.expiredTag, foreground: FixitColors.error);
    final h = left.inHours;
    final m = left.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = left.inSeconds.remainder(60).toString().padLeft(2, '0');
    final text = h > 0 ? '$h:$m:$s' : '$m:$s';
    return StatusPill(
      label: l10n.expiresIn(context.digits(text)),
      icon: Icons.timer_outlined,
      foreground: left.inMinutes < 5 ? FixitColors.error : const Color(0xFF8A5300),
    );
  }
}

class _RequestCard extends ConsumerWidget {
  const _RequestCard({required this.job});
  final ProJob job;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return ProJobCard(
      job: job,
      highlight: job.urgent,
      status: OfferCountdown(expiresAt: job.offerExpiresAt!),
      footer: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: FixitColors.error,
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: () => showRejectSheet(context, ref, job),
              icon: const Icon(Icons.close),
              label: Text(l10n.reject),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: FixitColors.primary,
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: () => showAcceptSheet(context, ref, job),
              icon: const Icon(Icons.check),
              label: Text(l10n.accept),
            ),
          ),
        ],
      ),
    );
  }
}

class _AcceptedCard extends ConsumerWidget {
  const _AcceptedCard({required this.job});
  final ProJob job;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final next = job.nextStep;
    return ProJobCard(
      job: job,
      highlight: job.status != BookingStatus.accepted,
      status: proStatusPill(context, job.status),
      footer: Row(
        children: [
          if (job.customerPhone != null) ...[
            IconButton.outlined(
              tooltip: l10n.callCustomer,
              onPressed: () => launchUrl(Uri(scheme: 'tel', path: job.customerPhone)),
              icon: const Icon(Icons.call_outlined),
            ),
            const SizedBox(width: 6),
          ],
          if (job.conversationId != null) ...[
            Badge(
              isLabelVisible: job.unread > 0,
              label: Text('${job.unread}'),
              child: IconButton.outlined(
                tooltip: l10n.chatWith(job.customer.firstName),
                onPressed: () => context.push(Routes.proChat(job.id)),
                icon: const Icon(Icons.chat_bubble_outline),
              ),
            ),
            const SizedBox(width: 6),
          ],
          Expanded(
            child: FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              onPressed: () => context.push(Routes.proJob(job.id)),
              icon: Icon(next == BookingStatus.onTheWay ? Icons.navigation_outlined : Icons.arrow_forward, size: 18),
              label: Text(
                next == null ? l10n.viewDetails : nextStepLabel(context, next),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------------------- reject -----

Future<void> showRejectSheet(BuildContext context, WidgetRef ref, ProJob job) async {
  final l10n = context.l10n;
  var reason = RejectReason.busy;
  final picked = await showModalBottomSheet<RejectReason>(
    context: context,
    useRootNavigator: true,
    showDragHandle: true,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.whyReject,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(l10n.whyRejectBody, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 8),
              for (final r in RejectReason.values)
                RadioListTile<RejectReason>(
                  contentPadding: EdgeInsets.zero,
                  value: r,
                  // ignore: deprecated_member_use
                  groupValue: reason,
                  // ignore: deprecated_member_use
                  onChanged: (v) => setState(() => reason = v!),
                  title: Text(rejectReasonLabel(context, r.code)),
                ),
              const SizedBox(height: 8),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: FixitColors.error,
                  minimumSize: const Size.fromHeight(52),
                ),
                onPressed: () => Navigator.pop(context, reason),
                child: Text(l10n.rejectRequest),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  if (picked == null || !context.mounted) return;
  final ok = await guarded(context, () async {
    await ref.read(proRepositoryProvider).respondToOffer(job.offerId!, accept: false, reason: picked);
    return true;
  });
  if (ok == true && context.mounted) {
    refreshPro(ref, jobId: job.id);
    showSnack(context, l10n.requestRejected);
  }
}

// --------------------------------------------------------------- accept -----

/// Figma "Confirm Booking Acceptance": schedule check, request, pricing,
/// payment terms and a commitment before the slot is locked.
Future<void> showAcceptSheet(BuildContext context, WidgetRef ref, ProJob job) async {
  final accepted = await showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => _AcceptSheet(job: job),
  );
  if (accepted == true && context.mounted) {
    refreshPro(ref, jobId: job.id);
    context.push(Routes.proAccepted(job.id));
  }
}

class _AcceptSheet extends ConsumerStatefulWidget {
  const _AcceptSheet({required this.job});
  final ProJob job;

  @override
  ConsumerState<_AcceptSheet> createState() => _AcceptSheetState();
}

class _AcceptSheetState extends ConsumerState<_AcceptSheet> {
  bool _commit = false;
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final j = widget.job;
    final commission = ref.watch(proDashboardProvider).value?.commissionPercent ?? 15;
    final live = (ref.watch(proJobsProvider).value ?? const <ProJob>[]).where((x) => x.isLive);
    final clash = live
        .where((x) => x.scheduledStart.isBefore(j.scheduledEnd) && x.scheduledEnd.isAfter(j.scheduledStart))
        .firstOrNull;

    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.88,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [
                  Text(
                    l10n.confirmAcceptance,
                    style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  Text(l10n.confirmAcceptanceBody, style: theme.textTheme.bodySmall),
                  const SizedBox(height: 14),
                  FixitCard(
                    color: clash == null
                        ? FixitColors.mint.withValues(alpha: 0.2)
                        : FixitColors.error.withValues(alpha: 0.12),
                    borderColor: clash == null ? FixitColors.primary.withValues(alpha: 0.4) : FixitColors.error,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          clash == null ? Icons.check_circle : Icons.warning_amber_rounded,
                          color: clash == null ? FixitColors.primary : FixitColors.error,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            clash == null
                                ? l10n.scheduleVerified(context.time(j.scheduledStart), context.time(j.scheduledEnd))
                                : l10n.scheduleClash(clash.ref),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  FixitCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${l10n.serviceRequest.toUpperCase()} · ${localized(j.categoryName, j.categoryNameNe, context.lang)}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          localized(j.serviceName, j.serviceNameNe, context.lang),
                          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(j.customer.firstName),
                        const SizedBox(height: 10),
                        SummaryRow(
                          label: l10n.scheduledAppointment,
                          value: context.window(j.scheduledStart, j.scheduledEnd),
                        ),
                        SummaryRow(label: l10n.bsLabel(''), value: context.bs(j.scheduledStart)),
                        SummaryRow(
                          label: l10n.serviceLocation,
                          value: [
                            localized(j.areaName, j.areaNameNe, context.lang),
                            if (j.distanceKm != null) l10n.kmAway(context.digits(j.distanceKm!.toStringAsFixed(1))),
                          ].join(' · '),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  FixitCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.pricingSummary,
                          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 6),
                        if (j.fixitTeam)
                          Text(l10n.salariedBody)
                        else ...[
                          SummaryRow(
                            label: l10n.customerEstimate,
                            value: context.nprRange(j.estimatedMin, j.estimatedMax),
                          ),
                          SummaryRow(label: l10n.fixitCommission(commission.round()), value: '−${commission.round()}%'),
                          const Divider(height: 14),
                          SummaryRow(
                            label: l10n.yourPayout,
                            value: context.nprRange(j.payoutMin, j.payoutMax),
                            bold: true,
                          ),
                          Text(l10n.payoutNote, style: theme.textTheme.bodySmall),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  FixitCard(
                    color: FixitPalette.of(context).panel,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.paymentTerms,
                          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 6),
                        SummaryRow(label: l10n.customerPays, value: paymentLabel(context, j.payment)),
                        SummaryRow(label: l10n.depositRequired, value: l10n.noneRequired),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  CheckboxListTile(
                    value: _commit,
                    onChanged: (v) => setState(() => _commit = v ?? false),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.commitArrive),
                  ),
                ],
              ),
            ),
            BottomDock(
              child: Column(
                children: [
                  ActionButton(
                    label: l10n.confirmAccept,
                    busy: _busy,
                    arrow: false,
                    onPressed: !_commit || clash != null
                        ? null
                        : () async {
                            setState(() => _busy = true);
                            final ok = await guarded(context, () async {
                              await ref.read(proRepositoryProvider).respondToOffer(j.offerId!, accept: true);
                              return true;
                            });
                            if (!context.mounted) return;
                            setState(() => _busy = false);
                            if (ok == true) Navigator.pop(context, true);
                          },
                  ),
                  TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.goBack)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Figma "Appointment Confirmed!": the plan for the day and the exact
/// address, now that the job is the pro's.
class AcceptedScreen extends ConsumerWidget {
  const AcceptedScreen({super.key, required this.bookingId});
  final String bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final job = ref.watch(proJobProvider(bookingId)).value;
    final steps = [
      (Icons.check_circle, l10n.stepAcceptedPro, l10n.stepAcceptedProBody),
      (Icons.navigation_outlined, l10n.stepTravel, l10n.stepTravelBody),
      (Icons.build_outlined, l10n.stepRepair, l10n.stepRepairBody),
      (Icons.receipt_long_outlined, l10n.stepRecord, l10n.stepRecordBody),
    ];
    return Scaffold(
      body: FixitBackdrop(
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 40, 20, 20),
                  children: [
                    Center(
                      child: Container(
                        width: 88,
                        height: 88,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: FixitColors.mint.withValues(alpha: 0.5),
                        ),
                        child: const Icon(Icons.event_available, size: 48, color: FixitColors.primary),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      l10n.appointmentConfirmed,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    if (job != null)
                      Text(
                        l10n.addedToSchedule(context.window(job.scheduledStart, job.scheduledEnd)),
                        textAlign: TextAlign.center,
                      ),
                    const SizedBox(height: 20),
                    for (var i = 0; i < steps.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(steps[i].$1, color: i == 0 ? FixitColors.primary : theme.colorScheme.onSurfaceVariant),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    steps[i].$2,
                                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  Text(steps[i].$3, style: theme.textTheme.bodySmall),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (job?.address != null)
                      FixitCard(
                        child: Row(
                          children: [
                            const IconTile(icon: Icons.place_outlined),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    job!.customer.fullName,
                                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  Text(
                                    '${job.address!.wardTole}, ${localized(job.areaName, job.areaNameNe, context.lang)}',
                                  ),
                                  Text(job.address!.landmark, style: theme.textTheme.bodySmall),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              BottomDock(
                child: Column(
                  children: [
                    ActionButton(
                      label: l10n.viewJob,
                      onPressed: () => context.pushReplacement(Routes.proJob(bookingId)),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(onPressed: () => context.go(Routes.pro), child: Text(l10n.backToDashboard)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

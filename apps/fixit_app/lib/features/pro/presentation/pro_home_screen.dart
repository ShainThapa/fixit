import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/offers.dart';
import '../../../common/fixit_ui.dart';
import '../../../common/format.dart';
import '../../../common/widgets.dart';
import '../../../router/app_stage.dart';
import '../pro_common.dart';

/// Pro dashboard: verification, online switch, today's numbers, next job,
/// quick actions and today's schedule.
class ProHomeScreen extends ConsumerWidget {
  const ProHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final dash = ref.watch(proDashboardProvider);
    final jobs = ref.watch(proJobsProvider).value ?? const <ProJob>[];
    final now = DateTime.now();
    final live = jobs.where((j) => j.isLive).toList()..sort((a, b) => a.scheduledStart.compareTo(b.scheduledStart));
    final next = live.firstOrNull;
    final today = live.where((j) => DateUtils.isSameDay(j.scheduledStart, now)).toList();

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            refreshPro(ref);
            await ref.read(proDashboardProvider.future);
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              const ProHeader(),
              const SizedBox(height: 16),
              switch (dash) {
                AsyncData(:final value) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (!value.approved) ...[_VerificationCard(dash: value), const SizedBox(height: 12)],
                    if (value.approved && !value.isFixitTeam) ...[
                      _OnlineCard(online: value.online),
                      const SizedBox(height: 12),
                    ],
                    _StatsGrid(dash: value),
                    if (value.approved && !value.isFixitTeam) ...[
                      const SizedBox(height: 12),
                      ProBonusCard(jobsCompleted: value.jobsCompleted),
                    ],
                  ],
                ),
                AsyncError(:final error) => ErrorRetry(
                  error: error,
                  onRetry: () => ref.invalidate(proDashboardProvider),
                ),
                _ => const SkeletonList(count: 2, height: 120),
              },
              if (next != null) ...[
                const SizedBox(height: 20),
                SectionTitle(title: l10n.nextJob),
                const SizedBox(height: 8),
                ProJobCard(
                  job: next,
                  highlight: true,
                  status: proStatusPill(context, next.status),
                  footer: next.nextStep == null
                      ? null
                      : ActionButton(
                          label: nextStepLabel(context, next.nextStep!),
                          onPressed: () => context.push(Routes.proJob(next.id)),
                        ),
                ),
              ],
              const SizedBox(height: 20),
              SectionTitle(title: l10n.quickActions),
              const SizedBox(height: 8),
              _QuickActions(dash: dash.value),
              const SizedBox(height: 20),
              SectionTitle(title: l10n.todaySchedule, action: l10n.seeAll, onAction: () => context.go(Routes.proJobs)),
              const SizedBox(height: 8),
              if (today.isEmpty)
                FixitCard(
                  color: FixitPalette.of(context).panel,
                  child: Row(
                    children: [
                      const Icon(Icons.event_available_outlined),
                      const SizedBox(width: 10),
                      Expanded(child: Text(l10n.noJobsToday)),
                    ],
                  ),
                )
              else
                for (final j in today)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: FixitCard(
                      onTap: () => context.push(Routes.proJob(j.id)),
                      child: Row(
                        children: [
                          Column(
                            children: [
                              Text(
                                context.time(j.scheduledStart),
                                style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              Text(context.time(j.scheduledEnd), style: theme.textTheme.labelSmall),
                            ],
                          ),
                          const SizedBox(width: 12),
                          Container(width: 3, height: 40, color: FixitColors.primary),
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
                                  '${j.customer.firstName} · ${jobPlace(context, j)}',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          proStatusPill(context, j.status),
                        ],
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VerificationCard extends StatelessWidget {
  const _VerificationCard({required this.dash});
  final ProDashboard dash;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final status = dash.verification;
    final (icon, color) = switch (status) {
      VerificationStatus.rejected => (Icons.cancel_outlined, FixitColors.error),
      VerificationStatus.needsInfo => (Icons.info_outline, const Color(0xFF8A5300)),
      VerificationStatus.pending => (Icons.hourglass_top, const Color(0xFF3B5BA9)),
      _ => (Icons.assignment_ind_outlined, FixitColors.primary),
    };
    return FixitCard(
      color: color.withValues(alpha: 0.06),
      borderColor: color.withValues(alpha: 0.35),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.verificationTitle,
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              StatusPill(label: _statusShort(context, status), foreground: color),
            ],
          ),
          const SizedBox(height: 8),
          Text(status.label(l10n)),
          if ((dash.verificationNote ?? '').isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(l10n.adminNote(dash.verificationNote!), style: theme.textTheme.bodySmall),
          ],
          if (dash.canSubmit) ...[
            const SizedBox(height: 12),
            ActionButton(
              label: status == VerificationStatus.draft ? l10n.startVerification : l10n.updateAndResubmit,
              onPressed: () => context.push(Routes.proVerify),
            ),
          ],
          if (status == VerificationStatus.pending) ...[
            const SizedBox(height: 8),
            Text(l10n.pendingMeanwhile, style: theme.textTheme.bodySmall),
          ],
        ],
      ),
    );
  }

  static String _statusShort(BuildContext context, VerificationStatus s) => switch (s) {
    VerificationStatus.draft => context.l10n.verifyDraftShort,
    VerificationStatus.pending => context.l10n.verifyPendingShort,
    VerificationStatus.approved => context.l10n.verifyApprovedShort,
    VerificationStatus.needsInfo => context.l10n.verifyNeedsInfoShort,
    VerificationStatus.rejected => context.l10n.verifyRejectedShort,
  };
}

class _OnlineCard extends ConsumerWidget {
  const _OnlineCard({required this.online});
  final bool online;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: online
            ? const LinearGradient(colors: [Color(0xFF0B7A55), Color(0xFF006C49)])
            : const LinearGradient(colors: [Color(0xFF44474C), Color(0xFF2B2E33)]),
      ),
      child: SwitchListTile(
        value: online,
        onChanged: (v) async {
          await guarded(context, () => ref.read(proRepositoryProvider).setOnline(v));
          ref.invalidate(proDashboardProvider);
        },
        activeThumbColor: FixitColors.mint,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        title: Text(
          online ? l10n.youAreOnline : l10n.youAreOffline,
          style: theme.textTheme.titleMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          online ? l10n.onlineBody : l10n.offlineBody,
          style: theme.textTheme.bodySmall?.copyWith(color: Colors.white70),
        ),
      ),
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.dash});
  final ProDashboard dash;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tiles = [
      (Icons.today_outlined, context.digits(dash.todayJobs), l10n.todaysJobs),
      if (dash.isFixitTeam)
        (Icons.task_alt, context.digits(dash.monthJobs), l10n.jobsThisMonth)
      else
        (Icons.mark_email_unread_outlined, context.digits(dash.newRequests), l10n.newRequests),
      if (dash.isFixitTeam)
        (Icons.timer_outlined, context.digits(dash.monthHours.toStringAsFixed(1)), l10n.hoursThisMonth)
      else
        (Icons.account_balance_wallet_outlined, context.npr(dash.weekNet), l10n.thisWeekNet),
      (Icons.star_rounded, context.digits(dash.ratingAvg.toStringAsFixed(1)), l10n.ratingCountLabel(dash.ratingCount)),
      if (!dash.isFixitTeam)
        (Icons.thumb_up_alt_outlined, '${context.digits(dash.acceptanceRate.round())}%', l10n.acceptanceRate),
      (Icons.shield_outlined, context.digits(dash.openClaims), l10n.openClaims),
    ];
    return LayoutBuilder(
      builder: (context, c) {
        final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);
        final columns = (c.maxWidth / (150 * scale)).floor().clamp(1, 3);
        final w = (c.maxWidth - 10 * (columns - 1)) / columns;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final t in tiles)
              SizedBox(
                width: w,
                child: FixitCard(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(t.$1, size: 20, color: Theme.of(context).colorScheme.primary),
                      const SizedBox(height: 6),
                      Text(t.$2, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                      Text(t.$3, style: Theme.of(context).textTheme.labelSmall),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({required this.dash});
  final ProDashboard? dash;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final team = dash?.isFixitTeam ?? false;
    final actions = [
      (Icons.event_available_outlined, team ? l10n.myShifts : l10n.availability, Routes.proAvailability),
      (Icons.shield_outlined, l10n.warrantyClaimsShort, Routes.proClaims),
      (Icons.badge_outlined, l10n.myProProfile, Routes.proSetup),
      (Icons.support_agent, l10n.helpSupport, Routes.help),
    ];
    return Row(
      children: [
        for (final a in actions)
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => context.push(a.$3),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  children: [
                    IconTile(icon: a.$1),
                    const SizedBox(height: 6),
                    Text(a.$2, textAlign: TextAlign.center, maxLines: 2, style: Theme.of(context).textTheme.labelSmall),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

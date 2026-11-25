import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/format.dart';
import '../../../common/widgets.dart';
import '../../../router/app_stage.dart';
import '../../store/mock_payment.dart';
import '../pro_common.dart';

enum _Period { today, week, month }

// ------------------------------------------------------------- earnings -----

/// Earnings & Warranty Desk (Figma): Today / This week / This month, daily
/// bars, latest invoice, per-job gross / commission / net, payouts.
/// Fixit Team members are salaried, so they see a work log instead.
class EarningsScreen extends ConsumerStatefulWidget {
  const EarningsScreen({super.key});

  @override
  ConsumerState<EarningsScreen> createState() => _EarningsScreenState();
}

class _EarningsScreenState extends ConsumerState<EarningsScreen> {
  _Period _period = _Period.week;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final dash = ref.watch(proDashboardProvider).value;
    final team = dash?.isFixitTeam ?? false;
    final earnings = ref.watch(proEarningsProvider);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final from = switch (_period) {
      _Period.today => today,
      _Period.week => today.subtract(const Duration(days: 6)),
      _Period.month => DateTime(now.year, now.month),
    };

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(proEarningsProvider);
            await ref.read(proEarningsProvider.future);
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              Text(
                l10n.ledgerOverline.toUpperCase(),
                style: theme.textTheme.labelSmall?.copyWith(
                  letterSpacing: 0.8,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              Text(
                team ? l10n.workLog : l10n.earningsDesk,
                style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              SegmentedButton<_Period>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(value: _Period.today, label: Text(l10n.today)),
                  ButtonSegment(value: _Period.week, label: Text(l10n.thisWeek)),
                  ButtonSegment(value: _Period.month, label: Text(l10n.thisMonth)),
                ],
                selected: {_period},
                onSelectionChanged: (s) => setState(() => _period = s.first),
              ),
              const SizedBox(height: 14),
              switch (earnings) {
                AsyncData(:final value) => _Body(
                  summary: value,
                  from: from,
                  to: now.add(const Duration(minutes: 1)),
                  team: team,
                ),
                AsyncError(:final error) => ErrorRetry(
                  error: error,
                  onRetry: () => ref.invalidate(proEarningsProvider),
                ),
                _ => const SkeletonList(count: 3, height: 140),
              },
            ],
          ),
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.summary, required this.from, required this.to, required this.team});
  final EarningsSummary summary;
  final DateTime from;
  final DateTime to;
  final bool team;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final jobs = summary.between(from, to);
    final gross = EarningsSummary.grossOf(jobs);
    final net = EarningsSummary.netOf(jobs);
    final commission = EarningsSummary.commissionOf(jobs);
    final days = summary.lastSevenDays(DateTime.now());
    final maxDay = days
        .map((d) => team ? summary.between(d.day, d.day.add(const Duration(days: 1))).length : d.net)
        .fold(0, (a, b) => a > b ? a : b);
    final latest = summary.jobs.firstOrNull;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FixitCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                (team ? l10n.jobsDoneLabel : l10n.grossRevenue).toUpperCase(),
                style: theme.textTheme.labelSmall?.copyWith(letterSpacing: 0.6),
              ),
              Text(
                team ? context.digits(jobs.length) : context.npr(gross),
                style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _MiniStat(
                      icon: Icons.task_alt,
                      label: l10n.completedJobs,
                      value: l10n.jobsCount(jobs.length),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: team
                        ? _MiniStat(icon: Icons.shield_outlined, label: l10n.warrantyBy, value: l10n.fixitTeamBadge)
                        : _MiniStat(
                            icon: Icons.account_balance_wallet_outlined,
                            label: l10n.pendingSettlement,
                            value: context.npr(summary.pendingSettlement()),
                          ),
                  ),
                ],
              ),
              if (!team) ...[
                const SizedBox(height: 10),
                SummaryRow(label: l10n.commission, value: '− ${context.npr(commission)}'),
                SummaryRow(
                  label: l10n.netEarnings,
                  value: context.npr(net),
                  bold: true,
                  valueColor: FixitColors.primary,
                ),
              ],
              const SizedBox(height: 14),
              Text(team ? l10n.jobsLast7Days : l10n.netLast7Days, style: theme.textTheme.labelMedium),
              const SizedBox(height: 8),
              SizedBox(
                height: 120,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final d in days)
                      () {
                        final v = team ? summary.between(d.day, d.day.add(const Duration(days: 1))).length : d.net;
                        final isToday = DateUtils.isSameDay(d.day, DateTime.now());
                        return Expanded(
                          child: Semantics(
                            label: '${context.shortDate(d.day)}: ${team ? l10n.jobsCount(v) : context.npr(v)}',
                            excludeSemantics: true,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Container(
                                  height: maxDay == 0 ? 4 : 4 + 80 * v / maxDay,
                                  margin: const EdgeInsets.symmetric(horizontal: 4),
                                  decoration: BoxDecoration(
                                    color: isToday ? FixitColors.primary : FixitPalette.of(context).tint,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  context.dayLabel(d.day).split(',').first.characters.take(3).toString(),
                                  style: theme.textTheme.labelSmall,
                                ),
                              ],
                            ),
                          ),
                        );
                      }(),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (latest != null) ...[
          const SizedBox(height: 14),
          FixitCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const IconTile(icon: Icons.receipt_long_outlined, size: 40),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.recentInvoice,
                            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          Text(latest.invoiceNo, style: theme.textTheme.bodySmall),
                        ],
                      ),
                    ),
                    StatusPill(label: l10n.paidVia(paymentLabel(context, latest.payment))),
                  ],
                ),
                const SizedBox(height: 10),
                SummaryRow(label: l10n.customerLabel, value: '${latest.customer} · ${latest.areaName}'),
                SummaryRow(label: l10n.labour, value: context.npr(latest.labour)),
                SummaryRow(label: l10n.parts, value: context.npr(latest.partsTotal)),
                SummaryRow(label: l10n.total, value: context.npr(latest.gross), bold: true),
                if (latest.warrantyExpiresAt != null) ...[
                  const Divider(height: 18),
                  Row(
                    children: [
                      const Icon(Icons.shield, color: FixitColors.primary, size: 18),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          l10n.warrantyUntil(latest.warrantyDays, context.longDate(latest.warrantyExpiresAt!)),
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
        const SizedBox(height: 14),
        SectionTitle(title: l10n.transactionHistory),
        const SizedBox(height: 6),
        if (jobs.isEmpty)
          Text(l10n.noEarningsPeriod)
        else
          FixitCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final j in jobs)
                  ListTile(
                    onTap: () => context.push(Routes.proJob(j.bookingId)),
                    leading: IconTile(icon: categoryIcon(j.categoryIcon), size: 40),
                    title: Text(localized(j.serviceName, j.serviceNameNe, context.lang)),
                    subtitle: Text(
                      team
                          ? '${context.shortDate(j.completedAt)} · ${j.customer}'
                          : '${context.shortDate(j.completedAt)} · ${l10n.grossCommission(context.npr(j.gross), context.npr(j.commission))}',
                    ),
                    trailing: Text(
                      team ? j.invoiceNo : '+${context.npr(j.net)}',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: FixitColors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        if (!team && summary.payouts.isNotEmpty) ...[
          const SizedBox(height: 14),
          SectionTitle(title: l10n.payouts),
          const SizedBox(height: 6),
          FixitCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final p in summary.payouts)
                  ListTile(
                    leading: Icon(p.paidAt == null ? Icons.schedule : Icons.check_circle, color: FixitColors.primary),
                    title: Text('${context.shortDate(p.periodStart)} – ${context.shortDate(p.periodEnd)}'),
                    subtitle: Text(p.paidAt == null ? l10n.payoutPending : l10n.paidOn(context.shortDate(p.paidAt!))),
                    trailing: Text(context.npr(p.net), style: const TextStyle(fontWeight: FontWeight.w800)),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.icon, required this.label, required this.value});
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(color: FixitPalette.of(context).panel, borderRadius: BorderRadius.circular(12)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: FixitColors.primary),
            const SizedBox(width: 4),
            Flexible(child: Text(label, style: Theme.of(context).textTheme.labelSmall)),
          ],
        ),
        const SizedBox(height: 4),
        Text(value, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
      ],
    ),
  );
}

// --------------------------------------------------------------- claims -----

/// Warranty claims received: accept and schedule a free revisit, or reject
/// with a reason (the claim then goes to Fixit staff).
class ProClaimsScreen extends ConsumerWidget {
  const ProClaimsScreen({super.key});

  Future<void> _accept(BuildContext context, WidgetRef ref, ProClaim c) async {
    final l10n = context.l10n;
    final now = DateTime.now();
    final initial = c.preferredStart != null && c.preferredStart!.isAfter(now)
        ? c.preferredStart!
        : now.add(const Duration(days: 1));
    final day = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: now,
      lastDate: c.warrantyExpiresAt.isAfter(now.add(const Duration(days: 14)))
          ? c.warrantyExpiresAt
          : now.add(const Duration(days: 14)),
      helpText: l10n.pickRevisit,
    );
    if (day == null || !context.mounted) return;
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(initial));
    if (time == null || !context.mounted) return;
    final at = DateTime(day.year, day.month, day.day, time.hour, time.minute);
    final id = await guarded(
      context,
      () => ref.read(proRepositoryProvider).respondToClaim(c.id, accept: true, revisit: at),
    );
    if (id != null && context.mounted) {
      refreshPro(ref);
      showSnack(context, l10n.revisitScheduled('${context.dayLabel(at)}, ${context.time(at)}'));
    }
  }

  Future<void> _reject(BuildContext context, WidgetRef ref, ProClaim c) async {
    final l10n = context.l10n;
    final text = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.rejectClaim),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.rejectClaimBody),
            const SizedBox(height: 10),
            TextField(
              controller: text,
              maxLines: 3,
              decoration: InputDecoration(hintText: l10n.rejectClaimHint),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: FixitColors.error),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.rejectClaim),
          ),
        ],
      ),
    );
    final reason = text.text;
    text.dispose();
    if (ok != true || !context.mounted) return;
    final done = await guarded(context, () async {
      await ref.read(proRepositoryProvider).respondToClaim(c.id, accept: false, reason: reason);
      return true;
    });
    if (done == true && context.mounted) {
      refreshPro(ref);
      showSnack(context, l10n.claimSentToFixit);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final claims = ref.watch(proClaimsProvider);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(title: l10n.warrantyClaimsTitle, subtitle: l10n.warrantyClaimsBody),
            Expanded(
              child: switch (claims) {
                AsyncData(:final value) when value.isEmpty => EmptyState(
                  icon: Icons.shield_outlined,
                  title: l10n.noClaims,
                ),
                AsyncData(:final value) => ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  children: [
                    for (final c in value)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: FixitCard(
                          borderColor: c.needsAnswer ? FixitPalette.of(context).warningBorder : null,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  IconTile(icon: categoryIcon(c.categoryIcon), size: 40),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          localized(c.serviceName, c.serviceNameNe, context.lang),
                                          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                                        ),
                                        Text(
                                          '${c.customer.firstName} · ${c.areaName} · ${c.invoiceNo}',
                                          style: theme.textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  StatusPill(
                                    label: _claimLabel(context, c.status),
                                    foreground: c.needsAnswer ? const Color(0xFF8A5300) : FixitColors.primary,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text('“${c.description}”', style: const TextStyle(fontStyle: FontStyle.italic)),
                              const SizedBox(height: 6),
                              Text(
                                l10n.originalWork(context.shortDate(c.completedAt), c.scopeText ?? '–'),
                                style: theme.textTheme.bodySmall,
                              ),
                              if (c.preferredStart != null)
                                Text(
                                  l10n.preferredRevisit(
                                    '${context.dayLabel(c.preferredStart!)}, ${context.time(c.preferredStart!)}',
                                  ),
                                  style: theme.textTheme.bodySmall,
                                ),
                              if (c.needsAnswer && c.respondBy != null)
                                Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: StatusPill(
                                    label: l10n.answerBy(
                                      '${context.dayLabel(c.respondBy!)}, ${context.time(c.respondBy!)}',
                                    ),
                                    icon: Icons.timer_outlined,
                                    foreground: const Color(0xFF8A5300),
                                  ),
                                ),
                              if ((c.rejectReason ?? '').isNotEmpty)
                                Text(l10n.yourReason(c.rejectReason!), style: theme.textTheme.bodySmall),
                              if (c.needsAnswer) ...[
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton(
                                        style: OutlinedButton.styleFrom(foregroundColor: FixitColors.error),
                                        onPressed: () => _reject(context, ref, c),
                                        child: Text(l10n.reject),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: FilledButton(
                                        style: FilledButton.styleFrom(backgroundColor: FixitColors.primary),
                                        onPressed: () => _accept(context, ref, c),
                                        child: Text(l10n.scheduleRevisit),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                              if (c.revisitBookingId != null)
                                TextButton(
                                  onPressed: () => context.push(Routes.proJob(c.revisitBookingId!)),
                                  child: Text(l10n.viewRevisit),
                                ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
                AsyncError(:final error) => ErrorRetry(error: error, onRetry: () => ref.invalidate(proClaimsProvider)),
                _ => const Padding(padding: EdgeInsets.all(16), child: SkeletonList()),
              },
            ),
          ],
        ),
      ),
    );
  }

  static String _claimLabel(BuildContext context, ClaimStatus s) => switch (s) {
    ClaimStatus.submitted => context.l10n.claimNeedsAnswer,
    ClaimStatus.accepted => context.l10n.claimAccepted,
    ClaimStatus.revisitScheduled => context.l10n.claimRevisitScheduled,
    ClaimStatus.resolved => context.l10n.claimResolved,
    ClaimStatus.rejected => context.l10n.claimRejected,
    ClaimStatus.escalated => context.l10n.claimEscalated,
  };
}

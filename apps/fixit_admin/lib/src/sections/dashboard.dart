import 'package:fl_chart/fl_chart.dart';
import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../admin_shell.dart';
import '../data/admin_api.dart';
import '../ui/kit.dart';

/// Executive dashboard (Figma screen 1): 4 priority metrics, the
/// action-required centre, charts, top areas and recent activity.
class DashboardSection extends ConsumerWidget {
  const DashboardSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncView<J>(
      value: ref.watch(dashboardProvider),
      onRetry: () => ref.invalidate(dashboardProvider),
      data: (d) => _Dashboard(d: d),
    );
  }
}

class _Dashboard extends ConsumerWidget {
  const _Dashboard({required this.d});
  final J d;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    void go(String s) => ref.read(selectedSectionProvider.notifier).select(s);
    final name = ref.watch(currentProfileProvider).value?.firstName ?? '';

    final kpis = [
      KpiCard(
        label: 'Total customers',
        value: NumberFormat.decimalPattern('en_IN').format(d.i('customers')),
        icon: Icons.people_outline,
        onTap: () => go('Customers'),
      ),
      KpiCard(
        label: 'Verified professionals',
        value: '${d.i('verified_pros')}',
        icon: Icons.verified_outlined,
        note: '${d.i('active_pros')} online now',
        onTap: () => go('Professionals'),
      ),
      KpiCard(
        label: 'Active bookings',
        value: '${d.i('active_bookings')}',
        icon: Icons.event_available_outlined,
        note: '${d.i('bookings_today')} today · ${d.i('bookings_week')} this week',
        color: const Color(0xFF3B5BA9),
        onTap: () => go('Bookings'),
      ),
      KpiCard(
        label: 'Pending verifications',
        value: '${d.i('pending_verifications')}',
        icon: Icons.fact_check_outlined,
        color: const Color(0xFF8A5300),
        onTap: () => go('Verification'),
      ),
    ];
    final small = [
      ('Completion rate', '${d.d('completion_rate')}%'),
      ('Cancellation rate', '${d.d('cancellation_rate')}%'),
      ('Average rating', d.d('avg_rating').toStringAsFixed(2)),
      ('GMV (30 days)', npr(d.i('gmv_30d'))),
      ('Open claims', '${d.i('open_claims')}'),
      ('Open disputes', '${d.i('open_disputes')}'),
      ('Fixit Team fallback', '${d.d('fallback_rate')}%'),
      ('Avg. time to dispatch', '${d.d('avg_dispatch_minutes')} min'),
    ];

    final actions = <(IconData, String, String, String, Color)>[
      for (final p in d.l('pending_pros'))
        (
          Icons.badge_outlined,
          'Professional KYC verification',
          '${p.s('name')} · waiting ${ago(p.t('since'))}',
          'Verification',
          const Color(0xFF3B5BA9),
        ),
      if (d.i('awaiting_dispatch') > 0)
        (
          Icons.support_agent,
          'Bookings waiting for Fixit Team',
          '${d.i('awaiting_dispatch')} need a member assigned',
          'Dispatch',
          const Color(0xFF8A5300),
        ),
      if (d.i('escalated_claims') > 0)
        (
          Icons.shield_outlined,
          'Escalated warranty claims',
          '${d.i('escalated_claims')} need a decision',
          'Claims & disputes',
          FixitColors.error,
        ),
      if (d.i('open_disputes') > 0)
        (
          Icons.gavel_outlined,
          'Open disputes',
          '${d.i('open_disputes')} reported problems',
          'Claims & disputes',
          FixitColors.error,
        ),
      for (final p in d.l('low_stock'))
        (
          Icons.inventory_2_outlined,
          p.s('name'),
          'Low stock: only ${p.i('stock')} left',
          'Store',
          const Color(0xFF8A5300),
        ),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader('Namaste, $name', 'Here is what is happening across the Kathmandu Valley today.'),
          _Grid(minWidth: 240, children: kpis),
          const SizedBox(height: 12),
          _Grid(
            minWidth: 170,
            children: [
              for (final (l, v) in small)
                Panel(
                  padding: 12,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l, style: theme.textTheme.labelSmall),
                      Text(v, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Panel(
            title: 'Action required',
            subtitle: 'High-priority items across the platform',
            trailing: Chipish(
              actions.isEmpty ? 'All clear' : '${actions.length} items',
              color: actions.isEmpty ? FixitColors.primary : FixitColors.error,
            ),
            child: actions.isEmpty
                ? const Text('Nothing needs your attention right now.')
                : Column(
                    children: [
                      for (final a in actions)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor: a.$5.withValues(alpha: 0.1),
                            child: Icon(a.$1, color: a.$5),
                          ),
                          title: Text(a.$2, style: const TextStyle(fontWeight: FontWeight.w700)),
                          subtitle: Text(a.$3),
                          trailing: OutlinedButton(onPressed: () => go(a.$4), child: const Text('Review')),
                        ),
                    ],
                  ),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, c) {
              final left = Column(
                children: [
                  Panel(
                    title: 'Bookings, last 14 days',
                    child: SizedBox(height: 220, child: _BookingsLine(days: d.l('per_day'))),
                  ),
                  const SizedBox(height: 16),
                  Panel(
                    title: 'Service category volume',
                    child: SizedBox(height: 240, child: _CategoryBars(cats: d.l('by_category'))),
                  ),
                ],
              );
              final right = Column(
                children: [
                  Panel(
                    title: 'Top areas',
                    subtitle: 'A high Fixit Team share shows where to recruit',
                    child: Column(
                      children: [
                        for (final a in d.l('top_areas'))
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                Expanded(child: Text('${a.s('name')} · ${titleCase(a.s('district'))}')),
                                Text('${a.i('bookings')} bookings'),
                                const SizedBox(width: 8),
                                Chipish(
                                  '${a.i('bookings') == 0 ? 0 : (100 * a.i('fixit_team') / a.i('bookings')).round()}% team',
                                  color: a.i('fixit_team') * 2 > a.i('bookings')
                                      ? FixitColors.error
                                      : FixitColors.primary,
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Panel(
                    title: 'Fallback reasons',
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final e in d.o('fallback_reasons').m.entries)
                          Chipish('${titleCase(e.key)}: ${e.value}', color: const Color(0xFF8A5300)),
                        if (d.o('fallback_reasons').m.isEmpty) const Text('No Fixit Team fallbacks yet'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Panel(
                    title: 'Recent activity',
                    child: Column(
                      children: [
                        for (final a in d.l('activity').take(12))
                          ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(switch (a.s('kind')) {
                              'record' => Icons.receipt_long_outlined,
                              'audit' => Icons.admin_panel_settings_outlined,
                              _ => Icons.event_note_outlined,
                            }, color: FixitColors.primary),
                            title: Text(titleCase(a.s('title'))),
                            subtitle: Text('${a.s('subtitle')} · ${ago(a.t('at'))}'),
                          ),
                      ],
                    ),
                  ),
                ],
              );
              if (c.maxWidth < 1000) return Column(children: [left, const SizedBox(height: 16), right]);
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 7, child: left),
                  const SizedBox(width: 16),
                  Expanded(flex: 5, child: right),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _Grid extends StatelessWidget {
  const _Grid({required this.minWidth, required this.children});
  final double minWidth;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final cols = (c.maxWidth / minWidth).floor().clamp(1, children.length);
      final w = (c.maxWidth - 12 * (cols - 1)) / cols;
      return Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [for (final ch in children) SizedBox(width: w, child: ch)],
      );
    },
  );
}

class _BookingsLine extends StatelessWidget {
  const _BookingsLine({required this.days});
  final List<J> days;

  @override
  Widget build(BuildContext context) {
    final spots = [for (var i = 0; i < days.length; i++) FlSpot(i.toDouble(), days[i].d('bookings'))];
    final maxY = spots.fold<double>(1, (m, s) => s.y > m ? s.y : m);
    return LineChart(
      LineChartData(
        minY: 0,
        maxY: maxY + 1,
        gridData: const FlGridData(drawVerticalLine: false),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(),
          rightTitles: const AxisTitles(),
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 28, interval: 1)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 2,
              getTitlesWidget: (v, _) {
                final i = v.toInt();
                if (i < 0 || i >= days.length) return const SizedBox.shrink();
                return Text(
                  DateFormat('d MMM').format(DateTime.parse(days[i].s('day'))),
                  style: const TextStyle(fontSize: 10),
                );
              },
            ),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: FixitColors.primary,
            barWidth: 3,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(show: true, color: FixitColors.primary.withValues(alpha: 0.12)),
          ),
        ],
      ),
    );
  }
}

class _CategoryBars extends StatelessWidget {
  const _CategoryBars({required this.cats});
  final List<J> cats;

  @override
  Widget build(BuildContext context) {
    final maxY = cats.fold<double>(1, (m, c) => c.d('bookings') > m ? c.d('bookings') : m);
    return BarChart(
      BarChartData(
        maxY: maxY + 1,
        gridData: const FlGridData(drawVerticalLine: false),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(),
          rightTitles: const AxisTitles(),
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 28, interval: 1)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 32,
              getTitlesWidget: (v, _) {
                final i = v.toInt();
                if (i < 0 || i >= cats.length) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(cats[i].s('name'), style: const TextStyle(fontSize: 10), overflow: TextOverflow.ellipsis),
                );
              },
            ),
          ),
        ),
        barGroups: [
          for (var i = 0; i < cats.length; i++)
            BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: cats[i].d('bookings'),
                  width: 22,
                  color: i == 0 ? FixitColors.primary : FixitColors.primary.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(6),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

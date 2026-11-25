import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/admin_api.dart';
import '../ui/kit.dart';
import 'verification.dart';

/// Suspend or reactivate any account, with a justification for the audit log.
Future<void> toggleAccount(BuildContext context, WidgetRef ref, J person, String name) async {
  final suspend = person.s('status', person.s('account_status')) != 'suspended';
  final reason = await askReason(
    context,
    title: suspend ? 'Suspend $name?' : 'Reactivate $name?',
    action: suspend ? 'Suspend' : 'Reactivate',
    danger: suspend,
  );
  if (reason == null || !context.mounted) return;
  await act(
    context,
    ref,
    () => ref.read(adminApiProvider).rpc('admin_set_account_status', {
      'p_user': person.id,
      'p_status': suspend ? 'suspended' : 'active',
      'p_reason': reason,
    }),
    done: suspend ? '$name suspended' : '$name reactivated',
    invalidate: [prosProvider, customersProvider],
  );
}

// ---------------------------------------------------------- professionals ---

class ProfessionalsSection extends ConsumerStatefulWidget {
  const ProfessionalsSection({super.key});

  @override
  ConsumerState<ProfessionalsSection> createState() => _ProfessionalsSectionState();
}

class _ProfessionalsSectionState extends ConsumerState<ProfessionalsSection> {
  String? _selected;

  @override
  Widget build(BuildContext context) {
    return AsyncView<List<J>>(
      value: ref.watch(prosProvider),
      onRetry: () => ref.invalidate(prosProvider),
      data: (rows) {
        final sel = rows.where((r) => r.id == _selected).firstOrNull;
        return MasterDetail(
          onCloseDetail: () => setState(() => _selected = null),
          master: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SectionHeader('Professionals', 'Independent and Fixit Team professionals.'),
              AdminTable(
                rows: rows,
                csvName: 'professionals',
                selectedId: _selected,
                onTap: (r) => setState(() => _selected = r.id),
                filters: [
                  (label: 'Approved', test: (r) => r.s('verification_status') == 'approved'),
                  (label: 'Fixit Team', test: (r) => r.s('pro_type') == 'fixit_team'),
                  (label: 'Online', test: (r) => r.b('online')),
                  (label: 'Suspended', test: (r) => r.s('account_status') == 'suspended'),
                  (label: 'With complaints', test: (r) => r.i('complaints') > 0),
                ],
                columns: [
                  Col('Name', (r) => r.s('full_name'), flex: 3),
                  Col('Type', (r) => r.s('pro_type') == 'fixit_team' ? 'Fixit Team' : 'Independent'),
                  Col(
                    'Verification',
                    (r) => r.s('verification_status'),
                    cell: (r) => Chipish(r.s('verification_status')),
                  ),
                  Col('Account', (r) => r.s('account_status'), cell: (r) => Chipish(r.s('account_status'))),
                  Col('Rating', (r) => r.d('rating_avg'), numeric: true, flex: 1),
                  Col('Jobs', (r) => r.i('jobs_completed'), numeric: true, flex: 1),
                  Col('Accept %', (r) => r.d('acceptance_rate'), numeric: true, flex: 1),
                  Col('Complaints', (r) => r.i('complaints'), numeric: true, flex: 1),
                  Col('Gross 30d', (r) => r.i('gross_30d'), numeric: true, cell: (r) => Text(npr(r.i('gross_30d')))),
                ],
              ),
            ],
          ),
          detail: sel == null ? null : ProDetail(key: ValueKey(sel.id), pro: sel),
        );
      },
    );
  }
}

class ProDetail extends ConsumerWidget {
  const ProDetail({super.key, required this.pro});
  final J pro;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = pro;
    final theme = Theme.of(context);
    final team = p.s('pro_type') == 'fixit_team';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(p.s('full_name'), style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                  Chipish(p.s('verification_status')),
                  Chipish(p.s('account_status')),
                  if (team) const Chipish('Fixit Team', color: FixitColors.primary),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: p.s('account_status') == 'suspended' ? FixitColors.primary : FixitColors.error,
                    ),
                    onPressed: () =>
                        toggleAccount(context, ref, J({...p.m, 'status': p.s('account_status')}), p.s('full_name')),
                    icon: Icon(p.s('account_status') == 'suspended' ? Icons.lock_open : Icons.block),
                    label: Text(p.s('account_status') == 'suspended' ? 'Reactivate' : 'Suspend'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => act(
                      context,
                      ref,
                      () => ref.read(adminApiProvider).rpc('admin_set_pro_type', {
                        'p_pro': p.id,
                        'p_type': team ? 'independent' : 'fixit_team',
                      }),
                      done: team ? 'Moved to independent' : 'Added to Fixit Team (default shifts created)',
                      invalidate: [prosProvider],
                    ),
                    icon: const Icon(Icons.shield_outlined),
                    label: Text(team ? 'Make independent' : 'Add to Fixit Team'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Panel(
          title: 'Performance',
          child: Column(
            children: [
              Kv('Rating', '${p.d('rating_avg')} (${p.i('rating_count')} reviews)'),
              Kv('Jobs completed', '${p.i('jobs_completed')}'),
              Kv('Acceptance rate', '${p.d('acceptance_rate')}%'),
              Kv('Complaints / claims', '${p.i('complaints')} / ${p.i('claims')}'),
              Kv('Gross, last 30 days', npr(p.i('gross_30d'))),
              Kv('Jobs today', '${p.i('jobs_today')}'),
              Kv('Online', p.b('online') ? 'Yes' : 'No'),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Panel(
          title: 'Profile',
          child: Column(
            children: [
              Kv('Phone', p.s('phone')),
              Kv('Email', p.s('email')),
              Kv('Trades', p.strings('skills').join(', ')),
              Kv('Areas', p.strings('areas').join(', ')),
              Kv('Experience', '${p.i('experience_years')} years'),
              Kv('About', p.s('bio')),
              Kv(
                'Badges',
                p.l('badges').map((b) => '${badgeLabels[b.s('badge')]} (${fmtDate(b.t('checked_at'))})').join(', '),
              ),
            ],
          ),
        ),
        if (team) ...[const SizedBox(height: 12), ShiftEditor(pro: p)],
      ],
    );
  }
}

const weekdays = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

/// Fixit Team shifts (set by the admin, read-only for the pro).
class ShiftEditor extends ConsumerWidget {
  const ShiftEditor({super.key, required this.pro});
  final J pro;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final api = ref.read(adminApiProvider);
    String hm(String t) => t.length >= 5 ? t.substring(0, 5) : t;
    return Panel(
      title: 'Shifts',
      subtitle: pro.b('on_shift_now') ? 'On shift now' : 'Off shift now',
      trailing: TextButton.icon(
        onPressed: () async {
          final v = await editDialog(
            context,
            title: 'Add shift',
            fields: [
              field('weekday', 'Weekday (0 = Sun … 6 = Sat)', 0, number: true),
              field('start', 'Start (HH:MM)', '08:00'),
              field('end', 'End (HH:MM)', '18:00'),
            ],
          );
          if (v == null || !context.mounted) return;
          await act(
            context,
            ref,
            () => api.upsert('staff_shifts', {
              'professional_id': pro.id,
              'weekday': int.tryParse(v['weekday']!) ?? 0,
              'start_time': v['start'],
              'end_time': v['end'],
            }),
            done: 'Shift added',
            invalidate: [prosProvider],
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
      child: Column(
        children: [
          if (pro.l('shifts').isEmpty) const Text('No shifts'),
          for (final s in pro.l('shifts'))
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text('${weekdays[s.i('weekday')]}  ${hm(s.s('start'))} – ${hm(s.s('end'))}'),
              trailing: IconButton(
                tooltip: 'Remove shift',
                onPressed: () => act(
                  context,
                  ref,
                  () => api.delete('staff_shifts', 'id', s.id),
                  done: 'Shift removed',
                  invalidate: [prosProvider],
                ),
                icon: const Icon(Icons.delete_outline),
              ),
            ),
        ],
      ),
    );
  }
}

// -------------------------------------------------------------- customers ---

/// Customer management (Figma screen 2): table + selected customer panel.
class CustomersSection extends ConsumerStatefulWidget {
  const CustomersSection({super.key});

  @override
  ConsumerState<CustomersSection> createState() => _CustomersSectionState();
}

class _CustomersSectionState extends ConsumerState<CustomersSection> {
  String? _selected;

  @override
  Widget build(BuildContext context) {
    return AsyncView<List<J>>(
      value: ref.watch(customersProvider),
      onRetry: () => ref.invalidate(customersProvider),
      data: (rows) {
        final sel = rows.where((r) => r.id == _selected).firstOrNull;
        final totalSpend = rows.fold<int>(0, (s, r) => s + r.i('spend'));
        final active = rows
            .where((r) => r.t('last_booking')?.isAfter(DateTime.now().subtract(const Duration(days: 30))) ?? false)
            .length;
        final complaints = rows.fold<int>(0, (s, r) => s + r.i('open_complaints'));
        return MasterDetail(
          onCloseDetail: () => setState(() => _selected = null),
          master: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SectionHeader('Customers', 'Households using Fixit, their history and conduct.'),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  SizedBox(
                    width: 200,
                    child: KpiCard(label: 'Customers', value: '${rows.length}', icon: Icons.people_outline),
                  ),
                  SizedBox(
                    width: 200,
                    child: KpiCard(label: 'Active (30 days)', value: '$active', icon: Icons.bolt),
                  ),
                  SizedBox(
                    width: 200,
                    child: KpiCard(label: 'Lifetime spend', value: npr(totalSpend), icon: Icons.payments_outlined),
                  ),
                  SizedBox(
                    width: 200,
                    child: KpiCard(
                      label: 'Open complaints',
                      value: '$complaints',
                      icon: Icons.report_outlined,
                      color: FixitColors.error,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              AdminTable(
                rows: rows,
                csvName: 'customers',
                selectedId: _selected,
                onTap: (r) => setState(() => _selected = r.id),
                filters: [
                  (label: 'Open complaints', test: (r) => r.i('open_complaints') > 0),
                  (label: 'Suspended', test: (r) => r.s('status') == 'suspended'),
                  (label: 'Nepali', test: (r) => r.s('language') == 'ne'),
                ],
                columns: [
                  Col('Name', (r) => r.s('full_name'), flex: 3),
                  Col('Area', (r) => r.s('area'), flex: 3),
                  Col('Last booking', (r) => r.t('last_booking'), cell: (r) => Text(fmtDate(r.t('last_booking')))),
                  Col('Last service', (r) => r.s('last_service'), flex: 3),
                  Col('Bookings', (r) => r.i('bookings'), numeric: true, flex: 1),
                  Col('Spend', (r) => r.i('spend'), numeric: true, cell: (r) => Text(npr(r.i('spend')))),
                  Col('Status', (r) => r.s('status'), cell: (r) => Chipish(r.s('status'))),
                ],
              ),
            ],
          ),
          detail: sel == null ? null : _CustomerDetail(key: ValueKey(sel.id), c: sel),
        );
      },
    );
  }
}

class _CustomerDetail extends ConsumerWidget {
  const _CustomerDetail({super.key, required this.c});
  final J c;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    Widget tile(String label, String value, String note) => Expanded(
      child: Panel(
        padding: 12,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: theme.textTheme.labelSmall),
            Text(value, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            Text(note, style: theme.textTheme.labelSmall?.copyWith(color: FixitColors.primary)),
          ],
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Panel(
          child: Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: FixitColors.mint,
                child: Text(
                  c.s('full_name').isEmpty ? '?' : c.s('full_name')[0],
                  style: const TextStyle(fontSize: 20, color: FixitColors.onMint),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(c.s('full_name'), style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                    Text('${c.s('phone')} · ${c.s('email')}', style: theme.textTheme.bodySmall),
                    Text(
                      'Member since ${fmtDate(c.t('joined'))} · ${c.s('language') == 'ne' ? 'Nepali' : 'English'}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Chipish(c.s('status')),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            tile('TOTAL SPEND', npr(c.i('spend')), '${c.i('points')} reward points'),
            const SizedBox(width: 8),
            tile('COMPLETED JOBS', '${c.i('completed')} services', '${c.i('cancelled')} cancellations'),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            tile(
              'OPEN COMPLAINTS',
              '${c.i('open_complaints')}',
              c.i('open_complaints') == 0 ? 'Clean conduct' : 'Needs attention',
            ),
            const SizedBox(width: 8),
            tile(
              'RATING TO PROS',
              c.has('rating_given') ? '${c.d('rating_given')} ★' : '–',
              c.has('rating_from_pros') ? 'Rated ${c.d('rating_from_pros')} ★ by pros' : 'Not rated by pros',
            ),
          ],
        ),
        const SizedBox(height: 12),
        Panel(
          title: 'Saved addresses',
          child: Column(children: [for (final a in c.l('addresses')) Kv(a.s('label'), a.s('line'))]),
        ),
        const SizedBox(height: 12),
        Panel(
          title: 'Booking history',
          child: Column(
            children: [
              if (c.l('history').isEmpty) const Text('No bookings yet'),
              for (final h in c.l('history'))
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text('${h.s('ref')} · ${h.s('service')}'),
                  subtitle: Text(fmtDateTime(h.t('at'))),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [if (h.has('total')) Text('${npr(h.i('total'))}  '), Chipish(h.s('status'))],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Panel(
          title: 'Account action',
          subtitle: 'Requires a justification, which is kept in the audit log.',
          child: Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: c.s('status') == 'suspended' ? FixitColors.primary : FixitColors.error,
              ),
              onPressed: () => toggleAccount(context, ref, c, c.s('full_name')),
              icon: Icon(c.s('status') == 'suspended' ? Icons.lock_open : Icons.flag_outlined),
              label: Text(c.s('status') == 'suspended' ? 'Reactivate account' : 'Flag & suspend account'),
            ),
          ),
        ),
      ],
    );
  }
}

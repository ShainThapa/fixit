import 'dart:convert';

import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/admin_api.dart';
import '../ui/kit.dart';

// -------------------------------------------------------------- user study --

const taskLabels = {
  'book_plumber': 'Book a plumber for today',
  'claim_warranty': 'Find warranty expiry & claim',
  'set_availability': '(Pro) Set weekly availability',
  'accept_complete': '(Pro) Accept & complete job',
};

double median(List<double> v) {
  if (v.isEmpty) return 0;
  final s = [...v]..sort();
  final m = s.length ~/ 2;
  return s.length.isOdd ? s[m] : (s[m - 1] + s[m]) / 2;
}

/// SUS score from 10 answers (1–5): odd items score (a − 1), even items
/// (5 − a); the sum × 2.5 gives 0–100. Same formula as the SQL column.
double susScore(List<int> a) {
  var sum = 0;
  for (var i = 0; i < 10; i++) {
    sum += i.isEven ? a[i] - 1 : 5 - a[i];
  }
  return sum * 2.5;
}

/// User study results: SUS mean/median, task completion and time, per
/// participant, with a CSV for the report.
class StudySection extends ConsumerWidget {
  const StudySection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncView<List<J>>(
      value: ref.watch(studyProvider),
      onRetry: () => ref.invalidate(studyProvider),
      data: (sessions) {
        final sus = [
          for (final s in sessions)
            if (s.has('sus')) s.d('sus'),
        ];
        final tasks = [for (final s in sessions) ...s.l('tasks')];
        final done = tasks.where((t) => t.s('outcome') == 'success').length;
        final rows = [
          for (final s in sessions)
            for (final t in s.l('tasks'))
              J({
                'id': '${s.id}-${t.s('task')}',
                'participant': s.s('participant'),
                'device': s.s('device'),
                'task': t.s('task'),
                'outcome': t.s('outcome'),
                'seconds': t.i('seconds'),
                'errors': t.i('errors'),
                'taps': t.i('taps'),
                'sus': s['sus'],
                'liked': s.o('feedback').s('liked'),
                'confusing': s.o('feedback').s('confusing'),
                'would_use': s.o('feedback').s('would_use'),
              }),
        ];
        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SectionHeader(
                'User study',
                'Task results, SUS and feedback from the testing sessions (participant codes only).',
              ),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  SizedBox(
                    width: 210,
                    child: KpiCard(label: 'Participants', value: '${sessions.length}', icon: Icons.groups_outlined),
                  ),
                  SizedBox(
                    width: 210,
                    child: KpiCard(
                      label: 'Mean SUS',
                      value: sus.isEmpty ? '–' : (sus.reduce((a, b) => a + b) / sus.length).toStringAsFixed(1),
                      note: 'Median ${median(sus).toStringAsFixed(1)} · 68 = average',
                      icon: Icons.insights_outlined,
                    ),
                  ),
                  SizedBox(
                    width: 210,
                    child: KpiCard(
                      label: 'Task completion',
                      value: tasks.isEmpty ? '–' : '${(100 * done / tasks.length).round()}%',
                      note: 'Target ≥ 80%',
                      icon: Icons.task_alt,
                      color: tasks.isNotEmpty && done / tasks.length >= 0.8 ? FixitColors.primary : FixitColors.error,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Panel(
                title: 'Per task',
                child: Column(
                  children: [
                    for (final e in taskLabels.entries)
                      () {
                        final ts = tasks.where((t) => t.s('task') == e.key).toList();
                        final ok = ts.where((t) => t.s('outcome') == 'success').length;
                        final secs = ts.isEmpty ? 0 : ts.fold<int>(0, (s, t) => s + t.i('seconds')) / ts.length;
                        return Kv(
                          e.value,
                          ts.isEmpty
                              ? 'No results'
                              : '${(100 * ok / ts.length).round()}% success · mean ${secs.round()} s · '
                                    '${(ts.fold<int>(0, (s, t) => s + t.i('errors')) / ts.length).toStringAsFixed(1)} errors',
                        );
                      }(),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Panel(
                title: 'Results',
                subtitle: 'One row per task; the CSV includes SUS and feedback',
                child: AdminTable(
                  rows: rows,
                  csvName: 'fixit-user-study',
                  pageSize: 25,
                  filters: [for (final e in taskLabels.entries) (label: e.key, test: (r) => r.s('task') == e.key)],
                  columns: [
                    Col('Participant', (r) => r.s('participant'), flex: 1),
                    Col('Device', (r) => r.s('device')),
                    Col('Task', (r) => r.s('task'), flex: 2),
                    Col('Outcome', (r) => r.s('outcome'), cell: (r) => Chipish(r.s('outcome'))),
                    Col('Seconds', (r) => r.i('seconds'), numeric: true, flex: 1),
                    Col('Errors', (r) => r.i('errors'), numeric: true, flex: 1),
                    Col('Taps', (r) => r.i('taps'), numeric: true, flex: 1),
                    Col('SUS', (r) => r.d('sus'), numeric: true, flex: 1),
                    Col('Liked', (r) => r.s('liked'), flex: 3),
                    Col('Confusing', (r) => r.s('confusing'), flex: 3),
                    Col('Would use', (r) => r.s('would_use'), flex: 3),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------- audit log --

class AuditSection extends ConsumerWidget {
  const AuditSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncView<List<J>>(
      value: ref.watch(auditProvider),
      onRetry: () => ref.invalidate(auditProvider),
      data: (rows) => SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SectionHeader('Audit log', 'Who did what, and when, for every admin action (latest 500).'),
            AdminTable(
              rows: rows,
              csvName: 'audit-log',
              pageSize: 30,
              idOf: (r) => r.s('id'),
              onTap: (r) => showDialog<void>(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text('${titleCase(r.s('action'))} · ${r.s('entity_type')}'),
                  content: SizedBox(
                    width: 560,
                    child: SingleChildScrollView(
                      child: SelectableText(const JsonEncoder.withIndent('  ').convert(r['details'])),
                    ),
                  ),
                  actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
                ),
              ),
              columns: [
                Col('When', (r) => r.t('at'), flex: 3, cell: (r) => Text(fmtDateTime(r.t('at')))),
                Col('Who', (r) => r.s('actor'), flex: 2),
                Col('Action', (r) => titleCase(r.s('action')), flex: 2),
                Col('Entity', (r) => r.s('entity_type'), flex: 2),
                Col('Id', (r) => r.s('entity_id'), flex: 3),
                Col('Details', (r) => jsonEncode(r['details']), flex: 5),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ----------------------------------------------------------------- settings --

/// Super admin only: business settings, and admin accounts and roles.
class SettingsSection extends ConsumerWidget {
  const SettingsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final api = ref.read(adminApiProvider);
    final me = ref.watch(currentProfileProvider).value?.id;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionHeader('Settings', 'Commission, fees, time limits and admin accounts. Super admin only.'),
          Panel(
            title: 'Business settings',
            subtitle: 'Applied immediately; no app release needed',
            child: AsyncView<List<J>>(
              value: ref.watch(settingsRowsProvider),
              onRetry: () => ref.invalidate(settingsRowsProvider),
              data: (rows) => Column(
                children: [
                  for (final r in rows)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(titleCase(r.s('key'))),
                      subtitle: Text(r.s('description')),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(jsonEncode(r['value']), style: const TextStyle(fontWeight: FontWeight.w800)),
                          IconButton(
                            tooltip: 'Edit',
                            icon: const Icon(Icons.edit_outlined),
                            onPressed: () async {
                              final v = await editDialog(
                                context,
                                title: titleCase(r.s('key')),
                                fields: [
                                  field('value', 'Value (number, true/false or "text")', jsonEncode(r['value'])),
                                ],
                              );
                              if (v == null || !context.mounted) return;
                              Object? parsed;
                              try {
                                parsed = jsonDecode(v['value']!);
                              } on FormatException {
                                toast(context, 'Use a number, true/false, or text in quotes', error: true);
                                return;
                              }
                              await act(
                                context,
                                ref,
                                () =>
                                    api.update('app_settings', {'value': parsed, 'updated_by': me}, 'key', r.s('key')),
                                done: 'Setting saved',
                                invalidate: [settingsRowsProvider],
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Panel(
            title: 'Admin accounts',
            trailing: FilledButton.tonalIcon(
              icon: const Icon(Icons.person_add_alt),
              label: const Text('Add admin'),
              onPressed: () async {
                final email = await askReason(
                  context,
                  title: 'Make an existing account an admin',
                  action: 'Find',
                  hint: 'Their email',
                );
                if (email == null || !context.mounted) return;
                try {
                  final found = await api.rpc('admin_find_user', {'p_email': email});
                  if (!context.mounted) return;
                  if (found == null) {
                    toast(context, 'No account with that email. They must sign up first.', error: true);
                    return;
                  }
                  final u = J(Map<String, dynamic>.from(found as Map));
                  await act(
                    context,
                    ref,
                    () => api.rpc('admin_set_role', {'p_user': u.id, 'p_role': 'admin'}),
                    done: '${u.s('full_name')} is now an admin',
                    invalidate: [staffProvider],
                  );
                } on AppFailure catch (e) {
                  if (context.mounted) toast(context, e.message, error: true);
                }
              },
            ),
            child: AsyncView<List<J>>(
              value: ref.watch(staffProvider),
              onRetry: () => ref.invalidate(staffProvider),
              data: (staff) => Column(
                children: [
                  for (final s in staff)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(s.s('full_name')),
                      subtitle: Text(s.s('email')),
                      trailing: s.id == me
                          ? const Chipish('You', color: FixitColors.primary)
                          : DropdownButton<String>(
                              value: s.s('role'),
                              items: const [
                                DropdownMenuItem(value: 'admin', child: Text('Admin')),
                                DropdownMenuItem(value: 'super_admin', child: Text('Super admin')),
                                DropdownMenuItem(value: 'customer', child: Text('Remove admin access')),
                              ],
                              onChanged: (role) => act(
                                context,
                                ref,
                                () => api.rpc('admin_set_role', {'p_user': s.id, 'p_role': role}),
                                done: 'Role updated',
                                invalidate: [staffProvider],
                              ),
                            ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

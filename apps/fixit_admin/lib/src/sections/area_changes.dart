import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/admin_api.dart';
import '../ui/kit.dart';

String _names(J r, String key) => (r[key] as List? ?? const []).join(', ');

/// Places ("Dhapakhel (Satdobato)") when the pro named them, else area names.
String _where(J r, String prefix) {
  final places = _names(r, '${prefix}_places');
  return places.isNotEmpty ? places : _names(r, '${prefix}_areas');
}

/// Verified pros' requests to change service areas. Approving one replaces the
/// pro's areas; rejecting tells the pro why.
class AreaChangesSection extends ConsumerWidget {
  const AreaChangesSection({super.key});

  Future<void> _decide(BuildContext context, WidgetRef ref, J r, {required bool approve}) async {
    String? note;
    if (!approve) {
      note = await askReason(context, title: 'Reject area change', action: 'Reject', danger: true,
          hint: 'Reason (sent to the professional)');
      if (note == null) return;
    }
    if (!context.mounted) return;
    final ok = await act(
      context,
      ref,
      () => ref.read(adminApiProvider).rpc('admin_decide_area_change', {
        'p_request': r.s('id'),
        'p_approve': approve,
        'p_note': note,
      }),
      done: approve ? 'Areas updated for ${r.s('pro_name')}' : 'Request rejected',
      invalidate: [areaChangesProvider, prosProvider],
    );
    if (ok && context.mounted) Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncView<List<J>>(
      value: ref.watch(areaChangesProvider),
      onRetry: () => ref.invalidate(areaChangesProvider),
      data: (rows) => SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionHeader(
              'Area changes',
              'Verified professionals ask here to change where they work. '
                  '${rows.where((r) => r.s('status') == 'pending').length} waiting.',
            ),
            AdminTable(
              rows: rows,
              csvName: 'area-changes',
              idOf: (r) => r.s('id'),
              filters: [
                (label: 'Pending', test: (r) => r.s('status') == 'pending'),
                (label: 'Decided', test: (r) => r.s('status') != 'pending'),
              ],
              onTap: (r) => showDialog<void>(
                context: context,
                builder: (dialogContext) => AlertDialog(
                  title: Text('${r.s('pro_name')} · area change'),
                  content: SizedBox(
                    width: 520,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Kv('Phone', r.s('phone', '–')),
                        Kv('Current places', _where(r, 'current')),
                        Kv('Requested places', _where(r, 'new')),
                        Kv('Requested areas', _names(r, 'new_areas')),
                        Kv('New base area', r.s('new_base')),
                        Kv('Reason', r.s('note', '–')),
                        Kv('Requested', fmtDateTime(r.t('created_at'))),
                        if (r.s('status') != 'pending') ...[
                          Kv('Decision', r.s('status')),
                          Kv('Admin note', r.s('admin_note', '–')),
                        ],
                      ],
                    ),
                  ),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Close')),
                    if (r.s('status') == 'pending') ...[
                      OutlinedButton(
                        onPressed: () => _decide(dialogContext, ref, r, approve: false),
                        child: const Text('Reject'),
                      ),
                      FilledButton(
                        onPressed: () => _decide(dialogContext, ref, r, approve: true),
                        child: const Text('Approve'),
                      ),
                    ],
                  ],
                ),
              ),
              columns: [
                Col('Requested', (r) => r.t('created_at'), flex: 2, cell: (r) => Text(fmtDate(r.t('created_at')))),
                Col('Professional', (r) => r.s('pro_name'), flex: 3),
                Col('Current', (r) => _where(r, 'current'), flex: 4),
                Col('Requested', (r) => _where(r, 'new'), flex: 4),
                Col('Base', (r) => r.s('new_base'), flex: 2),
                Col('Status', (r) => r.s('status'), flex: 2, cell: (r) => Chipish(r.s('status'))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

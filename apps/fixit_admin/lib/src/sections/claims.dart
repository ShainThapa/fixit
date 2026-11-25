import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/admin_api.dart';
import '../ui/kit.dart';

/// Warranty claims and disputes: queue, evidence (record, photos, chat log,
/// statements) and a decision with an SLA.
class ClaimsSection extends ConsumerStatefulWidget {
  const ClaimsSection({super.key});

  @override
  ConsumerState<ClaimsSection> createState() => _ClaimsSectionState();
}

class _ClaimsSectionState extends ConsumerState<ClaimsSection> {
  bool _disputes = false;
  String? _selected;

  @override
  Widget build(BuildContext context) {
    return AsyncView<J>(
      value: ref.watch(claimsProvider),
      onRetry: () => ref.invalidate(claimsProvider),
      data: (data) {
        final claims = data.l('claims');
        final disputes = data.l('disputes');
        final rows = _disputes ? disputes : claims;
        final sel = rows.where((r) => r.id == _selected).firstOrNull;
        return MasterDetail(
          onCloseDetail: () => setState(() => _selected = null),
          master: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SectionHeader('Claims & disputes', 'Escalated warranty claims and problems customers reported.'),
              SegmentedButton<bool>(
                segments: [
                  ButtonSegment(
                    value: false,
                    label: Text(
                      'Warranty claims (${claims.where((c) => c.s('status') == 'escalated').length} escalated)',
                    ),
                  ),
                  ButtonSegment(
                    value: true,
                    label: Text('Disputes (${disputes.where((d) => d.s('status') != 'resolved').length} open)'),
                  ),
                ],
                selected: {_disputes},
                onSelectionChanged: (s) => setState(() {
                  _disputes = s.first;
                  _selected = null;
                }),
              ),
              const SizedBox(height: 12),
              if (_disputes)
                AdminTable(
                  rows: disputes,
                  csvName: 'disputes',
                  selectedId: _selected,
                  onTap: (r) => setState(() => _selected = r.id),
                  filters: [(label: 'Open', test: (r) => r.s('status') != 'resolved')],
                  columns: [
                    Col('Booking', (r) => r.s('booking_ref')),
                    Col('Service', (r) => r.s('service'), flex: 3),
                    Col('Customer', (r) => r.s('customer')),
                    Col('Professional', (r) => r.s('pro')),
                    Col('Opened', (r) => r.t('created_at'), cell: (r) => Text(ago(r.t('created_at')))),
                    Col(
                      'SLA due',
                      (r) => r.t('sla_due_at'),
                      cell: (r) {
                        final late =
                            r.s('status') != 'resolved' && (r.t('sla_due_at')?.isBefore(DateTime.now()) ?? false);
                        return Text(
                          fmtDateTime(r.t('sla_due_at')),
                          style: TextStyle(color: late ? FixitColors.error : null),
                        );
                      },
                    ),
                    Col('Status', (r) => r.s('status'), cell: (r) => Chipish(r.s('status'))),
                  ],
                )
              else
                AdminTable(
                  rows: claims,
                  csvName: 'warranty-claims',
                  selectedId: _selected,
                  onTap: (r) => setState(() => _selected = r.id),
                  filters: [
                    (label: 'Escalated', test: (r) => r.s('status') == 'escalated'),
                    (label: 'Waiting for pro', test: (r) => r.s('status') == 'submitted'),
                    (label: 'Closed', test: (r) => const {'resolved', 'rejected'}.contains(r.s('status'))),
                  ],
                  columns: [
                    Col('Invoice', (r) => r.s('invoice_no'), flex: 2),
                    Col('Service', (r) => r.s('service'), flex: 3),
                    Col('Customer', (r) => r.s('customer')),
                    Col('Professional', (r) => r.s('pro')),
                    Col('Raised', (r) => r.t('created_at'), cell: (r) => Text(ago(r.t('created_at')))),
                    Col('Status', (r) => r.s('status'), cell: (r) => Chipish(r.s('status'))),
                  ],
                ),
            ],
          ),
          detail: sel == null ? null : _Decision(key: ValueKey(sel.id), item: sel),
        );
      },
    );
  }
}

class _Decision extends ConsumerStatefulWidget {
  const _Decision({super.key, required this.item});
  final J item;

  @override
  ConsumerState<_Decision> createState() => _DecisionState();
}

class _DecisionState extends ConsumerState<_Decision> {
  String _decision = 'revisit';
  final _note = TextEditingController();
  final _refund = TextEditingController();
  DateTime? _revisit;

  bool get _dispute => widget.item.s('kind') == 'dispute';
  bool get _closed => const {'resolved', 'rejected'}.contains(widget.item.s('status'));

  @override
  void dispose() {
    _note.dispose();
    _refund.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final now = DateTime.now();
    final day = await showDatePicker(
      context: context,
      firstDate: now,
      lastDate: now.add(const Duration(days: 30)),
      initialDate: now.add(const Duration(days: 1)),
    );
    if (day == null || !mounted) return;
    final time = await showTimePicker(context: context, initialTime: const TimeOfDay(hour: 11, minute: 0));
    if (time == null) return;
    setState(() => _revisit = DateTime(day.year, day.month, day.day, time.hour, time.minute));
  }

  Future<void> _submit() async {
    final api = ref.read(adminApiProvider);
    final refund = int.tryParse(_refund.text.trim());
    await act(
      context,
      ref,
      () => _dispute
          ? api.rpc('admin_resolve_dispute', {
              'p_dispute': widget.item.id,
              'p_decision': _decision,
              'p_refund': refund,
              'p_note': _note.text,
            })
          : api.rpc('admin_resolve_claim', {
              'p_claim': widget.item.id,
              'p_decision': _decision,
              'p_refund': refund,
              'p_note': _note.text,
              'p_revisit': _revisit?.toUtc().toIso8601String(),
            }),
      done: 'Decision saved and both sides notified',
      invalidate: [claimsProvider, bookingsProvider],
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.item;
    final theme = Theme.of(context);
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
                  Text(
                    _dispute ? 'Dispute · ${c.s('booking_ref')}' : 'Claim · ${c.s('invoice_no')}',
                    style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  Chipish(c.s('status')),
                ],
              ),
              Text('${c.s('service')} · ${c.s('customer')} ↔ ${c.s('pro', '—')}'),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Panel(
          title: _dispute ? 'Statements' : 'Claim',
          child: Column(
            children: [
              if (_dispute) ...[
                Kv('Customer', c.s('customer_statement')),
                Kv('Professional', c.s('pro_statement', 'No statement yet')),
                Kv('Booking status', titleCase(c.s('booking_status'))),
                if (c.has('total')) Kv('Invoice total', npr(c.i('total'))),
                Kv('SLA due', fmtDateTime(c.t('sla_due_at'))),
              ] else ...[
                Kv('Issue', c.s('description')),
                Kv('Original work', c.s('scope_text')),
                Kv('Invoice total', npr(c.i('total'))),
                Kv('Warranty until', fmtDate(c.t('warranty_expires_at'))),
                Kv('Preferred revisit', fmtDateTime(c.t('preferred_start'))),
                Kv('Pro had until', fmtDateTime(c.t('respond_by'))),
                if (c.has('reject_reason')) Kv("Pro's reason", c.s('reject_reason')),
              ],
              if (c.has('decision')) Kv('Decision', '${titleCase(c.s('decision'))} · ${c.s('admin_note')}'),
            ],
          ),
        ),
        if (!_dispute && c.strings('photo_paths').isNotEmpty) ...[
          const SizedBox(height: 12),
          Panel(
            title: 'Photos',
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [for (final p in c.strings('photo_paths')) SignedImage(bucket: 'record-photos', path: p)],
            ),
          ),
        ],
        if (_dispute) ...[
          const SizedBox(height: 12),
          Panel(
            title: 'Chat log',
            subtitle: 'Visible to staff only while the dispute is open',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (c.l('messages').isEmpty) const Text('No messages'),
                for (final m in c.l('messages'))
                  Kv(
                    '${m.s('from')} · ${fmtDateTime(m.t('at'))}',
                    m.b('photo') ? '[photo] ${m.s('body')}' : m.s('body'),
                  ),
              ],
            ),
          ),
        ],
        if (!_closed && c.s('status') != 'resolved') ...[
          const SizedBox(height: 12),
          Panel(
            title: 'Decision',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'revisit', label: Text('Revisit')),
                    ButtonSegment(value: 'partial_refund', label: Text('Partial refund')),
                    ButtonSegment(value: 'full_refund', label: Text('Full refund')),
                    ButtonSegment(value: 'rejected', label: Text('Reject')),
                  ],
                  selected: {_decision},
                  onSelectionChanged: (s) => setState(() => _decision = s.first),
                ),
                const SizedBox(height: 12),
                if (_decision == 'revisit' && !_dispute)
                  OutlinedButton.icon(
                    onPressed: _pickTime,
                    icon: const Icon(Icons.event),
                    label: Text(_revisit == null ? 'Pick revisit time' : fmtDateTime(_revisit)),
                  ),
                if (_decision == 'revisit' && _dispute)
                  const Text('For disputes, "Revisit" closes the report; book the revisit from the booking if needed.'),
                if (_decision == 'partial_refund')
                  TextField(
                    controller: _refund,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Refund amount (NPR)'),
                  ),
                const SizedBox(height: 10),
                TextField(
                  controller: _note,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Note (sent to the customer)'),
                ),
                const SizedBox(height: 12),
                FilledButton(onPressed: _submit, child: const Text('Save decision')),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

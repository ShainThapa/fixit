import 'dart:async';

import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/admin_api.dart';
import '../ui/kit.dart';
import 'people.dart';

bool _live(J b) => const {
  'requested',
  'awaiting_dispatch',
  'accepted',
  'on_the_way',
  'arrived',
  'in_progress',
}.contains(b.s('status'));

/// Pick a professional for a booking (free ones first, Fixit Team suggestion
/// marked), then assign.
Future<void> assignDialog(BuildContext context, WidgetRef ref, J booking) async {
  final picked = await showDialog<String>(
    context: context,
    builder: (context) => Consumer(
      builder: (context, ref, _) => AlertDialog(
        title: Text('Assign ${booking.s('ref')}'),
        content: SizedBox(
          width: 520,
          height: 420,
          child: AsyncView<List<J>>(
            value: ref.watch(candidatesProvider(booking.id)),
            onRetry: () => ref.invalidate(candidatesProvider(booking.id)),
            data: (list) => list.isEmpty
                ? const Center(child: Text('No approved professional has this skill.'))
                : ListView(
                    children: [
                      for (final p in [...list]..sort((a, b) => (b.b('free') ? 1 : 0).compareTo(a.b('free') ? 1 : 0)))
                        ListTile(
                          enabled: p.b('free'),
                          leading: Icon(
                            p.s('pro_type') == 'fixit_team' ? Icons.shield : Icons.person_outline,
                            color: FixitColors.primary,
                          ),
                          title: Text(p.s('full_name')),
                          subtitle: Text(
                            '${p.s('pro_type') == 'fixit_team' ? 'Fixit Team' : 'Independent'} · ★ ${p.d('rating_avg')} · '
                            '${p.i('jobs_completed')} jobs${p.b('free') ? '' : ' · busy at this time'}',
                          ),
                          trailing: p.b('suggested') ? const Chipish('Suggested', color: FixitColors.primary) : null,
                          onTap: () => Navigator.pop(context, p.id),
                        ),
                    ],
                  ),
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel'))],
      ),
    ),
  );
  if (picked == null || !context.mounted) return;
  await act(
    context,
    ref,
    () => ref.read(adminApiProvider).rpc('assign_dispatch', {'p_booking': booking.id, 'p_pro': picked}),
    done: 'Assigned',
    invalidate: [bookingsProvider, adminBookingProvider(booking.id), prosProvider],
  );
}

// ---------------------------------------------------------------- bookings --

class BookingsSection extends ConsumerStatefulWidget {
  const BookingsSection({super.key});

  @override
  ConsumerState<BookingsSection> createState() => _BookingsSectionState();
}

class _BookingsSectionState extends ConsumerState<BookingsSection> {
  String? _selected;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Live status: refresh every 20 seconds.
    _timer = Timer.periodic(const Duration(seconds: 20), (_) => ref.invalidate(bookingsProvider));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AsyncView<List<J>>(
      value: ref.watch(bookingsProvider),
      onRetry: () => ref.invalidate(bookingsProvider),
      data: (rows) => MasterDetail(
        onCloseDetail: () => setState(() => _selected = null),
        master: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SectionHeader('Bookings', 'Every booking with its live status. Refreshes every 20 seconds.'),
            AdminTable(
              rows: rows,
              csvName: 'bookings',
              selectedId: _selected,
              onTap: (r) => setState(() => _selected = r.id),
              filters: [
                (label: 'Live', test: _live),
                (label: 'Awaiting dispatch', test: (r) => r.s('status') == 'awaiting_dispatch'),
                (label: 'Fixit Team', test: (r) => r.s('fulfilment_type') == 'fixit_team'),
                (label: 'Completed', test: (r) => const {'completed', 'closed'}.contains(r.s('status'))),
                (label: 'Cancelled', test: (r) => r.s('status').startsWith('cancelled')),
                (label: 'Disputed', test: (r) => r.b('open_dispute')),
              ],
              columns: [
                Col('Ref', (r) => r.s('ref')),
                Col('Service', (r) => r.s('service_name'), flex: 3),
                Col('Customer', (r) => r.s('customer_name'), flex: 2),
                Col('Professional', (r) => r.o('pro').s('full_name', '—'), flex: 2),
                Col(
                  'When',
                  (r) => r.t('scheduled_start'),
                  flex: 3,
                  cell: (r) => Text(fmtDateTime(r.t('scheduled_start'))),
                ),
                Col('Area', (r) => r.s('area_name')),
                Col('Status', (r) => r.s('status'), flex: 2, cell: (r) => Chipish(r.s('status'))),
                Col(
                  'Estimate',
                  (r) => r.i('estimated_max'),
                  numeric: true,
                  cell: (r) => Text(
                    r.has('record_total')
                        ? npr(r.i('record_total'))
                        : '${npr(r.i('estimated_min'))}–${Npr.group(r.i('estimated_max'))}',
                  ),
                ),
              ],
            ),
          ],
        ),
        detail: _selected == null ? null : BookingDetail(key: ValueKey(_selected), id: _selected!),
      ),
    );
  }
}

class BookingDetail extends ConsumerWidget {
  const BookingDetail({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return AsyncView<J>(
      value: ref.watch(adminBookingProvider(id)),
      onRetry: () => ref.invalidate(adminBookingProvider(id)),
      data: (b) {
        final canCancel = const {
          'requested',
          'rejected',
          'expired',
          'awaiting_dispatch',
          'accepted',
        }.contains(b.s('status'));
        final canAssign = const {
          'requested',
          'rejected',
          'expired',
          'awaiting_dispatch',
          'accepted',
        }.contains(b.s('status'));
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
                      Text(b.s('ref'), style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                      Chipish(b.s('status')),
                      if (b.s('fulfilment_type') == 'fixit_team')
                        const Chipish('Fixit Team', color: FixitColors.primary),
                      if (b.b('urgent')) const Chipish('Urgent', color: FixitColors.error),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('${b.s('service_name')} · ${b.s('category_name')}'),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (canAssign)
                        FilledButton.icon(
                          onPressed: () => assignDialog(context, ref, b),
                          icon: const Icon(Icons.person_add_alt),
                          label: Text(b.has('pro') ? 'Reassign' : 'Assign'),
                        ),
                      OutlinedButton.icon(
                        onPressed: () async {
                          final note = await askReason(
                            context,
                            title: 'Add a note',
                            action: 'Save',
                            hint: 'Visible to Fixit staff only',
                          );
                          if (note == null || !context.mounted) return;
                          await act(
                            context,
                            ref,
                            () =>
                                ref.read(adminApiProvider).rpc('admin_booking_note', {'p_booking': id, 'p_note': note}),
                            done: 'Note added',
                            invalidate: [adminBookingProvider(id)],
                          );
                        },
                        icon: const Icon(Icons.note_add_outlined),
                        label: const Text('Add note'),
                      ),
                      if (canCancel)
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(foregroundColor: FixitColors.error),
                          onPressed: () async {
                            final reason = await askReason(
                              context,
                              title: 'Cancel ${b.s('ref')} and refund?',
                              action: 'Cancel booking',
                              danger: true,
                            );
                            if (reason == null || !context.mounted) return;
                            await act(
                              context,
                              ref,
                              () => ref.read(adminApiProvider).rpc('admin_cancel_booking', {
                                'p_booking': id,
                                'p_reason': reason,
                                'p_refund': true,
                              }),
                              done: 'Booking cancelled, payment refunded (mock)',
                              invalidate: [bookingsProvider, adminBookingProvider(id)],
                            );
                          },
                          icon: const Icon(Icons.cancel_outlined),
                          label: const Text('Cancel with refund'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Panel(
              title: 'Details',
              child: Column(
                children: [
                  Kv('Customer', '${b.s('customer_name')} · ${b.s('customer_phone')}'),
                  Kv('Professional', b.o('pro').s('full_name', 'Not assigned')),
                  Kv('When', '${fmtDateTime(b.t('scheduled_start'))}  (BS ${fmtBs(b.t('scheduled_start'))})'),
                  Kv(
                    'Address',
                    '${b.o('address').s('ward_tole')}, ${b.s('area_name')} — ${b.o('address').s('landmark')}',
                  ),
                  Kv(
                    'Problem',
                    [...b.strings('problem_chips'), b.s('problem_text')].where((x) => x.isNotEmpty).join(' · '),
                  ),
                  Kv('Estimate', '${npr(b.i('estimated_min'))} – ${npr(b.i('estimated_max'))}'),
                  if (b.has('record_total')) Kv('Invoice total', npr(b.i('record_total')), bold: true),
                  Kv('Payment', titleCase(b.s('payment_method'))),
                  if (b.has('fallback_reason')) Kv('Fallback reason', titleCase(b.s('fallback_reason'))),
                  if (b.has('cancel_reason')) Kv('Cancel reason', b.s('cancel_reason')),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Panel(
              title: 'Timeline',
              child: Column(
                children: [
                  for (final e in b.l('events'))
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.circle, size: 10, color: FixitColors.primary),
                      title: Text(
                        e.has('note') ? '${titleCase(e.s('to_status'))} — ${e.s('note')}' : titleCase(e.s('to_status')),
                      ),
                      subtitle: Text('${fmtDateTime(e.t('created_at'))}${e.has('actor') ? ' · ${e.s('actor')}' : ''}'),
                    ),
                ],
              ),
            ),
            if (b.l('offers').isNotEmpty || b.l('dispatch').isNotEmpty) ...[
              const SizedBox(height: 12),
              Panel(
                title: 'Offers & dispatch',
                child: Column(
                  children: [
                    for (final o in b.l('offers'))
                      Kv(
                        'Offer #${o.i('rank')}',
                        '${o.s('pro')} · ${titleCase(o.s('status'))}${o.has('reason') ? ' (${titleCase(o.s('reason'))})' : ''}',
                      ),
                    for (final d in b.l('dispatch'))
                      Kv(
                        'Dispatch',
                        '${d.s('pro')} · ${d.b('auto') ? 'auto' : 'by ${d.s('by')}'} · ${fmtDateTime(d.t('assigned_at'))}',
                      ),
                  ],
                ),
              ),
            ],
            if (b.l('payments').isNotEmpty) ...[
              const SizedBox(height: 12),
              Panel(
                title: 'Payments (mock)',
                child: Column(
                  children: [
                    for (final p in b.l('payments'))
                      Kv(titleCase(p.s('method')), '${npr(p.i('amount'))} · ${titleCase(p.s('status'))}'),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            Panel(
              title: 'Staff notes',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (b.l('notes').isEmpty) const Text('No notes'),
                  for (final n in b.l('notes')) Kv('${n.s('by')} · ${ago(n.t('at'))}', n.s('note')),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

// ---------------------------------------------------------------- dispatch --

/// Dispatch desk (section 5a): awaiting_dispatch queue with SLA timers and
/// the suggested Fixit Team member, the auto-dispatch switch, and the
/// Fixit Team roster with shifts.
class DispatchSection extends ConsumerStatefulWidget {
  const DispatchSection({super.key});

  @override
  ConsumerState<DispatchSection> createState() => _DispatchSectionState();
}

class _DispatchSectionState extends ConsumerState<DispatchSection> {
  Timer? _timer;
  String? _member;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 20), (_) => ref.invalidate(bookingsProvider));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final settings = ref.watch(settingsRowsProvider).value ?? const <J>[];
    final auto = settings.where((s) => s.s('key') == 'auto_dispatch').firstOrNull?['value'] == true;
    final team = (ref.watch(prosProvider).value ?? const <J>[]).where((p) => p.s('pro_type') == 'fixit_team').toList();
    final member = team.where((p) => p.id == _member).firstOrNull;

    return AsyncView<List<J>>(
      value: ref.watch(bookingsProvider),
      onRetry: () => ref.invalidate(bookingsProvider),
      data: (rows) {
        final queue = rows.where((r) => r.s('status') == 'awaiting_dispatch').toList()
          ..sort((a, b) => b.i('waiting_minutes').compareTo(a.i('waiting_minutes')));
        return MasterDetail(
          onCloseDetail: () => setState(() => _member = null),
          master: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHeader(
                'Dispatch desk',
                'Fixit Team fallback: assign within 15 min (urgent) or 2 h (scheduled).',
                actions: [
                  Row(
                    children: [
                      const Text('Auto-dispatch'),
                      Switch(
                        value: auto,
                        onChanged: (v) => act(
                          context,
                          ref,
                          () => ref.read(adminApiProvider).rpc('admin_set_auto_dispatch', {'p_on': v}),
                          done: v ? 'Auto-dispatch on: suggestions are assigned automatically' : 'Auto-dispatch off',
                          invalidate: [settingsRowsProvider],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Panel(
                title: 'Queue',
                subtitle: '${queue.length} waiting',
                child: queue.isEmpty
                    ? const Text('Nothing waiting. Every booking has a professional.')
                    : Column(
                        children: [
                          for (final b in queue)
                            () {
                              final late = b.i('waiting_minutes') > b.i('sla_minutes');
                              final suggested = b.o('suggested_team');
                              return Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: late ? FixitColors.error : FixitColors.outlineSoft,
                                    width: late ? 2 : 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${b.s('ref')} · ${b.s('service_name')}',
                                            style: const TextStyle(fontWeight: FontWeight.w700),
                                          ),
                                          Text(
                                            '${b.s('customer_name')} · ${b.s('area_name')} · ${fmtDateTime(b.t('scheduled_start'))}',
                                          ),
                                          const SizedBox(height: 4),
                                          Wrap(
                                            spacing: 6,
                                            children: [
                                              Chipish(
                                                b.s('fallback_reason', 'no_availability'),
                                                color: const Color(0xFF8A5300),
                                              ),
                                              Chipish(
                                                'Waiting ${b.i('waiting_minutes')} / ${b.i('sla_minutes')} min',
                                                color: late ? FixitColors.error : FixitColors.primary,
                                              ),
                                              if (b.b('urgent')) const Chipish('Urgent', color: FixitColors.error),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (suggested.has('id'))
                                      FilledButton(
                                        onPressed: () => act(
                                          context,
                                          ref,
                                          () => ref.read(adminApiProvider).rpc('assign_dispatch', {
                                            'p_booking': b.id,
                                            'p_pro': suggested.id,
                                          }),
                                          done: 'Assigned ${suggested.s('full_name')}',
                                          invalidate: [bookingsProvider, prosProvider],
                                        ),
                                        child: Text('Assign ${suggested.s('full_name').split(' ').first}'),
                                      )
                                    else
                                      Text('No suggestion', style: theme.textTheme.bodySmall),
                                    const SizedBox(width: 8),
                                    OutlinedButton(
                                      onPressed: () => assignDialog(context, ref, b),
                                      child: const Text('Pick someone'),
                                    ),
                                  ],
                                ),
                              );
                            }(),
                        ],
                      ),
              ),
              const SizedBox(height: 16),
              Panel(
                title: 'Fixit Team roster',
                subtitle: '${team.where((p) => p.b('on_shift_now')).length} of ${team.length} on shift now',
                child: AdminTable(
                  rows: team,
                  csvName: 'fixit-team',
                  selectedId: _member,
                  onTap: (r) => setState(() => _member = r.id),
                  columns: [
                    Col('Name', (r) => r.s('full_name'), flex: 3),
                    Col('Skills', (r) => r.strings('skills').join(', '), flex: 3),
                    Col('Areas', (r) => r.strings('areas').length, numeric: true, flex: 1),
                    Col(
                      'On shift',
                      (r) => r.b('on_shift_now') ? 'Yes' : 'No',
                      cell: (r) => Chipish(r.b('on_shift_now') ? 'active' : 'off'),
                    ),
                    Col('Jobs today', (r) => r.i('jobs_today'), numeric: true, flex: 1),
                    Col('Rating', (r) => r.d('rating_avg'), numeric: true, flex: 1),
                  ],
                ),
              ),
            ],
          ),
          detail: member == null ? null : ProDetail(key: ValueKey(member.id), pro: member),
        );
      },
    );
  }
}

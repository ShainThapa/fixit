import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/fixit_ui.dart';
import '../../../common/format.dart';
import '../../../common/widgets.dart';

/// Weekday names starting Sunday (Postgres dow 0..6), in the app language.
List<String> weekdayNames(BuildContext context) {
  final l10n = context.l10n;
  return [l10n.daySun, l10n.dayMon, l10n.dayTue, l10n.dayWed, l10n.dayThu, l10n.dayFri, l10n.daySat];
}

String _clock(BuildContext context, int minutes) => context.time(DateTime(2000, 1, 1, minutes ~/ 60, minutes % 60));

/// Weekly availability (a pattern, not per-job negotiation): days on/off,
/// one or more time ranges per day, max jobs per day, days off (with public
/// holiday suggestions) and the travel buffer between jobs.
/// Fixit Team members see their admin-set shifts read-only.
class AvailabilityScreen extends ConsumerStatefulWidget {
  const AvailabilityScreen({super.key});

  @override
  ConsumerState<AvailabilityScreen> createState() => _AvailabilityScreenState();
}

class _AvailabilityScreenState extends ConsumerState<AvailabilityScreen> {
  List<AvailabilityRange>? _ranges;
  int? _buffer;
  bool _busy = false;
  bool _dirty = false;

  void _edit(void Function(List<AvailabilityRange>) change) => setState(() {
    change(_ranges!);
    _dirty = true;
  });

  Future<int?> _pickTime(int minutes) async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
    );
    return t == null ? null : t.hour * 60 + t.minute;
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    if (_ranges!.any((r) => !r.valid)) return showSnack(context, l10n.rangeInvalid);
    setState(() => _busy = true);
    final ok = await guarded(context, () async {
      await ref.read(proRepositoryProvider).saveAvailability(_ranges!, _buffer!);
      return true;
    });
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (ok == true) _dirty = false;
    });
    if (ok == true) {
      ref.invalidate(proAvailabilityProvider);
      showSnack(context, l10n.availabilitySaved);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final team = ref.watch(proDashboardProvider).value?.isFixitTeam ?? false;
    final data = ref.watch(proAvailabilityProvider);
    final names = weekdayNames(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(
              title: team ? l10n.myShifts : l10n.availability,
              subtitle: team ? l10n.shiftsBody : l10n.availabilityBody,
            ),
            Expanded(
              child: switch (data) {
                AsyncError(:final error) => ErrorRetry(
                  error: error,
                  onRetry: () => ref.invalidate(proAvailabilityProvider),
                ),
                AsyncData(:final value) => () {
                  _ranges ??= [...value.ranges];
                  _buffer ??= value.travelBufferMin;
                  if (team) return _Shifts(shifts: value.shifts);
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    children: [
                      SectionTitle(title: l10n.weeklyHours, subtitle: l10n.weeklyHoursBody),
                      const SizedBox(height: 8),
                      for (var d = 0; d < 7; d++) _dayCard(context, d, names[d]),
                      const SizedBox(height: 16),
                      FixitCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.travelBuffer,
                              style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            Text(l10n.travelBufferBody, style: theme.textTheme.bodySmall),
                            Slider(
                              value: _buffer!.toDouble(),
                              min: 0,
                              max: 90,
                              divisions: 6,
                              label: l10n.minutesShort(_buffer!),
                              onChanged: (v) => setState(() {
                                _buffer = v.round();
                                _dirty = true;
                              }),
                            ),
                            Text(l10n.minutesShort(_buffer!), style: theme.textTheme.labelLarge),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      _DaysOff(availability: value),
                    ],
                  );
                }(),
                _ => const Padding(padding: EdgeInsets.all(16), child: SkeletonList()),
              },
            ),
            if (!team && _ranges != null)
              BottomDock(
                child: ActionButton(
                  label: l10n.saveAvailability,
                  busy: _busy,
                  arrow: false,
                  onPressed: _dirty ? _save : null,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _dayCard(BuildContext context, int day, String name) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final ranges = _ranges!.where((r) => r.weekday == day).toList();
    final on = ranges.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: FixitCard(
        color: on ? null : theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
        padding: const EdgeInsets.fromLTRB(14, 6, 6, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(name, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                ),
                Text(on ? l10n.working : l10n.dayOff, style: theme.textTheme.labelMedium),
                Switch(
                  value: on,
                  onChanged: (v) => _edit((list) {
                    if (v) {
                      list.add(AvailabilityRange(weekday: day, start: 9 * 60, end: 18 * 60));
                    } else {
                      list.removeWhere((r) => r.weekday == day);
                    }
                  }),
                ),
              ],
            ),
            for (final r in ranges)
              Row(
                children: [
                  TextButton(
                    onPressed: () async {
                      final m = await _pickTime(r.start);
                      if (m != null) _edit((l) => l[l.indexOf(r)] = r.copyWith(start: m));
                    },
                    child: Text(_clock(context, r.start)),
                  ),
                  const Text('–'),
                  TextButton(
                    onPressed: () async {
                      final m = await _pickTime(r.end);
                      if (m != null) _edit((l) => l[l.indexOf(r)] = r.copyWith(end: m));
                    },
                    child: Text(_clock(context, r.end)),
                  ),
                  if (!r.valid) const Icon(Icons.error_outline, color: FixitColors.error, size: 18),
                  const Spacer(),
                  if (ranges.length > 1)
                    IconButton(
                      tooltip: l10n.remove,
                      onPressed: () => _edit((l) => l.remove(r)),
                      icon: const Icon(Icons.close, size: 18),
                    ),
                ],
              ),
            if (on)
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                runSpacing: 4,
                children: [
                  TextButton.icon(
                    onPressed: () => _edit(
                      (l) => l.add(
                        AvailabilityRange(
                          weekday: day,
                          start: 18 * 60,
                          end: 20 * 60,
                          maxPerDay: ranges.first.maxPerDay,
                        ),
                      ),
                    ),
                    icon: const Icon(Icons.add, size: 18),
                    label: Text(l10n.addTimeRange),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(l10n.maxJobs, style: theme.textTheme.labelSmall),
                      const SizedBox(width: 6),
                      QtyStepper(
                        value: ranges.first.maxPerDay,
                        max: 10,
                        onChanged: (v) => _edit((l) {
                          for (var i = 0; i < l.length; i++) {
                            if (l[i].weekday == day) l[i] = l[i].copyWith(maxPerDay: v);
                          }
                        }),
                      ),
                    ],
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _Shifts extends StatelessWidget {
  const _Shifts({required this.shifts});
  final List<AvailabilityRange> shifts;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final names = weekdayNames(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        FixitCard(
          color: FixitColors.mint.withValues(alpha: 0.15),
          child: Row(
            children: [
              const Icon(Icons.shield, color: FixitColors.primary),
              const SizedBox(width: 10),
              Expanded(child: Text(l10n.shiftsSetByFixit)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        for (var d = 0; d < 7; d++)
          ListTile(
            title: Text(names[d]),
            trailing: Text(
              shifts
                  .where((s) => s.weekday == d)
                  .map((s) => '${_clock(context, s.start)} – ${_clock(context, s.end)}')
                  .join(', ')
                  .let((t) => t.isEmpty ? l10n.dayOff : t),
            ),
          ),
      ],
    );
  }
}

extension _Let on String {
  String let(String Function(String) f) => f(this);
}

class _DaysOff extends ConsumerWidget {
  const _DaysOff({required this.availability});
  final ProAvailability availability;

  Future<void> _add(BuildContext context, WidgetRef ref, DateTime day, String? reason) async {
    final ok = await guarded(context, () async {
      await ref.read(proRepositoryProvider).addDayOff(day, reason);
      return true;
    });
    if (ok == true) ref.invalidate(proAvailabilityProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final offDays = availability.daysOff.map((d) => DateUtils.dateOnly(d.day)).toSet();
    final suggestions = availability.holidays.where((h) => !offDays.contains(DateUtils.dateOnly(h.day))).take(5);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          title: l10n.daysOff,
          subtitle: l10n.daysOffBody,
          action: l10n.addDayOff,
          onAction: () async {
            final now = DateTime.now();
            final day = await showDatePicker(
              context: context,
              firstDate: now,
              lastDate: now.add(const Duration(days: 365)),
            );
            if (day != null && context.mounted) await _add(context, ref, day, null);
          },
        ),
        const SizedBox(height: 6),
        if (availability.daysOff.isEmpty) Text(l10n.noDaysOff, style: theme.textTheme.bodySmall),
        for (final d in availability.daysOff)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.event_busy_outlined),
            title: Text(context.longDate(d.day)),
            subtitle: Text([context.bs(d.day), ?d.reason].join(' · ')),
            trailing: IconButton(
              tooltip: l10n.remove,
              onPressed: () async {
                await guarded(context, () => ref.read(proRepositoryProvider).removeDayOff(d.id!));
                ref.invalidate(proAvailabilityProvider);
              },
              icon: const Icon(Icons.delete_outline),
            ),
          ),
        if (suggestions.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(l10n.holidaySuggestions, style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final h in suggestions)
                ActionChip(
                  avatar: const Icon(Icons.add, size: 16),
                  label: Text('${localized(h.name, h.nameNe, context.lang)} · ${context.shortDate(h.day)}'),
                  onPressed: () => _add(context, ref, h.day, h.name),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

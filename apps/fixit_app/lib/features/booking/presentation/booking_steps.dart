import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/fixit_ui.dart';
import '../../../common/format.dart';
import '../../../common/photo_picker.dart';
import '../../../common/widgets.dart';
import '../../../router/app_stage.dart';
import '../booking_draft.dart';
import 'booking_finish.dart' show appSettingsProvider, urgentFeeOf;

/// Shared layout of the five booking steps: back button, progress, title,
/// scrolling body and a primary action in the thumb zone.
class FlowScaffold extends StatelessWidget {
  const FlowScaffold({super.key, required this.step, required this.title, required this.children, this.bottom});

  final int step;
  final String title;
  final List<Widget> children;
  final Widget? bottom;

  static const totalSteps = 5;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FixitBackdrop(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              PageHeader(
                title: context.l10n.bookService,
                actions: [
                  CircleIconButton(
                    icon: Icons.close,
                    tooltip: context.l10n.cancelBookingFlow,
                    onPressed: () => context.go(Routes.home),
                  ),
                ],
              ),
              FlowProgress(step: step, total: totalSteps, title: title),
              Expanded(
                child: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: children),
              ),
              ?bottom,
            ],
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------- step 1: service ----

/// Step 1: choose a service inside a category, with its NPR price range.
class ServicePickerScreen extends ConsumerWidget {
  const ServicePickerScreen({super.key, required this.categoryId});
  final int categoryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final category = ref.watch(categoriesProvider).value?.where((c) => c.id == categoryId).firstOrNull;
    final services = ref.watch(servicesForCategoryProvider(categoryId));

    return FlowScaffold(
      step: 1,
      title: category == null ? l10n.chooseService : l10n.chooseServiceIn(category.localizedName(context.lang)),
      children: [
        Text(
          l10n.chooseServiceBody,
          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 16),
        switch (services) {
          AsyncData(:final value) when value.isEmpty => EmptyState(icon: Icons.search_off, title: l10n.noServices),
          AsyncData(:final value) => Column(
            children: [
              for (final s in value)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: FixitCard(
                    onTap: () {
                      ref.read(bookingDraftProvider.notifier).start(s);
                      context.push(Routes.bookDescribe);
                    },
                    child: Row(
                      children: [
                        IconTile(icon: categoryIcon(category?.icon ?? '')),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.localizedName(context.lang),
                                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                context.nprRange(s.priceMin, s.priceMax),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (s.defaultWarrantyDays > 0)
                                Text(
                                  l10n.warrantyDays(s.defaultWarrantyDays),
                                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                                ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          AsyncError(:final error) => ErrorRetry(
            error: error,
            onRetry: () => ref.invalidate(servicesForCategoryProvider(categoryId)),
          ),
          _ => const SkeletonList(count: 4, height: 80),
        },
      ],
    );
  }
}

// ------------------------------------------------------ step 2: describe ----

/// Step 2: quick-pick chips, optional text, up to 4 photos, urgent toggle.
class DescribeProblemScreen extends ConsumerStatefulWidget {
  const DescribeProblemScreen({super.key});

  @override
  ConsumerState<DescribeProblemScreen> createState() => _DescribeProblemScreenState();
}

class _DescribeProblemScreenState extends ConsumerState<DescribeProblemScreen> {
  late final _text = TextEditingController(text: ref.read(bookingDraftProvider).description);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _update(BookingDraft Function(BookingDraft) f) => ref.read(bookingDraftProvider.notifier).update(f);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final draft = ref.watch(bookingDraftProvider);
    final service = draft.service;
    if (service == null) return const _DraftLost();

    final canContinue = draft.chips.isNotEmpty || _text.text.trim().length >= 5;
    return FlowScaffold(
      step: 2,
      title: l10n.describeTitle,
      bottom: BottomDock(
        child: ActionButton(
          label: l10n.continueLabel,
          onPressed: canContinue
              ? () {
                  _update((d) => d.copyWith(description: _text.text.trim()));
                  context.push(Routes.bookTime);
                }
              : null,
        ),
      ),
      children: [
        FixitCard(
          color: FixitPalette.of(context).panel,
          child: Row(
            children: [
              const IconTile(icon: Icons.build_outlined, size: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  service.localizedName(context.lang),
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                context.nprRange(service.priceMin, service.priceMax),
                style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.primary),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        if (service.quickChips.isNotEmpty) ...[
          Text(l10n.whatsWrong, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final chip in service.quickChips)
                FilterChip(
                  label: Text(chip),
                  selected: draft.chips.contains(chip),
                  onSelected: (on) => _update(
                    (d) => d.copyWith(chips: on ? [...d.chips, chip] : d.chips.where((c) => c != chip).toList()),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
        ],
        LabeledField(
          label: l10n.describeLabel,
          child: TextField(
            controller: _text,
            maxLines: 4,
            maxLength: 1000,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(hintText: l10n.describeHint),
          ),
        ),
        const SizedBox(height: 12),
        Text(l10n.addPhotosTitle, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
        Text(l10n.addPhotosBody, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        const SizedBox(height: 10),
        PhotoStrip(
          photos: draft.photos,
          onAdd: () async {
            final picked = await PhotoPicker.pick(context, max: 4 - draft.photos.length);
            if (picked.isNotEmpty) _update((d) => d.copyWith(photos: [...d.photos, ...picked].take(4).toList()));
          },
          onRemove: (i) => _update((d) => d.copyWith(photos: [...d.photos]..removeAt(i))),
        ),
        const SizedBox(height: 20),
        FixitCard(
          padding: EdgeInsets.zero,
          child: SwitchListTile(
            value: draft.urgent,
            onChanged: (v) => _update((d) => d.copyWith(urgent: v)),
            secondary: const Icon(Icons.bolt_outlined),
            title: Text(l10n.urgentToday, style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(
              '${l10n.urgentTodayBody} ${l10n.urgentFeeExtra(context.npr(urgentFeeOf(ref.watch(appSettingsProvider).value)))}',
            ),
          ),
        ),
        if (!canContinue) ...[
          const SizedBox(height: 12),
          Text(
            l10n.describeNeedOne,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------- step 3: time ----

typedef SlotQuery = ({int serviceId, int areaId, DateTime day});

final slotsProvider = FutureProvider.autoDispose.family<List<TimeSlot>, SlotQuery>(
  (ref, q) => ref.watch(bookingRepositoryProvider).availableSlots(serviceId: q.serviceId, areaId: q.areaId, day: q.day),
);

/// Step 3: "As soon as possible" or a date and a 2-hour slot. Only slots
/// with a free verified professional (or Fixit Team) can be picked.
class PickTimeScreen extends ConsumerStatefulWidget {
  const PickTimeScreen({super.key});

  @override
  ConsumerState<PickTimeScreen> createState() => _PickTimeScreenState();
}

class _PickTimeScreenState extends ConsumerState<PickTimeScreen> {
  late DateTime _day = DateUtils.dateOnly(ref.read(bookingDraftProvider).slot?.start ?? DateTime.now());

  void _update(BookingDraft Function(BookingDraft) f) => ref.read(bookingDraftProvider.notifier).update(f);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final draft = ref.watch(bookingDraftProvider);
    final service = draft.service;
    final address = ref.watch(draftAddressProvider);
    if (service == null) return const _DraftLost();

    final today = DateUtils.dateOnly(DateTime.now());
    final days = [for (var i = 0; i < 14; i++) today.add(Duration(days: i))];

    return FlowScaffold(
      step: 3,
      title: l10n.pickTimeTitle,
      bottom: BottomDock(
        child: ActionButton(
          label: l10n.continueLabel,
          onPressed: draft.hasTime && address != null ? () => context.push(Routes.bookPro) : null,
        ),
      ),
      children: [
        AddressSelector(address: address),
        const SizedBox(height: 16),
        _ChoiceCard(
          selected: draft.asap,
          icon: Icons.bolt,
          title: l10n.asap,
          body: '${l10n.asapBody} · ${l10n.urgentFeeExtra(context.npr(urgentFeeOf(ref.watch(appSettingsProvider).value)))}',
          onTap: () => _update((d) => d.copyWith(asap: true, slot: () => null, proId: () => null, useFixitTeam: false)),
        ),
        const SizedBox(height: 10),
        _ChoiceCard(
          selected: !draft.asap,
          icon: Icons.event_outlined,
          title: l10n.pickDateTime,
          body: l10n.pickDateTimeBody,
          onTap: () => _update((d) => d.copyWith(asap: false)),
        ),
        if (!draft.asap) ...[
          const SizedBox(height: 20),
          SizedBox(
            height: 84,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: days.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, i) => _DayChip(
                day: days[i],
                selected: DateUtils.isSameDay(days[i], _day),
                onTap: () => setState(() => _day = days[i]),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${context.longDate(_day)} · ${l10n.bsLabel(context.bs(_day))}',
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 14),
          if (address?.areaId == null)
            Text(l10n.addAddressFirst)
          else
            _SlotGrid(
              query: (serviceId: service.id, areaId: address!.areaId!, day: _day),
              selected: draft.slot,
              onSelect: (s) => _update((d) => d.copyWith(slot: () => s, proId: () => null, useFixitTeam: false)),
            ),
        ],
      ],
    );
  }
}

class _SlotGrid extends ConsumerWidget {
  const _SlotGrid({required this.query, required this.selected, required this.onSelect});
  final SlotQuery query;
  final TimeSlot? selected;
  final ValueChanged<TimeSlot> onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return switch (ref.watch(slotsProvider(query))) {
      AsyncData(:final value) when value.isEmpty => EmptyState(
        icon: Icons.event_busy_outlined,
        title: l10n.noSlotsLeft,
        body: l10n.noSlotsLeftBody,
      ),
      AsyncData(:final value) => Column(
        children: [
          for (final s in value)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Semantics(
                selected: selected?.start == s.start,
                inMutuallyExclusiveGroup: true,
                child: FixitCard(
                  onTap: s.bookable ? () => onSelect(s) : null,
                  borderColor: selected?.start == s.start ? theme.colorScheme.primary : null,
                  color: !s.bookable
                      ? theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5)
                      : selected?.start == s.start
                      ? FixitColors.mint.withValues(alpha: 0.15)
                      : null,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(
                    children: [
                      Icon(
                        selected?.start == s.start ? Icons.radio_button_checked : Icons.radio_button_off,
                        color: s.bookable ? theme.colorScheme.primary : theme.disabledColor,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '${context.time(s.start)} – ${context.time(s.end)}',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: s.bookable ? null : theme.disabledColor,
                          ),
                        ),
                      ),
                      if (s.proCount > 0)
                        StatusPill(label: l10n.prosFree(s.proCount))
                      else if (s.teamAvailable)
                        const FixitTeamTag()
                      else
                        StatusPill(label: l10n.slotFull, foreground: theme.colorScheme.onSurfaceVariant),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      AsyncError(:final error) => ErrorRetry(error: error, onRetry: () => ref.invalidate(slotsProvider(query))),
      _ => const SkeletonList(count: 4, height: 56),
    };
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip({required this.day, required this.selected, required this.onTap});
  final DateTime day;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fg = selected ? Colors.white : theme.colorScheme.onSurface;
    return Semantics(
      selected: selected,
      button: true,
      label: context.longDate(day),
      excludeSemantics: true,
      child: Material(
        color: selected ? theme.colorScheme.primary : FixitPalette.of(context).card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: selected ? theme.colorScheme.primary : FixitColors.outlineSoft),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: SizedBox(
            width: 64,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  context.dayLabel(day).split(',').first,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(color: fg),
                ),
                Text(
                  context.digits(day.day),
                  style: theme.textTheme.titleLarge?.copyWith(color: fg, fontWeight: FontWeight.w700),
                ),
                Text(
                  context.shortDate(day).replaceAll(RegExp(r'[0-9०-९]'), '').trim(),
                  style: theme.textTheme.labelSmall?.copyWith(color: fg),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    required this.selected,
    required this.icon,
    required this.title,
    required this.body,
    required this.onTap,
  });
  final bool selected;
  final IconData icon;
  final String title;
  final String body;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: FixitCard(
        onTap: onTap,
        borderColor: selected ? theme.colorScheme.primary : null,
        color: selected ? FixitColors.mint.withValues(alpha: 0.12) : null,
        child: Row(
          children: [
            IconTile(icon: icon),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                  Text(body, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                ],
              ),
            ),
            Icon(selected ? Icons.radio_button_checked : Icons.radio_button_off, color: theme.colorScheme.primary),
          ],
        ),
      ),
    );
  }
}

/// "Service address: Home · Baneshwor [Change]" with a picker sheet.
class AddressSelector extends ConsumerWidget {
  const AddressSelector({super.key, required this.address});
  final Address? address;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final areas = ref.watch(serviceAreasProvider).value ?? const [];
    final area = areas.where((a) => a.id == address?.areaId).firstOrNull;
    return FixitCard(
      onTap: () => showAddressPicker(context, ref),
      child: Row(
        children: [
          const IconTile(icon: Icons.location_on_outlined, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: address == null
                ? Text(l10n.addAddressFirst)
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.serviceAddress,
                        style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                      Text(
                        [address!.label, ?area?.localizedName(context.lang)].join(' · '),
                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        '${address!.wardTole} · ${address!.landmark}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
          ),
          Text(l10n.change, style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.primary)),
        ],
      ),
    );
  }
}

Future<void> showAddressPicker(BuildContext context, WidgetRef ref) async {
  final l10n = context.l10n;
  final list = ref.read(myAddressesProvider).value ?? const <Address>[];
  final current = ref.read(draftAddressProvider);
  final picked = await showModalBottomSheet<String>(
    context: context,
    useRootNavigator: true,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          for (final a in list)
            RadioListTile<String>(
              value: a.id!,
              // ignore: deprecated_member_use
              groupValue: current?.id,
              // ignore: deprecated_member_use
              onChanged: (v) => Navigator.pop(context, v),
              title: Text(a.label),
              subtitle: Text('${a.wardTole} · ${a.landmark}'),
            ),
          ListTile(
            leading: const Icon(Icons.add_location_alt_outlined),
            title: Text(l10n.addNewAddress),
            onTap: () => Navigator.pop(context, '__new__'),
          ),
        ],
      ),
    ),
  );
  if (picked == null || !context.mounted) return;
  if (picked == '__new__') {
    await context.push(Routes.addressForm);
    return;
  }
  ref.read(bookingDraftProvider.notifier).update((d) => d.copyWith(addressId: picked, slot: () => null));
}

/// Shown if the app was restarted mid-flow and the draft is gone.
class _DraftLost extends StatelessWidget {
  const _DraftLost();

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: EmptyState(
          icon: Icons.restart_alt,
          title: context.l10n.bookingDraftLost,
          action: context.l10n.backToHome,
          onAction: () => context.go(Routes.home),
        ),
      ),
    ),
  );
}

class DraftLost extends StatelessWidget {
  const DraftLost({super.key});
  @override
  Widget build(BuildContext context) => const _DraftLost();
}

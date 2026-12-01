import 'dart:math' as math;

import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/fixit_ui.dart';
import '../../../common/format.dart';
import '../../../common/maps.dart';
import '../../../common/widgets.dart';
import '../../../router/app_stage.dart';
import '../../store/mock_payment.dart';
import '../booking_draft.dart';
import 'booking_steps.dart';

/// [lat]/[lng] are the customer's pinned spot, when the address has one.
typedef ProQuery = ({int serviceId, int areaId, DateTime start, DateTime end, double? lat, double? lng});

final availableProsProvider = FutureProvider.autoDispose.family<List<ProCard>, ProQuery>(
  (ref, q) => ref
      .watch(bookingRepositoryProvider)
      .availablePros(
        serviceId: q.serviceId,
        areaId: q.areaId,
        start: q.start,
        end: q.end,
        near: q.lat == null ? null : GeoPoint(q.lat!, q.lng!),
      ),
);

final earliestTeamProvider = FutureProvider.autoDispose.family<DateTime?, ProQuery>(
  (ref, q) =>
      ref.watch(bookingRepositoryProvider).earliestTeamSlot(serviceId: q.serviceId, areaId: q.areaId, from: q.start),
);

/// Admin-set values shown to the customer (e.g. cancellation fee).
/// Extra charge for urgent / ASAP bookings (admin setting `urgent_fee`).
int urgentFeeOf(Map<String, Object?>? settings) => (settings?['urgent_fee'] as num?)?.toInt() ?? 300;

final appSettingsProvider = FutureProvider<Map<String, Object?>>(
  (ref) => ref.watch(accountRepositoryProvider).appSettings(),
);

// ----------------------------------------------------------- step 4: pro ----

/// Step 4: pick a professional or let Fixit choose. If nobody independent
/// is free, there is no dead end: a Fixit Team card is offered instead.
class ChooseProScreen extends ConsumerStatefulWidget {
  const ChooseProScreen({super.key});

  @override
  ConsumerState<ChooseProScreen> createState() => _ChooseProScreenState();
}

class _ChooseProScreenState extends ConsumerState<ChooseProScreen> {
  bool _map = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final draft = ref.watch(bookingDraftProvider);
    final address = ref.watch(draftAddressProvider);
    final service = draft.service;
    final window = draft.window(DateTime.now());
    if (service == null || window == null || address?.areaId == null) return const DraftLost();

    final q = (
      serviceId: service.id,
      areaId: address!.areaId!,
      start: window.$1,
      end: window.$2,
      lat: address.lat,
      lng: address.lng,
    );
    final pros = ref.watch(availableProsProvider(q));
    void update(BookingDraft Function(BookingDraft) f) => ref.read(bookingDraftProvider.notifier).update(f);

    return FlowScaffold(
      step: 4,
      title: l10n.chooseProTitle,
      bottom: BottomDock(
        child: ActionButton(
          label: l10n.continueLabel,
          onPressed: switch (pros) {
            AsyncData(:final value) when value.isNotEmpty || draft.useFixitTeam => () => context.push(
              Routes.bookConfirm,
            ),
            _ => null,
          },
        ),
      ),
      children: [
        Text(
          draft.asap ? l10n.asapWindow(context.window(q.start, q.end)) : context.window(q.start, q.end),
          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 14),
        switch (pros) {
          AsyncData(:final value) when value.isEmpty => _FixitTeamOffer(query: q, service: service),
          AsyncData(:final value) => Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: SegmentedButton<bool>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(value: false, icon: const Icon(Icons.view_list_outlined), label: Text(l10n.listView)),
                    ButtonSegment(value: true, icon: const Icon(Icons.map_outlined), label: Text(l10n.mapView)),
                  ],
                  selected: {_map},
                  onSelectionChanged: (s) => setState(() => _map = s.first),
                ),
              ),
              const SizedBox(height: 12),
              if (_map) ...[
                _ProsMap(
                  home: address.lat != null ? GeoPoint(address.lat!, address.lng!) : _areaCentre(ref, address.areaId),
                  pros: value,
                  selectedId: draft.proId,
                  onSelect: (p) =>
                      update((d) => d.copyWith(proId: () => p.id, proName: () => p.fullName, useFixitTeam: false)),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.prosMapNote,
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 12),
                for (final p in value.where((p) => p.id == draft.proId))
                  _ProOption(
                    selected: true,
                    onTap: () {},
                    leading: PersonAvatar(name: p.fullName, photoUrl: p.avatarUrl),
                    title: p.fullName,
                    pro: p,
                    estimate: context.nprRange(service.priceMin, service.priceMax),
                    onInfo: () => context.push(Routes.proProfile(p.id), extra: true),
                  ),
              ] else ...[
                _ProOption(
                  selected: draft.proId == null && !draft.useFixitTeam,
                  onTap: () => update((d) => d.copyWith(proId: () => null, proName: () => null, useFixitTeam: false)),
                  leading: const IconTile(icon: Icons.auto_awesome),
                  title: l10n.letFixitChoose,
                  body: l10n.letFixitChooseBody,
                ),
                // Book Fixit's own employees on purpose, even when others are free.
                _TeamOption(query: q),
                for (final p in value)
                  _ProOption(
                    selected: draft.proId == p.id,
                    onTap: () =>
                        update((d) => d.copyWith(proId: () => p.id, proName: () => p.fullName, useFixitTeam: false)),
                    leading: PersonAvatar(name: p.fullName, photoUrl: p.avatarUrl),
                    title: p.fullName,
                    pro: p,
                    estimate: context.nprRange(service.priceMin, service.priceMax),
                    onInfo: () => context.push(Routes.proProfile(p.id), extra: true),
                  ),
              ],
            ],
          ),
          AsyncError(:final error) => ErrorRetry(error: error, onRetry: () => ref.invalidate(availableProsProvider(q))),
          _ => const SkeletonList(count: 3, height: 110),
        },
      ],
    );
  }
}

GeoPoint _areaCentre(WidgetRef ref, int? areaId) {
  final a = (ref.watch(serviceAreasProvider).value ?? const <ServiceArea>[]).where((a) => a.id == areaId).firstOrNull;
  return a?.lat != null ? GeoPoint(a!.lat!, a.lng!) : valleyCentre;
}

/// The customer's home and nearby pros. A pro's pin sits at their base area
/// (approximate); pros from the same area are fanned out so each can be tapped.
class _ProsMap extends StatelessWidget {
  const _ProsMap({required this.home, required this.pros, required this.selectedId, required this.onSelect});
  final GeoPoint home;
  final List<ProCard> pros;
  final String? selectedId;
  final ValueChanged<ProCard> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final placed = <(ProCard, LatLng)>[];
    final perSpot = <String, int>{};
    for (final p in pros) {
      final base = p.baseArea;
      if (base == null) continue;
      final key = '${base.lat},${base.lng}';
      final n = perSpot.update(key, (v) => v + 1, ifAbsent: () => 0);
      // ~250 m steps around a circle for pros sharing a base area.
      final angle = n * 2.4;
      final r = n == 0 ? 0.0 : 0.0025 * (1 + n ~/ 6);
      placed.add((p, LatLng(base.lat + r * math.sin(angle), base.lng + r * math.cos(angle))));
    }
    final points = [toLatLng(home), for (final (_, at) in placed) at];
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        height: 320,
        child: FlutterMap(
          options: MapOptions(
            initialCenter: toLatLng(home),
            initialZoom: 13.5,
            initialCameraFit: points.length < 2
                ? null
                : CameraFit.coordinates(coordinates: points, padding: const EdgeInsets.all(48), maxZoom: 15),
            interactionOptions: const InteractionOptions(flags: InteractiveFlag.all & ~InteractiveFlag.rotate),
          ),
          children: [
            osmTiles(),
            MarkerLayer(
              markers: [
                Marker(
                  point: toLatLng(home),
                  width: 44,
                  height: 44,
                  child: Semantics(
                    label: l10n.yourHome,
                    child: const MapPin(icon: Icons.home, color: FixitColors.ink),
                  ),
                ),
                for (final (p, at) in placed)
                  Marker(
                    point: at,
                    width: 48,
                    height: 48,
                    child: Semantics(
                      button: true,
                      selected: p.id == selectedId,
                      label: p.fullName,
                      child: GestureDetector(
                        onTap: () => onSelect(p),
                        child: Tooltip(
                          message: p.fullName,
                          child: MapPin(
                            icon: Icons.handyman,
                            color: p.id == selectedId
                                ? FixitColors.primary
                                : FixitColors.primary.withValues(alpha: 0.75),
                            selected: p.id == selectedId,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            osmAttribution(),
          ],
        ),
      ),
    );
  }
}

class _ProOption extends StatelessWidget {
  const _ProOption({
    required this.selected,
    required this.onTap,
    required this.leading,
    required this.title,
    this.body,
    this.pro,
    this.estimate,
    this.onInfo,
  });
  final bool selected;
  final VoidCallback onTap;
  final Widget leading;
  final String title;
  final String? body;
  final ProCard? pro;
  final String? estimate;
  final VoidCallback? onInfo;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final p = pro;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        selected: selected,
        inMutuallyExclusiveGroup: true,
        child: FixitCard(
          onTap: onTap,
          borderColor: selected ? theme.colorScheme.primary : null,
          color: selected ? FixitColors.mint.withValues(alpha: 0.12) : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  leading,
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                        if (body != null)
                          Text(
                            body!,
                            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                          ),
                        if (p != null) ...[
                          const SizedBox(height: 4),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              RatingPill(rating: p.ratingAvg, count: p.ratingCount),
                              Text(l10n.jobsDone(p.jobsCompleted), style: theme.textTheme.bodySmall),
                              if (p.distanceKm != null)
                                Text(
                                  '· ${l10n.kmAway(context.digits(p.distanceKm!.toStringAsFixed(1)))}',
                                  style: theme.textTheme.bodySmall,
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  Icon(
                    selected ? Icons.radio_button_checked : Icons.radio_button_off,
                    color: theme.colorScheme.primary,
                  ),
                ],
              ),
              if (p != null) ...[
                const SizedBox(height: 10),
                BadgeRow(badges: p.badges),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.estimate(estimate ?? ''),
                        style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.primary),
                      ),
                    ),
                    TextButton(onPressed: onInfo, child: Text(l10n.viewProfile)),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Verification badges as small chips.
class BadgeRow extends StatelessWidget {
  const BadgeRow({super.key, required this.badges});
  final List<VerificationBadge> badges;

  @override
  Widget build(BuildContext context) {
    if (badges.isEmpty) return const SizedBox.shrink();
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final b in badges)
          StatusPill(
            label: badgeLabel(context, b.type),
            icon: Icons.verified,
            foreground: FixitColors.primary,
            background: FixitColors.primary.withValues(alpha: 0.08),
          ),
      ],
    );
  }
}

String badgeLabel(BuildContext context, BadgeType t) => switch (t) {
  BadgeType.idVerified => context.l10n.badgeId,
  BadgeType.tradeCertified => context.l10n.badgeTrade,
  BadgeType.policeCleared => context.l10n.badgePolice,
  BadgeType.backgroundChecked => context.l10n.badgeBackground,
};

/// "Fixit Team will handle it" card (no independent pro is free).
/// Picks the Fixit Team for this booking. The team's earliest free slot
/// replaces the chosen time when it differs (as on the team offer card).
void _chooseTeam(WidgetRef ref, ProQuery query, DateTime start) {
  ref
      .read(bookingDraftProvider.notifier)
      .update(
        (d) => d.copyWith(
          useFixitTeam: true,
          proId: () => null,
          proName: () => null,
          asap: d.asap || start == query.start ? d.asap : false,
          slot: d.asap || start == query.start
              ? null
              : () => TimeSlot(start: start, end: start.add(const Duration(hours: 2)), teamAvailable: true),
        ),
      );
}

/// "Fixit Team (our own staff)" in the list of pros.
class _TeamOption extends ConsumerWidget {
  const _TeamOption({required this.query});
  final ProQuery query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final draft = ref.watch(bookingDraftProvider);
    final earliest = ref.watch(earliestTeamProvider(query)).value;
    if (earliest == null) return const SizedBox.shrink(); // no team member free soon
    return _ProOption(
      selected: draft.useFixitTeam,
      onTap: () => _chooseTeam(ref, query, earliest),
      leading: const IconTile(icon: Icons.shield),
      title: l10n.fixitTeamOption,
      body: l10n.fixitTeamOptionBody('${context.dayLabel(earliest)}, ${context.time(earliest)}'),
    );
  }
}

class _FixitTeamOffer extends ConsumerWidget {
  const _FixitTeamOffer({required this.query, required this.service});
  final ProQuery query;
  final Service service;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final draft = ref.watch(bookingDraftProvider);
    final earliest = ref.watch(earliestTeamProvider(query));
    final price = service.fixitTeamPrice != null
        ? context.npr(service.fixitTeamPrice!)
        : context.nprRange(service.priceMin, service.priceMax);

    return FixitCard(
      borderColor: draft.useFixitTeam ? theme.colorScheme.primary : FixitColors.primary.withValues(alpha: 0.3),
      color: FixitColors.mint.withValues(alpha: 0.12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const IconTile(icon: Icons.shield),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l10n.fixitTeamWillHandle,
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(l10n.fixitTeamWillHandleBody),
          const SizedBox(height: 12),
          SummaryRow(label: l10n.priceLabel, value: price),
          SummaryRow(label: l10n.warrantyLabel, value: l10n.fixitTeamWarranty),
          switch (earliest) {
            AsyncData(:final value) => SummaryRow(
              label: l10n.earliestVisit,
              value: value == null ? l10n.noTeamThisWeek : '${context.dayLabel(value)}, ${context.time(value)}',
            ),
            _ => const LinearProgressIndicator(),
          },
          const SizedBox(height: 14),
          if (earliest.value != null)
            ActionButton(
              label: draft.useFixitTeam ? l10n.fixitTeamAccepted : l10n.acceptFixitTeam,
              onPressed: () {
                _chooseTeam(ref, query, earliest.value!);
                context.push(Routes.bookConfirm);
              },
            ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(onPressed: () => context.pop(), child: Text(l10n.pickAnotherTime)),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------- step 5: confirm ----

/// Step 5: summary, address, estimate, payment method, voucher and the
/// cancellation policy, then "Confirm booking".
class ConfirmBookingScreen extends ConsumerStatefulWidget {
  const ConfirmBookingScreen({super.key});

  @override
  ConsumerState<ConfirmBookingScreen> createState() => _ConfirmBookingScreenState();
}

class _ConfirmBookingScreenState extends ConsumerState<ConfirmBookingScreen> {
  bool _busy = false;

  Future<void> _confirm(BookingDraft draft, Address address, PaymentMethod payment) async {
    setState(() => _busy = true);
    final repo = ref.read(bookingRepositoryProvider);
    final created = await guarded(
      context,
      () => repo.createBooking(
        BookingRequest(
          serviceId: draft.service!.id,
          addressId: address.id!,
          asap: draft.asap,
          start: draft.slot?.start,
          urgent: draft.urgent,
          chips: draft.chips,
          description: draft.description,
          payment: payment,
          proId: draft.proId,
          useFixitTeam: draft.useFixitTeam,
          voucherId: draft.voucherId,
        ),
      ),
    );
    if (created != null && draft.photos.isNotEmpty && mounted) {
      // The booking exists even if a photo upload fails; say so and go on.
      final ok = await guarded(context, () async {
        await repo.uploadBookingPhotos(created.id, draft.photos);
        return true;
      });
      if (ok == null && mounted) showSnack(context, context.l10n.photosNotUploaded);
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (created == null) return;
    ref
      ..invalidate(myBookingsProvider)
      ..invalidate(myVouchersProvider)
      ..invalidate(popularServicesProvider);
    ref.read(bookingDraftProvider.notifier).reset();
    context.go(Routes.bookDone, extra: created);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final draft = ref.watch(bookingDraftProvider);
    final address = ref.watch(draftAddressProvider);
    final service = draft.service;
    final window = draft.window(DateTime.now());
    if (service == null || window == null) return const DraftLost();

    final preferred = ref.watch(accountDetailsProvider).value?.preferredPayment ?? PaymentMethod.cash;
    final payment = draft.payment ?? preferred;
    final now = DateTime.now();
    final vouchers = (ref.watch(myVouchersProvider).value ?? const <Voucher>[])
        .where((v) => v.usable(now) && v.fitsBooking(service.categoryId))
        .toList();
    final voucher = vouchers.where((v) => v.id == draft.voucherId).firstOrNull;
    final fee = (ref.watch(appSettingsProvider).value?['cancellation_fee'] as num?)?.toInt() ?? 200;
    final min = draft.useFixitTeam && service.fixitTeamPrice != null ? service.fixitTeamPrice! : service.priceMin;
    final max = draft.useFixitTeam && service.fixitTeamPrice != null ? service.fixitTeamPrice! : service.priceMax;
    final discount = voucher?.discountFor(min) ?? 0;
    final urgentFee = draft.urgent || draft.asap ? urgentFeeOf(ref.watch(appSettingsProvider).value) : 0;

    return FlowScaffold(
      step: 5,
      title: l10n.reviewConfirm,
      bottom: BottomDock(
        child: ActionButton(
          label: l10n.confirmBooking,
          busy: _busy,
          onPressed: address == null ? null : () => _confirm(draft, address, payment),
        ),
      ),
      children: [
        FixitCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                service.localizedName(context.lang),
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              _Line(
                icon: Icons.schedule,
                text: draft.asap
                    ? l10n.asapWindow(context.window(window.$1, window.$2))
                    : '${context.window(window.$1, window.$2)}\n${l10n.bsLabel(context.bs(window.$1))}',
              ),
              _Line(
                icon: draft.useFixitTeam ? Icons.shield_outlined : Icons.person_outline,
                text: draft.useFixitTeam ? l10n.fixitTeamBadgeLong : draft.proName ?? l10n.letFixitChoose,
              ),
              if (draft.chips.isNotEmpty || draft.description.isNotEmpty)
                _Line(
                  icon: Icons.notes,
                  text: [
                    if (draft.chips.isNotEmpty) draft.chips.join(', '),
                    if (draft.description.isNotEmpty) draft.description,
                  ].join('\n'),
                ),
              if (draft.photos.isNotEmpty)
                _Line(icon: Icons.photo_outlined, text: l10n.photosAttached(draft.photos.length)),
              if (draft.urgent || draft.asap)
                _Line(
                  icon: Icons.bolt,
                  text: '${l10n.urgentToday} · ${l10n.urgentFeeExtra(context.npr(urgentFee))}',
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AddressSelector(address: address),
        const SizedBox(height: 16),
        Text(l10n.paymentMethod, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        PaymentMethodPicker(
          value: payment,
          cashLabel: l10n.cashAfterJob,
          onChanged: (m) => ref.read(bookingDraftProvider.notifier).update((d) => d.copyWith(payment: m)),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            l10n.payAfterJobNote,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ),
        if (vouchers.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(l10n.voucher, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          FixitCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final v in [null, ...vouchers])
                  RadioListTile<String?>(
                    value: v?.id,
                    // ignore: deprecated_member_use
                    groupValue: draft.voucherId,
                    // ignore: deprecated_member_use
                    onChanged: (id) =>
                        ref.read(bookingDraftProvider.notifier).update((d) => d.copyWith(voucherId: () => id)),
                    title: Text(
                      v == null
                          ? l10n.noVoucher
                          : v.fullValue
                          ? l10n.freeServiceUpTo(context.npr(v.value))
                          : l10n.voucherOff(context.npr(v.value)),
                    ),
                    subtitle: v == null ? null : Text(v.code),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
        FixitCard(
          color: FixitPalette.of(context).panel,
          child: Column(
            children: [
              SummaryRow(label: l10n.estimatedCost, value: context.nprRange(min, max)),
              if (urgentFee > 0) SummaryRow(label: l10n.urgentFee, value: '+ ${context.npr(urgentFee)}'),
              if (discount > 0)
                SummaryRow(label: l10n.voucher, value: '− ${context.npr(discount)}', valueColor: FixitColors.primary),
              const Divider(height: 16),
              SummaryRow(
                label: l10n.youPayAfterJob,
                value: context.nprRange(
                  (min + urgentFee - discount).clamp(0, 1 << 31),
                  (max + urgentFee - discount).clamp(0, 1 << 31),
                ),
                bold: true,
              ),
              const SizedBox(height: 4),
              Text(l10n.finalPriceNote, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
        const SizedBox(height: 12),
        FixitCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.policy_outlined, color: theme.colorScheme.primary),
              const SizedBox(width: 10),
              Expanded(child: Text(l10n.cancellationPolicy(context.npr(fee)), style: theme.textTheme.bodySmall)),
            ],
          ),
        ),
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: Theme.of(context).colorScheme.onSurfaceVariant),
        const SizedBox(width: 8),
        Expanded(child: Text(text)),
      ],
    ),
  );
}

// ------------------------------------------------------------- done ---------

/// Confirmation: booking ID and what happens next.
class BookingDoneScreen extends StatelessWidget {
  const BookingDoneScreen({super.key, required this.created});
  final BookingCreated? created;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final c = created;
    if (c == null) return const DraftLost();
    final steps = c.fixitTeam
        ? [l10n.nextTeam1, l10n.nextTeam2, l10n.nextCommon3]
        : [l10n.nextMarket1, l10n.nextMarket2, l10n.nextCommon3];
    return Scaffold(
      body: FixitBackdrop(
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
                  children: [
                    Center(
                      child: Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: FixitColors.mint.withValues(alpha: 0.5),
                        ),
                        child: const Icon(Icons.check_rounded, size: 56, color: FixitColors.primary),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Semantics(
                      header: true,
                      child: Text(
                        l10n.bookingConfirmedTitle,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: StatusPill(label: l10n.bookingId(c.ref), icon: Icons.confirmation_number_outlined),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${context.dayLabel(c.start)}, ${context.time(c.start)}',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium,
                    ),
                    if (c.fixitTeam) ...[const SizedBox(height: 12), const Center(child: FixitTeamTag(long: true))],
                    const SizedBox(height: 24),
                    Text(
                      l10n.whatHappensNext,
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    for (var i = 0; i < steps.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              radius: 13,
                              backgroundColor: FixitColors.primary,
                              child: Text(
                                context.digits(i + 1),
                                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(child: Text(steps[i])),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              BottomDock(
                child: Column(
                  children: [
                    ActionButton(
                      label: l10n.viewBooking,
                      onPressed: () {
                        context.go(Routes.bookings);
                        context.push(Routes.booking(c.id));
                      },
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(onPressed: () => context.go(Routes.home), child: Text(l10n.backToHome)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------- pro profile --------

/// Full profile: bio, skills, verification details (what and when),
/// reviews and warranty policy.
class ProProfileScreen extends ConsumerWidget {
  const ProProfileScreen({super.key, required this.proId, this.selectable = false});
  final String proId;
  final bool selectable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final profile = ref.watch(proProfileProvider(proId));
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(title: l10n.proProfile),
            Expanded(
              child: switch (profile) {
                AsyncData(:final value) when value == null => EmptyState(
                  icon: Icons.person_off_outlined,
                  title: l10n.proUnavailable,
                ),
                AsyncData(:final value) => ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  children: [
                    FixitCard(
                      child: Column(
                        children: [
                          PersonAvatar(name: value!.card.fullName, size: 80, fixitTeam: value.card.isFixitTeam),
                          const SizedBox(height: 10),
                          Text(
                            value.card.fullName,
                            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          if (value.card.isFixitTeam) ...[const SizedBox(height: 6), const FixitTeamTag(long: true)],
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _Stat(value: value.card.ratingAvg.toStringAsFixed(1), label: l10n.ratingShort),
                              _Stat(value: '${value.card.jobsCompleted}', label: l10n.jobsShort),
                              _Stat(value: '${value.card.experienceYears}', label: l10n.yearsShort),
                              _Stat(value: '${value.acceptanceRate.round()}%', label: l10n.acceptShort),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if ((value.bio ?? '').isNotEmpty) ...[
                      const SizedBox(height: 16),
                      SectionTitle(title: l10n.about),
                      Text(value.bio!),
                    ],
                    const SizedBox(height: 16),
                    SectionTitle(title: l10n.skillsAreas),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final s in value.skills) Chip(label: Text(localized(s.$1, s.$2, context.lang))),
                        for (final a in value.areas)
                          Chip(
                            avatar: const Icon(Icons.place_outlined, size: 16),
                            label: Text(localized(a.$1, a.$2, context.lang)),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SectionTitle(title: l10n.verificationDetails, subtitle: l10n.verificationDetailsBody),
                    const SizedBox(height: 6),
                    FixitCard(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          for (final t in BadgeType.values)
                            () {
                              final b = value.card.badges.where((x) => x.type == t).firstOrNull;
                              return ListTile(
                                leading: Icon(
                                  b == null ? Icons.remove_circle_outline : Icons.verified,
                                  color: b == null ? theme.disabledColor : FixitColors.primary,
                                ),
                                title: Text(badgeLabel(context, t)),
                                subtitle: Text(
                                  b == null
                                      ? l10n.notChecked
                                      : [
                                          l10n.checkedOn(b.checkedAt == null ? '' : context.longDate(b.checkedAt!)),
                                          if (b.referenceNo != null) l10n.idRef(b.referenceNo!),
                                        ].join(' · '),
                                ),
                              );
                            }(),
                        ],
                      ),
                    ),
                    if ((value.warrantyPolicy ?? '').isNotEmpty) ...[
                      const SizedBox(height: 16),
                      SectionTitle(title: l10n.warrantyPolicy),
                      FixitCard(
                        color: FixitColors.mint.withValues(alpha: 0.12),
                        child: Row(
                          children: [
                            const Icon(Icons.shield_outlined, color: FixitColors.primary),
                            const SizedBox(width: 10),
                            Expanded(child: Text(value.warrantyPolicy!)),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    SectionTitle(title: l10n.reviewsCount(value.card.ratingCount)),
                    if (value.reviews.isEmpty) Text(l10n.noReviewsYet),
                    for (final r in value.reviews)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: FixitCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  StarRow(rating: r.rating),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      '${r.reviewer} · ${localized(r.serviceName, r.serviceNameNe, context.lang)}',
                                      style: theme.textTheme.labelMedium,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (r.verified) StatusPill(label: l10n.verifiedReview, icon: Icons.verified),
                                ],
                              ),
                              if ((r.body ?? '').isNotEmpty) ...[const SizedBox(height: 6), Text(r.body!)],
                              if (r.tags.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Wrap(
                                  spacing: 6,
                                  children: [
                                    for (final t in r.tags)
                                      Text('#${reviewTagLabel(context, t)}', style: theme.textTheme.labelSmall),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
                AsyncError(:final error) => ErrorRetry(
                  error: error,
                  onRetry: () => ref.invalidate(proProfileProvider(proId)),
                ),
                _ => const Padding(padding: EdgeInsets.all(16), child: SkeletonList()),
              },
            ),
            if (selectable && profile.value != null)
              BottomDock(
                child: ActionButton(
                  label: l10n.choosePro(profile.value!.card.firstName),
                  onPressed: () {
                    ref
                        .read(bookingDraftProvider.notifier)
                        .update((d) => d.copyWith(proId: () => proId, proName: () => profile.value!.card.fullName));
                    context.pop();
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(
        context.digits(value),
        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      ),
      Text(label, style: Theme.of(context).textTheme.labelSmall),
    ],
  );
}

class StarRow extends StatelessWidget {
  const StarRow({super.key, required this.rating, this.size = 16});
  final int rating;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: context.l10n.ratingLabel('$rating'),
    excludeSemantics: true,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          Icon(
            i <= rating ? Icons.star_rounded : Icons.star_outline_rounded,
            size: size,
            color: const Color(0xFFB7791F),
          ),
      ],
    ),
  );
}

String reviewTagLabel(BuildContext context, String tag) => switch (tag) {
  'on_time' => context.l10n.tagOnTime,
  'clean_work' => context.l10n.tagCleanWork,
  'fair_price' => context.l10n.tagFairPrice,
  'polite' => context.l10n.tagPolite,
  _ => tag,
};

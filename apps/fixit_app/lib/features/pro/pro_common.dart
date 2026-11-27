import 'dart:async';
import 'dart:math' as math;

import 'package:fixit_core/fixit_core.dart';
import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/format.dart';
import '../../common/widgets.dart';
import '../../router/app_stage.dart';
import '../home/presentation/home_widgets.dart';

/// Where a job is: the customer's place (if they typed one) and its area.
String jobPlace(BuildContext context, ProJob j) =>
    [if (j.locality?.isNotEmpty ?? false) j.locality!, localized(j.areaName, j.areaNameNe, context.lang)].join(', ');

/// Re-reads everything the pro app shows (after an action or a Realtime ping).
void refreshPro(WidgetRef ref, {String? jobId}) {
  ref
    ..invalidate(proDashboardProvider)
    ..invalidate(proRequestsProvider)
    ..invalidate(proJobsProvider)
    ..invalidate(proClaimsProvider)
    ..invalidate(proEarningsProvider);
  if (jobId != null) ref.invalidate(proJobProvider(jobId));
}

/// Figma header: avatar, "Fixit Pro [PRO]", "Namaste, Ram", bell.
class ProHeader extends ConsumerWidget {
  const ProHeader({super.key, this.actions = const []});
  final List<Widget> actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final profile = ref.watch(currentProfileProvider).value;
    final dash = ref.watch(proDashboardProvider).value;
    return Row(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            PersonAvatar(
              name: profile?.fullName ?? '',
              size: 44,
              fixitTeam: dash?.isFixitTeam ?? false,
              photoUrl: profile?.avatarUrl,
            ),
            if (dash != null && dash.approved && !dash.isFixitTeam)
              Positioned(
                right: -2,
                bottom: -2,
                child: Container(
                  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                  child: Icon(
                    Icons.verified,
                    size: 16,
                    color: theme.colorScheme.primary,
                    semanticLabel: l10n.verifiedAccount,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(l10n.fixitPro, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(width: 6),
                  StatusPill(
                    label: dash?.isFixitTeam ?? false ? l10n.teamTag : l10n.proTag,
                    foreground: FixitColors.onMint,
                    background: FixitColors.mint.withValues(alpha: 0.6),
                  ),
                ],
              ),
              Text(
                l10n.greeting(profile?.firstName ?? ''),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
        ...actions.map((a) => Padding(padding: const EdgeInsets.only(left: 6), child: a)),
        const SizedBox(width: 6),
        const NotificationBell(),
      ],
    );
  }
}

String payoutText(BuildContext context, ProJob j) {
  if (j.recordTotal != null) return context.npr(j.recordTotal! - (j.recordCommission ?? 0));
  if (j.isWarrantyRevisit) return context.l10n.freeRevisit;
  if (j.fixitTeam) return context.l10n.salaried;
  return context.nprRange(j.payoutMin, j.payoutMax);
}

String rejectReasonLabel(BuildContext context, String? code) => switch (code) {
  'too_far' => context.l10n.reasonTooFar,
  'busy' => context.l10n.reasonBusy,
  'not_my_skill' => context.l10n.reasonNotMySkill,
  'other' => context.l10n.reasonOther,
  _ => context.l10n.statusExpired,
};

/// A job/request card (Figma "Customer Requests" cards).
class ProJobCard extends StatelessWidget {
  const ProJobCard({super.key, required this.job, this.footer, this.status, this.highlight = false});
  final ProJob job;
  final Widget? footer;
  final Widget? status;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final j = job;
    return FixitCard(
      padding: EdgeInsets.zero,
      borderColor: highlight ? FixitColors.primary.withValues(alpha: 0.5) : null,
      onTap: () => context.push(Routes.proJob(j.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (highlight) Container(height: 4, color: FixitColors.primary),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PersonAvatar(name: j.customer.fullName, size: 44),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            j.customer.firstName,
                            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          Text(
                            j.customer.jobs > 0 ? l10n.customerJobs(j.customer.jobs) : l10n.newCustomer,
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    ?status,
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: FixitPalette.of(context).panel,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          IconTile(icon: categoryIcon(j.categoryIcon), size: 36),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  localized(j.serviceName, j.serviceNameNe, context.lang),
                                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                Text(
                                  [
                                    localized(j.categoryName, j.categoryNameNe, context.lang),
                                    if (j.urgent) l10n.urgentTag,
                                    if (j.isWarrantyRevisit) l10n.warrantyRevisitTag,
                                  ].join(' · '),
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                j.recordTotal != null ? l10n.earned : l10n.payout,
                                style: theme.textTheme.labelSmall,
                              ),
                              Text(
                                payoutText(context, j),
                                textAlign: TextAlign.end,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const Divider(height: 18),
                      Row(
                        children: [
                          Icon(Icons.schedule, size: 16, color: theme.colorScheme.primary),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              context.window(j.scheduledStart, j.scheduledEnd),
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                          if (j.distanceKm != null) ...[
                            Icon(Icons.near_me_outlined, size: 14, color: theme.colorScheme.primary),
                            const SizedBox(width: 4),
                            Text(
                              l10n.kmAway(context.digits(j.distanceKm!.toStringAsFixed(1))),
                              style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.primary),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                if ((j.problemText ?? '').isNotEmpty || j.chips.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    [
                      if (j.chips.isNotEmpty) j.chips.join(', '),
                      if ((j.problemText ?? '').isNotEmpty) '“${j.problemText}”',
                    ].join(' · '),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic),
                  ),
                ],
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(Icons.place_outlined, size: 16, color: theme.colorScheme.onSurfaceVariant),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        j.address == null
                            ? '${jobPlace(context, j)} (${j.landmark})'
                            : '${j.address!.wardTole}, ${jobPlace(context, j)} (${j.address!.landmark})',
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
                if (footer != null) ...[const SizedBox(height: 12), footer!],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Status label for a job, from the professional's side.
String proStatusLabel(BuildContext context, BookingStatus s) {
  final l10n = context.l10n;
  return switch (s) {
    BookingStatus.accepted => l10n.proStatusScheduled,
    BookingStatus.onTheWay => l10n.statusOnTheWay,
    BookingStatus.arrived => l10n.statusArrived,
    BookingStatus.inProgress => l10n.statusInProgress,
    BookingStatus.completed || BookingStatus.closed => l10n.statusCompleted,
    BookingStatus.awaitingDispatch => l10n.handedBack,
    BookingStatus.cancelledByCustomer => l10n.cancelledByCustomer,
    BookingStatus.cancelledByPro => l10n.handedBack,
    BookingStatus.disputed => l10n.statusDisputed,
    _ => l10n.statusRequested,
  };
}

Widget proStatusPill(BuildContext context, BookingStatus s) => StatusPill(
  label: proStatusLabel(context, s),
  dot: true,
  foreground: switch (s) {
    BookingStatus.cancelledByCustomer ||
    BookingStatus.cancelledByPro ||
    BookingStatus.awaitingDispatch => FixitColors.error,
    BookingStatus.disputed => const Color(0xFF8A5300),
    _ => FixitColors.primary,
  },
);

/// Label for the next-step button on a live job.
String nextStepLabel(BuildContext context, BookingStatus next) => switch (next) {
  BookingStatus.onTheWay => context.l10n.startTravel,
  BookingStatus.arrived => context.l10n.markArrived,
  BookingStatus.inProgress => context.l10n.startWork,
  _ => context.l10n.completeJob,
};

// ------------------------------------------------------ location sharing ----

/// Sends the pro's position every ~10 s while a job is "on the way", and
/// stops as soon as nothing is on the way (privacy: section 8).
///
/// On an emulator or a phone outside the Kathmandu Valley, real GPS would put
/// the pin on another continent, so the position is simulated: it starts at
/// the pro's base area and moves towards the customer.
class LocationSharer {
  LocationSharer(this._repo);
  final ProRepository _repo;
  Timer? _timer;
  String? _bookingId;
  GeoPoint? _sim;
  bool _asked = false;

  static bool _inValley(Position p) =>
      p.latitude > 27.4 && p.latitude < 27.9 && p.longitude > 85.1 && p.longitude < 85.6;

  void sync(ProJob? travelling) {
    if (travelling == null) return stop();
    if (_bookingId == travelling.id && _timer != null) return;
    stop();
    _bookingId = travelling.id;
    _sim = travelling.base ?? travelling.areaCenter;
    _tick(travelling);
    _timer = Timer.periodic(const Duration(seconds: 10), (_) => _tick(travelling));
  }

  Future<void> _tick(ProJob job) async {
    final dest = job.destination;
    GeoPoint? here;
    try {
      var perm = await Geolocator.checkPermission();
      // Ask once per trip; never nag every tick.
      if (perm == LocationPermission.denied && !_asked) {
        _asked = true;
        perm = await Geolocator.requestPermission();
      }
      final allowed = perm == LocationPermission.always || perm == LocationPermission.whileInUse;
      if (allowed && await Geolocator.isLocationServiceEnabled()) {
        final p = await Geolocator.getCurrentPosition(
          // Android's own location manager: no Google "location accuracy"
          // settings dialog popping up every 10 seconds.
          locationSettings: defaultTargetPlatform == TargetPlatform.android
              ? AndroidSettings(forceLocationManager: true, timeLimit: const Duration(seconds: 8))
              : const LocationSettings(accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 8)),
        );
        if (_inValley(p)) here = GeoPoint(p.latitude, p.longitude);
      }
    } on Object {
      // No GPS (emulator, permission denied): fall back to simulation.
    }
    if (here == null && _sim != null && dest != null) {
      // Move ~10% of the remaining way each tick.
      final s = _sim!;
      _sim = GeoPoint(s.lat + (dest.lat - s.lat) * 0.1, s.lng + (dest.lng - s.lng) * 0.1);
      here = _sim;
    }
    if (here == null) return;
    try {
      await _repo.shareLocation(job.id, here.lat, here.lng);
    } on Object {
      // Not on the way any more (the server refuses), or offline: try again next tick.
    }
  }

  void stop() {
    _asked = false;
    _timer?.cancel();
    _timer = null;
    _bookingId = null;
  }

  static double distanceKm(GeoPoint a, GeoPoint b) {
    double rad(double d) => d * math.pi / 180;
    final dLat = rad(b.lat - a.lat);
    final dLng = rad(b.lng - a.lng);
    final h =
        math.pow(math.sin(dLat / 2), 2) + math.cos(rad(a.lat)) * math.cos(rad(b.lat)) * math.pow(math.sin(dLng / 2), 2);
    return 2 * 6371 * math.asin(math.sqrt(h));
  }
}

final locationSharerProvider = Provider<LocationSharer>((ref) {
  final sharer = LocationSharer(ref.watch(proRepositoryProvider));
  ref.onDispose(sharer.stop);
  return sharer;
});

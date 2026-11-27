import 'dart:async';
import 'dart:math' as math;

import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/fixit_ui.dart';
import '../../../common/format.dart';
import '../../../common/photo_picker.dart';
import '../../../common/widgets.dart';
import '../../booking/presentation/booking_finish.dart';
import 'booking_widgets.dart';

// ------------------------------------------------------------ tracking ------

/// Rough ETA from straight-line distance at Kathmandu traffic speed (~18
/// km/h), at least 2 minutes.
int etaMinutes(GeoPoint from, GeoPoint to) {
  const r = 6371.0;
  double rad(double d) => d * math.pi / 180;
  final dLat = rad(to.lat - from.lat);
  final dLng = rad(to.lng - from.lng);
  final a =
      math.pow(math.sin(dLat / 2), 2) +
      math.cos(rad(from.lat)) * math.cos(rad(to.lat)) * math.pow(math.sin(dLng / 2), 2);
  final km = 2 * r * math.asin(math.sqrt(a));
  return math.max(2, (km / 18 * 60).round());
}

/// Live map while the professional is on the way. Their location arrives
/// through Realtime (the pro's phone sends it every ~10 s); tracking stops
/// once they arrive.
class TrackingScreen extends ConsumerWidget {
  const TrackingScreen({super.key, required this.bookingId});
  final String bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    ref.listen(bookingChangesProvider, (_, _) => ref.invalidate(bookingDetailProvider(bookingId)));
    final b = ref.watch(bookingDetailProvider(bookingId)).value;

    final home = b?.address?.lat != null ? GeoPoint(b!.address!.lat!, b.address!.lng!) : b?.areaCenter;
    final pro = b?.location;
    final tracking = b?.status == BookingStatus.onTheWay;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(title: l10n.liveTracking, subtitle: b?.ref),
            Expanded(
              child: b == null
                  ? const Center(child: CircularProgressIndicator())
                  : Stack(
                      children: [
                        if (home != null)
                          FlutterMap(
                            options: MapOptions(
                              initialCenter: LatLng(home.lat, home.lng),
                              initialZoom: 14.5,
                              initialCameraFit: pro == null
                                  ? null
                                  : CameraFit.coordinates(
                                      coordinates: [LatLng(home.lat, home.lng), LatLng(pro.lat, pro.lng)],
                                      padding: const EdgeInsets.fromLTRB(64, 64, 64, 280),
                                    ),
                            ),
                            children: [
                              TileLayer(
                                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                userAgentPackageName: 'np.fixit.app',
                              ),
                              MarkerLayer(
                                markers: [
                                  Marker(
                                    point: LatLng(home.lat, home.lng),
                                    width: 44,
                                    height: 44,
                                    child: Semantics(
                                      label: l10n.yourHome,
                                      child: const _Pin(icon: Icons.home, color: FixitColors.ink),
                                    ),
                                  ),
                                  if (pro != null && tracking)
                                    Marker(
                                      point: LatLng(pro.lat, pro.lng),
                                      width: 44,
                                      height: 44,
                                      child: Semantics(
                                        label: b.pro?.fullName ?? '',
                                        child: const _Pin(icon: Icons.two_wheeler, color: FixitColors.primary),
                                      ),
                                    ),
                                ],
                              ),
                              const RichAttributionWidget(
                                attributions: [TextSourceAttribution('OpenStreetMap contributors')],
                              ),
                            ],
                          )
                        else
                          Center(child: Text(l10n.mapUnavailable)),
                        Positioned(
                          left: 12,
                          right: 12,
                          bottom: 12,
                          child: FixitCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Row(
                                  children: [
                                    Expanded(child: BookingStatusPill(status: b.status)),
                                    if (tracking && pro != null && home != null)
                                      Text(
                                        l10n.etaMinutes(context.digits(etaMinutes(pro, home))),
                                        style: theme.textTheme.titleMedium?.copyWith(
                                          fontWeight: FontWeight.w800,
                                          color: theme.colorScheme.primary,
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  !tracking
                                      ? l10n.trackingStopped
                                      : pro == null
                                      ? l10n.waitingForLocation
                                      : l10n.lastUpdated(context.time(pro.updatedAt ?? DateTime.now())),
                                  style: theme.textTheme.bodySmall,
                                ),
                                if (b.pro != null) ...[const SizedBox(height: 10), ProContactCard(booking: b)],
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Pin extends StatelessWidget {
  const _Pin({required this.icon, required this.color});
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: color,
      shape: BoxShape.circle,
      border: Border.all(color: Colors.white, width: 3),
      boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 8)],
    ),
    child: Icon(icon, color: Colors.white, size: 20),
  );
}

// ---------------------------------------------------------------- chat ------

final _messagesProvider = StreamProvider.autoDispose.family<List<ChatMessage>, String>(
  (ref, conversationId) => ref.watch(chatRepositoryProvider).messages(conversationId),
);

/// Per-booking chat: text and photos, read receipts, a safety banner, and
/// read-only once the booking is closed.
class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key, required this.bookingId, this.forPro = false});
  final String bookingId;

  /// The professional's side of the same chat (header shows the customer).
  final bool forPro;

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _text = TextEditingController();
  bool _sending = false;
  int _seen = 0;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send(String conversationId) async {
    final body = _text.text.trim();
    if (body.isEmpty) return;
    setState(() => _sending = true);
    final ok = await guarded(context, () async {
      await ref.read(chatRepositoryProvider).send(conversationId, body);
      return true;
    });
    if (!mounted) return;
    setState(() => _sending = false);
    if (ok == true) _text.clear();
  }

  Future<void> _sendPhoto(String conversationId) async {
    final photos = await PhotoPicker.pick(context, max: 1);
    if (photos.isEmpty || !mounted) return;
    setState(() => _sending = true);
    await guarded(
      context,
      () => ref.read(chatRepositoryProvider).sendPhoto(conversationId, widget.bookingId, photos.first),
    );
    if (mounted) setState(() => _sending = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    // Same chat, two sides: the header comes from whichever view we have.
    final ({String? conversationId, String title, String subtitle, BookingStatus status})? booking;
    if (widget.forPro) {
      final j = ref.watch(proJobProvider(widget.bookingId)).value;
      booking = j == null
          ? null
          : (
              conversationId: j.conversationId,
              title: j.customer.fullName,
              subtitle: '${j.ref} · ${localized(j.serviceName, j.serviceNameNe, context.lang)}',
              status: j.status,
            );
    } else {
      final b = ref.watch(bookingDetailProvider(widget.bookingId)).value;
      booking = b == null
          ? null
          : (
              conversationId: b.conversationId,
              title: b.pro?.fullName ?? l10n.chat,
              subtitle: '${b.ref} · ${localized(b.serviceName, b.serviceNameNe, context.lang)}',
              status: b.status,
            );
    }
    final conversationId = booking?.conversationId;
    final myId = ref.watch(chatRepositoryProvider).myId;
    final messages = conversationId == null ? null : ref.watch(_messagesProvider(conversationId));
    final readOnly =
        booking != null && const {BookingStatus.closed, BookingStatus.cancelledByCustomer}.contains(booking.status);

    // Mark the other side's messages as read when new ones arrive.
    final list = messages?.value ?? const <ChatMessage>[];
    if (conversationId != null && list.length != _seen) {
      _seen = list.length;
      if (list.any((m) => m.senderId != myId && m.readAt == null)) {
        unawaited(ref.read(chatRepositoryProvider).markRead(conversationId).catchError((_) {}));
      }
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(title: booking?.title ?? l10n.chat, subtitle: booking?.subtitle),
            Container(
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: FixitColors.mint.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.shield_outlined, size: 18, color: FixitColors.onMint),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(l10n.chatSafety, style: theme.textTheme.bodySmall?.copyWith(color: FixitColors.onMint)),
                  ),
                ],
              ),
            ),
            Expanded(
              child: switch (messages) {
                null =>
                  booking == null
                      ? const Center(child: CircularProgressIndicator())
                      : EmptyState(icon: Icons.chat_bubble_outline, title: l10n.chatNotOpen),
                AsyncData(:final value) when value.isEmpty => EmptyState(
                  icon: Icons.chat_bubble_outline,
                  title: l10n.noMessages,
                ),
                AsyncData(:final value) => ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.all(16),
                  itemCount: value.length,
                  itemBuilder: (context, i) {
                    final m = value[value.length - 1 - i];
                    return _Bubble(message: m, mine: m.senderId == myId);
                  },
                ),
                AsyncError() => ErrorRetry(onRetry: () => ref.invalidate(_messagesProvider(conversationId!))),
                _ => const Center(child: CircularProgressIndicator()),
              },
            ),
            if (readOnly)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(l10n.chatReadOnly, textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
              )
            else if (conversationId != null)
              BottomDock(
                child: Row(
                  children: [
                    IconButton(
                      tooltip: l10n.sendPhoto,
                      onPressed: _sending ? null : () => _sendPhoto(conversationId),
                      icon: const Icon(Icons.photo_camera_outlined),
                    ),
                    Expanded(
                      child: TextField(
                        controller: _text,
                        minLines: 1,
                        maxLines: 4,
                        maxLength: 2000,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _send(conversationId),
                        decoration: InputDecoration(hintText: l10n.typeMessage, counterText: ''),
                      ),
                    ),
                    const SizedBox(width: 6),
                    IconButton.filled(
                      tooltip: l10n.send,
                      onPressed: _sending ? null : () => _send(conversationId),
                      icon: const Icon(Icons.send),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Bubble extends ConsumerWidget {
  const _Bubble({required this.message, required this.mine});
  final ChatMessage message;
  final bool mine;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final fg = mine ? Colors.white : theme.colorScheme.onSurface;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.75),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
        decoration: BoxDecoration(
          color: mine ? FixitColors.primary : FixitPalette.of(context).card,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(mine ? 16 : 4),
            bottomRight: Radius.circular(mine ? 4 : 16),
          ),
          border: mine ? null : Border.all(color: FixitColors.outlineSoft),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (message.photoPath != null)
              FutureBuilder<String?>(
                future: ref.read(chatRepositoryProvider).photoUrl(message.photoPath!).catchError((_) => null),
                builder: (context, snap) => ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: snap.data == null
                      ? const SizedBox(width: 160, height: 120, child: Center(child: Icon(Icons.photo_outlined)))
                      : Image.network(snap.data!, width: 200, fit: BoxFit.cover, semanticLabel: l10n.chatPhoto),
                ),
              ),
            if ((message.body ?? '').isNotEmpty)
              Align(
                alignment: Alignment.centerLeft,
                widthFactor: 1,
                child: Text(message.body!, style: theme.textTheme.bodyMedium?.copyWith(color: fg)),
              ),
            const SizedBox(height: 2),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  context.time(message.createdAt),
                  style: theme.textTheme.labelSmall?.copyWith(color: fg.withValues(alpha: 0.75)),
                ),
                if (mine) ...[
                  const SizedBox(width: 4),
                  Semantics(
                    label: message.readAt == null ? l10n.sent : l10n.read,
                    child: Icon(
                      message.readAt == null ? Icons.done : Icons.done_all,
                      size: 14,
                      color: fg.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// -------------------------------------------------------------- review ------

/// Rate 1–5 stars, tags, optional text. A verified review earns points.
class ReviewScreen extends ConsumerStatefulWidget {
  const ReviewScreen({super.key, required this.bookingId});
  final String bookingId;

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen> {
  int _rating = 0;
  final _tags = <String>{};
  final _text = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _busy = true);
    final pts = await guarded(
      context,
      () => ref
          .read(bookingRepositoryProvider)
          .submitReview(bookingId: widget.bookingId, rating: _rating, tags: _tags.toList(), body: _text.text),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (pts == null) return;
    ref
      ..invalidate(bookingDetailProvider(widget.bookingId))
      ..invalidate(myBookingsProvider)
      ..invalidate(myRecordsProvider)
      ..invalidate(rewardsSummaryProvider);
    showSnack(context, context.l10n.reviewThanks(context.digits(pts)));
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final b = ref.watch(bookingDetailProvider(widget.bookingId)).value;
    const tags = ['on_time', 'clean_work', 'fair_price', 'polite'];
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(title: l10n.rateJob),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  if (b?.pro != null)
                    Center(
                      child: PersonAvatar(
                        name: b!.pro!.fullName,
                        size: 72,
                        fixitTeam: b.pro!.isFixitTeam,
                        photoUrl: b.pro!.avatarUrl,
                      ),
                    ),
                  const SizedBox(height: 10),
                  Text(
                    l10n.howWasJob(b?.pro?.firstName ?? ''),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 1; i <= 5; i++)
                        IconButton(
                          tooltip: l10n.starsLabel(i),
                          iconSize: 40,
                          onPressed: () => setState(() => _rating = i),
                          icon: Icon(
                            i <= _rating ? Icons.star_rounded : Icons.star_outline_rounded,
                            color: const Color(0xFFB7791F),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final t in tags)
                        FilterChip(
                          label: Text(reviewTagLabel(context, t)),
                          selected: _tags.contains(t),
                          onSelected: (on) => setState(() => on ? _tags.add(t) : _tags.remove(t)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _text,
                    maxLines: 4,
                    maxLength: 1000,
                    decoration: InputDecoration(hintText: l10n.reviewHint),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.stars_outlined, color: FixitColors.primary, size: 18),
                      const SizedBox(width: 6),
                      Expanded(child: Text(l10n.reviewPointsNote, style: theme.textTheme.bodySmall)),
                    ],
                  ),
                ],
              ),
            ),
            BottomDock(
              child: ActionButton(label: l10n.submitReview, busy: _busy, onPressed: _rating == 0 ? null : _submit),
            ),
          ],
        ),
      ),
    );
  }
}

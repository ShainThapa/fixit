import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import 'fixit_ui.dart';
import 'widgets.dart';

/// Shared map pieces. Tiles come from OpenStreetMap (free, no API key); the
/// attribution their tile policy requires is shown on every map.

/// Centre of Kathmandu, used when nothing better is known.
const valleyCentre = GeoPoint(27.7041, 85.3145);

/// Fixit only serves the Kathmandu Valley.
bool inValley(GeoPoint p) => p.lat > 27.4 && p.lat < 27.9 && p.lng > 85.1 && p.lng < 85.6;

LatLng toLatLng(GeoPoint p) => LatLng(p.lat, p.lng);

Widget osmTiles() =>
    TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'np.fixit.app');

Widget osmAttribution() =>
    const RichAttributionWidget(attributions: [TextSourceAttribution('OpenStreetMap contributors')]);

/// Round map pin with an icon (home, pro, ...).
class MapPin extends StatelessWidget {
  const MapPin({super.key, required this.icon, required this.color, this.selected = false});
  final IconData icon;
  final Color color;
  final bool selected;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: color,
      shape: BoxShape.circle,
      border: Border.all(color: selected ? FixitColors.mint : Colors.white, width: selected ? 4 : 3),
      boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 8)],
    ),
    child: Icon(icon, color: Colors.white, size: 20),
  );
}

/// The device's position, asking for permission if needed. Null when it is
/// denied, switched off or unavailable.
Future<GeoPoint?> currentPosition() async {
  try {
    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
    if (perm != LocationPermission.always && perm != LocationPermission.whileInUse) return null;
    if (!await Geolocator.isLocationServiceEnabled()) return null;
    final p = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 10)),
    );
    return GeoPoint(p.latitude, p.longitude);
  } on Object {
    return null;
  }
}

/// Looks up the device's position; tests override it (there is no GPS there).
final locateDeviceProvider = Provider<Future<GeoPoint?> Function()>((_) => currentPosition);

/// A small map that only shows (no panning), e.g. as a preview in a form.
class MiniMap extends StatelessWidget {
  const MiniMap({super.key, required this.center, this.markers = const [], this.height = 160, this.zoom = 16});
  final GeoPoint center;
  final List<Marker> markers;
  final double height;
  final double zoom;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(14),
    child: SizedBox(
      height: height,
      child: FlutterMap(
        // A new key when the centre moves, so the preview follows the pin.
        key: ValueKey('${center.lat},${center.lng}'),
        options: MapOptions(
          initialCenter: toLatLng(center),
          initialZoom: zoom,
          interactionOptions: const InteractionOptions(flags: InteractiveFlag.none),
        ),
        children: [
          osmTiles(),
          MarkerLayer(markers: markers),
          osmAttribution(),
        ],
      ),
    ),
  );
}

/// Full-screen "drop a pin" picker. The pin stays in the middle and the
/// customer moves the map under it. Pops with the chosen [GeoPoint].
class LocationPickerScreen extends StatefulWidget {
  const LocationPickerScreen({super.key, required this.start, this.zoom = 16});
  final GeoPoint start;
  final double zoom;

  static Future<GeoPoint?> open(BuildContext context, {required GeoPoint start, double zoom = 16}) =>
      Navigator.of(context, rootNavigator: true).push<GeoPoint>(
        MaterialPageRoute(
          builder: (_) => LocationPickerScreen(start: start, zoom: zoom),
        ),
      );

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  final _map = MapController();
  late GeoPoint _centre = widget.start;
  bool _locating = false;

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  Future<void> _useMyLocation() async {
    setState(() => _locating = true);
    final here = await currentPosition();
    if (!mounted) return;
    setState(() => _locating = false);
    if (here == null) return showSnack(context, context.l10n.locationNotFound);
    if (!inValley(here)) return showSnack(context, context.l10n.locationOutsideValley);
    _map.move(toLatLng(here), 18);
    setState(() => _centre = here);
  }

  void _confirm() {
    if (!inValley(_centre)) return showSnack(context, context.l10n.locationOutsideValley);
    Navigator.of(context).pop(_centre);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = Theme.of(context).colorScheme.primary;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(title: l10n.pinLocationTitle, subtitle: l10n.dragMapHint),
            Expanded(
              child: Stack(
                children: [
                  FlutterMap(
                    mapController: _map,
                    options: MapOptions(
                      initialCenter: toLatLng(widget.start),
                      initialZoom: widget.zoom,
                      minZoom: 11,
                      maxZoom: 19,
                      interactionOptions: const InteractionOptions(
                        flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                      ),
                      onPositionChanged: (camera, _) =>
                          _centre = GeoPoint(camera.center.latitude, camera.center.longitude),
                    ),
                    children: [osmTiles(), osmAttribution()],
                  ),
                  // The pin's tip sits on the map centre.
                  IgnorePointer(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 48),
                        child: Semantics(
                          label: l10n.exactLocation,
                          child: Icon(Icons.location_on, size: 48, color: primary),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 12,
                    top: 12,
                    child: FilledButton.tonalIcon(
                      onPressed: _locating ? null : _useMyLocation,
                      icon: _locating
                          ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.my_location),
                      label: Text(l10n.useMyLocation),
                    ),
                  ),
                ],
              ),
            ),
            BottomDock(
              child: ActionButton(label: l10n.confirmLocation, arrow: false, onPressed: _confirm),
            ),
          ],
        ),
      ),
    );
  }
}

/// Map preview of the pinned spot, or a prompt to pin it.
class PinCard extends StatelessWidget {
  const PinCard({super.key, required this.pin, required this.onPick, required this.onRemove, this.body});
  final GeoPoint? pin;

  /// Line under "Pin on map"; defaults to the customer wording.
  final String? body;
  final VoidCallback onPick;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final p = pin;
    if (p == null) {
      return FixitCard(
        onTap: onPick,
        child: Row(
          children: [
            const IconTile(icon: Icons.add_location_alt_outlined),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.pinOnMap, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                  Text(
                    body ?? l10n.pinExactLocationBody,
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right),
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GestureDetector(
          onTap: onPick,
          child: MiniMap(
            center: p,
            zoom: 17,
            markers: [
              Marker(
                point: toLatLng(p),
                width: 44,
                height: 44,
                child: Semantics(
                  label: l10n.exactLocation,
                  child: const MapPin(icon: Icons.home, color: FixitColors.ink),
                ),
              ),
            ],
          ),
        ),
        // Wrap, not Row: both buttons don't fit side by side on narrow cards.
        Wrap(
          children: [
            TextButton.icon(
              onPressed: onPick,
              icon: const Icon(Icons.edit_location_alt_outlined),
              label: Text(l10n.changePin),
            ),
            TextButton.icon(onPressed: onRemove, icon: const Icon(Icons.delete_outline), label: Text(l10n.removePin)),
          ],
        ),
      ],
    );
  }
}

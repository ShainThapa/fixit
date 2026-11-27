import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'format.dart';

/// "Your place": the customer types any place name (Dhapakhel, Kupondole...).
/// Known places and the service areas themselves are suggested; picking one
/// fills in its service area. For a place Fixit doesn't know yet, they pick
/// the nearest service area once, because matching pros needs one.
class PlaceField extends ConsumerStatefulWidget {
  const PlaceField({
    super.key,
    required this.district,
    this.initialPlace,
    this.initialAreaId,
    required this.onChanged,
  });

  final District district;
  final String? initialPlace;
  final int? initialAreaId;

  /// The place as typed, and its service area (null until known).
  final void Function(String place, int? areaId) onChanged;

  @override
  ConsumerState<PlaceField> createState() => _PlaceFieldState();
}

/// Suggestions: the service areas themselves and the named places in them.
List<_Place> _placeOptions(List<ServiceArea> areas, List<Locality> localities, String lang) {
  final areaNames = {for (final a in areas) a.id: a.localizedName(lang)};
  return [
    for (final a in areas)
      _Place(label: a.localizedName(lang), areaId: a.id, search: '${a.name} ${a.nameNe ?? ''}'.toLowerCase()),
    for (final l in localities)
      if (areaNames.containsKey(l.areaId))
        _Place(
          label: l.localizedName(lang),
          areaId: l.areaId,
          areaName: areaNames[l.areaId],
          search: '${l.name} ${l.nameNe ?? ''}'.toLowerCase(),
        ),
  ]..sort((a, b) => a.label.compareTo(b.label));
}

/// The suggestion [q] (lowercased) names exactly, in English or Nepali.
_Place? _exactMatch(List<_Place> places, String q) =>
    places.where((p) => p.label.toLowerCase() == q || p.search.split(' ').contains(q)).firstOrNull;

class _Place {
  const _Place({required this.label, required this.areaId, this.areaName, required this.search});
  final String label;
  final int areaId;

  /// The service area this place is in; null when the place is an area itself.
  final String? areaName;

  /// English and Nepali names, lowercased, for matching what is typed.
  final String search;
}

class _PlaceFieldState extends ConsumerState<PlaceField> {
  late final _controller = TextEditingController(text: widget.initialPlace ?? '');
  final _focus = FocusNode();

  /// Area of the suggestion the typed text matches.
  int? _matched;

  /// Area picked by hand for a place Fixit doesn't know.
  int? _nearest;
  bool _prefilled = false;

  @override
  void initState() {
    super.initState();
    _matched = widget.initialAreaId;
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _typed(String text, List<_Place> places) {
    final q = text.trim().toLowerCase();
    final exact = _exactMatch(places, q);
    setState(() => _matched = q.isEmpty ? null : exact?.areaId);
    widget.onChanged(text.trim(), _matched ?? _nearest);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final lang = context.lang;
    final areas = (ref.watch(serviceAreasProvider).value ?? const <ServiceArea>[])
        .where((a) => a.district == widget.district)
        .toList();
    final localities = (ref.watch(localitiesProvider).value ?? const <Locality>[])
        .where((l) => l.district == widget.district)
        .toList();
    final places = _placeOptions(areas, localities, lang);

    // An older address saved before place names: show its area's name.
    // Set after this frame: changing the text notifies the form, which must
    // not happen during build.
    if (!_prefilled && _controller.text.isEmpty && widget.initialAreaId != null && areas.isNotEmpty) {
      _prefilled = true;
      final name = areas.where((a) => a.id == widget.initialAreaId).firstOrNull?.localizedName(lang) ?? '';
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _controller.text.isEmpty) setState(() => _controller.text = name);
      });
    }

    final unknownPlace = _controller.text.trim().isNotEmpty && _matched == null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RawAutocomplete<_Place>(
          textEditingController: _controller,
          focusNode: _focus,
          displayStringForOption: (p) => p.label,
          optionsBuilder: (value) {
            final q = value.text.trim().toLowerCase();
            if (q.isEmpty) return const Iterable<_Place>.empty();
            return places.where((p) => p.search.contains(q) || p.label.toLowerCase().contains(q)).take(8);
          },
          onSelected: (p) {
            setState(() {
              _matched = p.areaId;
              _nearest = null;
            });
            widget.onChanged(p.label, p.areaId);
          },
          fieldViewBuilder: (context, controller, focus, onSubmit) => TextFormField(
            key: const ValueKey('place'),
            controller: controller,
            focusNode: focus,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              hintText: l10n.placeHint,
              prefixIcon: const Icon(Icons.place_outlined, size: 20),
            ),
            validator: (v) => (v ?? '').trim().isEmpty ? l10n.fieldRequired : null,
            onChanged: (v) => _typed(v, places),
            onFieldSubmitted: (_) => onSubmit(),
          ),
          optionsViewBuilder: (context, onSelected, options) => Align(
            alignment: Alignment.topLeft,
            child: Material(
              elevation: 4,
              borderRadius: BorderRadius.circular(FixitRadius.control),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 280, maxWidth: 420),
                child: ListView(
                  padding: EdgeInsets.zero,
                  shrinkWrap: true,
                  children: [
                    for (final p in options)
                      ListTile(
                        dense: true,
                        leading: Icon(p.areaName == null ? Icons.map_outlined : Icons.place_outlined, size: 20),
                        title: Text(p.label),
                        subtitle: Text(p.areaName == null ? l10n.serviceAreaTag : l10n.placeInArea(p.areaName!)),
                        onTap: () => onSelected(p),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (_matched != null && _controller.text.trim().isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            l10n.placeInArea(areas.where((a) => a.id == _matched).firstOrNull?.localizedName(lang) ?? ''),
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.primary),
          ),
        ],
        if (unknownPlace) ...[
          const SizedBox(height: 10),
          DropdownButtonFormField<int>(
            key: ValueKey('nearestArea-${widget.district}'),
            initialValue: areas.any((a) => a.id == _nearest) ? _nearest : null,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.nearestAreaLabel, helperText: l10n.nearestAreaHelp, helperMaxLines: 3),
            items: [for (final a in areas) DropdownMenuItem(value: a.id, child: Text(a.localizedName(lang)))],
            validator: (v) => v == null ? l10n.fieldRequired : null,
            onChanged: (v) {
              setState(() => _nearest = v);
              widget.onChanged(_controller.text.trim(), v);
            },
          ),
        ],
      ],
    );
  }
}

/// The places a pro works in: type each one and add it. Known places and
/// service areas are suggested from all three districts; a place Fixit
/// doesn't know is added with the nearest service area picked by hand.
class PlacesPicker extends ConsumerStatefulWidget {
  const PlacesPicker({super.key, required this.places, required this.onChanged});
  final List<ProPlace> places;
  final ValueChanged<List<ProPlace>> onChanged;

  @override
  ConsumerState<PlacesPicker> createState() => _PlacesPickerState();
}

class _PlacesPickerState extends ConsumerState<PlacesPicker> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  int? _nearest;

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _add(String name, int areaId) {
    final clean = name.trim();
    if (clean.isEmpty) return;
    if (!widget.places.any((p) => p.name.toLowerCase() == clean.toLowerCase())) {
      widget.onChanged([...widget.places, ProPlace(name: clean, areaId: areaId)]);
    }
    setState(() {
      _controller.clear();
      _nearest = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final lang = context.lang;
    final areas = ref.watch(serviceAreasProvider).value ?? const <ServiceArea>[];
    final localities = ref.watch(localitiesProvider).value ?? const <Locality>[];
    final options = _placeOptions(areas, localities, lang);
    String areaName(int id) => areas.where((a) => a.id == id).firstOrNull?.localizedName(lang) ?? '';
    String areaLabel(int id) {
      final a = areas.where((a) => a.id == id).firstOrNull;
      return a == null ? '' : '${a.localizedName(lang)}, ${a.district.label(l10n)}';
    }

    final typed = _controller.text.trim();
    final unknown = typed.isNotEmpty && _exactMatch(options, typed.toLowerCase()) == null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.places.isEmpty)
          Text(l10n.noPlacesYet, style: theme.textTheme.bodySmall)
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final p in widget.places)
                InputChip(
                  avatar: const Icon(Icons.place_outlined, size: 16),
                  // "Dhapakhel · Satdobato"; an area added as itself shows once.
                  label: Text(p.name.toLowerCase() == areaName(p.areaId).toLowerCase()
                      ? p.name
                      : '${p.name} · ${areaName(p.areaId)}'),
                  onDeleted: () => widget.onChanged([...widget.places]..remove(p)),
                ),
            ],
          ),
        const SizedBox(height: 10),
        RawAutocomplete<_Place>(
          textEditingController: _controller,
          focusNode: _focus,
          displayStringForOption: (p) => p.label,
          optionsBuilder: (value) {
            final q = value.text.trim().toLowerCase();
            if (q.isEmpty) return const Iterable<_Place>.empty();
            return options.where((p) => p.search.contains(q) || p.label.toLowerCase().contains(q)).take(8);
          },
          onSelected: (p) => _add(p.label, p.areaId),
          fieldViewBuilder: (context, controller, focus, onSubmit) => TextField(
            key: const ValueKey('proPlace'),
            controller: controller,
            focusNode: focus,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              hintText: l10n.placeHint,
              prefixIcon: const Icon(Icons.add_location_alt_outlined, size: 20),
            ),
            onChanged: (_) => setState(() {}),
            onSubmitted: (v) {
              final exact = _exactMatch(options, v.trim().toLowerCase());
              if (exact != null) _add(exact.label, exact.areaId);
            },
          ),
          optionsViewBuilder: (context, onSelected, opts) => Align(
            alignment: Alignment.topLeft,
            child: Material(
              elevation: 4,
              borderRadius: BorderRadius.circular(FixitRadius.control),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 280, maxWidth: 420),
                child: ListView(
                  padding: EdgeInsets.zero,
                  shrinkWrap: true,
                  children: [
                    for (final p in opts)
                      ListTile(
                        dense: true,
                        leading: Icon(p.areaName == null ? Icons.map_outlined : Icons.place_outlined, size: 20),
                        title: Text(p.label),
                        subtitle: Text(areaLabel(p.areaId)),
                        onTap: () => onSelected(p),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (unknown) ...[
          const SizedBox(height: 10),
          DropdownButtonFormField<int>(
            key: const ValueKey('proPlaceNearest'),
            initialValue: _nearest,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.nearestAreaLabel, helperText: l10n.nearestAreaHelp, helperMaxLines: 3),
            items: [for (final a in areas) DropdownMenuItem(value: a.id, child: Text(areaLabel(a.id)))],
            onChanged: (v) => setState(() => _nearest = v),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              onPressed: _nearest == null ? null : () => _add(typed, _nearest!),
              icon: const Icon(Icons.add),
              label: Text(l10n.addPlace),
            ),
          ),
        ],
      ],
    );
  }
}

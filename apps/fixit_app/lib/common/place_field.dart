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

  List<_Place> _places(List<ServiceArea> areas, List<Locality> localities, String lang) {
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

  void _typed(String text, List<_Place> places) {
    final q = text.trim().toLowerCase();
    final exact = places.where((p) => p.label.toLowerCase() == q || p.search.split(' ').contains(q)).firstOrNull;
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
    final places = _places(areas, localities, lang);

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

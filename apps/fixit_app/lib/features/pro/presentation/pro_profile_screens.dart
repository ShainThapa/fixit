import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/fixit_ui.dart';
import '../../../common/format.dart';
import '../../../common/photo_picker.dart';
import '../../../common/place_field.dart';
import '../../../common/widgets.dart';
import '../../../router/app_stage.dart';
import '../../booking/presentation/booking_finish.dart' show badgeLabel;
import '../pro_common.dart';

String docLabel(BuildContext context, DocumentType t) => switch (t) {
  DocumentType.citizenshipFront => context.l10n.docCitizenshipFront,
  DocumentType.citizenshipBack => context.l10n.docCitizenshipBack,
  DocumentType.tradeCertificate => context.l10n.docTradeCertificate,
  DocumentType.policeClearance => context.l10n.docPoliceClearance,
  DocumentType.selfie => context.l10n.docSelfie,
};

// -------------------------------------------------------- setup form --------

/// Trades, service areas, experience, bio and warranty policy. Used in the
/// verification flow and in "Edit pro profile".
class _SetupForm extends ConsumerStatefulWidget {
  const _SetupForm({required this.setup, required this.onSaved, required this.saveLabel});
  final ProSetup setup;
  final VoidCallback onSaved;
  final String saveLabel;

  @override
  ConsumerState<_SetupForm> createState() => _SetupFormState();
}

class _SetupFormState extends ConsumerState<_SetupForm> {
  late final Set<int> _cats = {...widget.setup.categoryIds};
  late final Set<int> _services = {...widget.setup.serviceIds};
  /// Set once the area names are loaded (see [initialPlaces]).
  List<ProPlace>? _places;
  late String? _avatar = widget.setup.avatarUrl;
  late AreaChangeRequest? _areaRequest = widget.setup.latestAreaRequest;
  bool _uploading = false;
  late int _years = widget.setup.experienceYears;
  late final _bio = TextEditingController(text: widget.setup.bio ?? '');
  late final _policy = TextEditingController(text: widget.setup.warrantyPolicy ?? '');
  bool _busy = false;

  @override
  void dispose() {
    _bio.dispose();
    _policy.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    if (_cats.isEmpty) return showSnack(context, l10n.pickTrade);
    final areas = ref.read(serviceAreasProvider).value ?? const <ServiceArea>[];
    final places = _places ?? initialPlaces(widget.setup.places, widget.setup.areaIds, areas, context.lang);
    if (!widget.setup.approved && places.isEmpty) return showSnack(context, l10n.addAtLeastOnePlace);
    // Services of trades the pro unticked don't count.
    final allServices = ref.read(allServicesProvider).value ?? const <Service>[];
    final serviceIds = {
      for (final s in allServices)
        if (_services.contains(s.id) && _cats.contains(s.categoryId)) s.id,
    };
    setState(() => _busy = true);
    final ok = await guarded(context, () async {
      await ref
          .read(proRepositoryProvider)
          .saveSetup(
            bio: _bio.text,
            experienceYears: _years,
            warrantyPolicy: _policy.text,
            categoryIds: _cats,
            serviceIds: serviceIds,
            // Verified pros change places through an admin-approved request.
            places: widget.setup.approved ? null : places,
          );
      return true;
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok == true) {
      ref.invalidate(proSetupProvider);
      widget.onSaved();
    }
  }

  Future<void> _pickPhoto() async {
    final photos = await PhotoPicker.pick(context, max: 1);
    if (photos.isEmpty || !mounted) return;
    setState(() => _uploading = true);
    final url = await guarded(context, () => ref.read(proRepositoryProvider).uploadAvatar(photos.first));
    if (!mounted) return;
    setState(() {
      _uploading = false;
      if (url != null) _avatar = url;
    });
    if (url != null) {
      ref.invalidate(currentProfileProvider);
      showSnack(context, context.l10n.photoUpdated);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final categories = ref.watch(categoriesProvider).value ?? const <Category>[];
    final services = ref.watch(allServicesProvider).value ?? const <Service>[];
    final areas = ref.watch(serviceAreasProvider).value ?? const <ServiceArea>[];

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              FixitCard(
                child: Row(
                  children: [
                    PersonAvatar(
                      name: ref.watch(currentProfileProvider).value?.fullName ?? '',
                      size: 56,
                      photoUrl: _avatar,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l10n.profilePhoto,
                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    if (_uploading)
                      const SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 2))
                    else
                      TextButton.icon(
                        onPressed: _pickPhoto,
                        icon: const Icon(Icons.photo_camera_outlined),
                        label: Text(l10n.changePhoto),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SectionTitle(title: l10n.yourTrades, subtitle: l10n.yourTradesBody),
              const SizedBox(height: 4),
              Text(l10n.servicesYouDoBody, style: theme.textTheme.bodySmall),
              const SizedBox(height: 8),
              for (final c in categories) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Semantics(
                    checked: _cats.contains(c.id),
                    child: FixitCard(
                      onTap: () => setState(() => _cats.contains(c.id) ? _cats.remove(c.id) : _cats.add(c.id)),
                      borderColor: _cats.contains(c.id) ? theme.colorScheme.primary : null,
                      color: _cats.contains(c.id) ? FixitColors.mint.withValues(alpha: 0.12) : null,
                      child: Row(
                        children: [
                          IconTile(icon: categoryIcon(c.icon), size: 40),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  c.localizedName(context.lang),
                                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                Text(
                                  services
                                      .where((s) => s.categoryId == c.id)
                                      .map((s) => s.localizedName(context.lang))
                                      .join(', '),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            _cats.contains(c.id) ? Icons.check_box : Icons.check_box_outline_blank,
                            color: theme.colorScheme.primary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                // Specific services inside a ticked trade (none ticked = all).
                if (_cats.contains(c.id))
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 0, 0, 12),
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final s in services.where((s) => s.categoryId == c.id))
                          FilterChip(
                            label: Text(s.localizedName(context.lang)),
                            selected: _services.contains(s.id),
                            onSelected: (on) => setState(() => on ? _services.add(s.id) : _services.remove(s.id)),
                          ),
                      ],
                    ),
                  ),
              ],
              const SizedBox(height: 12),
              SectionTitle(title: l10n.placesYouCover, subtitle: l10n.serviceAreasBody),
              if (widget.setup.approved)
                _LockedAreas(
                  setup: widget.setup,
                  request: _areaRequest,
                  areas: areas,
                  // Kept in this form's state so unsaved edits above survive.
                  onRequested: (r) => setState(() => _areaRequest = r),
                )
              else ...[
                const SizedBox(height: 4),
                Text(l10n.placesYouCoverBody, style: theme.textTheme.bodySmall),
                const SizedBox(height: 8),
                PlacesPicker(
                  places: _places ?? initialPlaces(widget.setup.places, widget.setup.areaIds, areas, context.lang),
                  onChanged: (p) => setState(() => _places = p),
                ),
              ],
              const SizedBox(height: 16),
              FixitCard(
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.yearsExperience,
                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    QtyStepper(value: _years, min: 0, max: 60, onChanged: (v) => setState(() => _years = v)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              LabeledField(
                label: l10n.aboutYou,
                child: TextField(
                  controller: _bio,
                  maxLines: 3,
                  maxLength: 1000,
                  decoration: InputDecoration(hintText: l10n.aboutYouHint),
                ),
              ),
              const SizedBox(height: 8),
              LabeledField(
                label: l10n.warrantyPolicy,
                child: TextField(
                  controller: _policy,
                  maxLines: 2,
                  decoration: InputDecoration(hintText: l10n.warrantyPolicyHint),
                ),
              ),
            ],
          ),
        ),
        BottomDock(
          child: ActionButton(label: widget.saveLabel, busy: _busy, onPressed: _save),
        ),
      ],
    );
  }
}

/// The pro's places, or for a pro set up before places existed, one place
/// per service area (named after the area). Empty until area names load.
List<ProPlace> initialPlaces(List<ProPlace> places, Set<int> areaIds, List<ServiceArea> areas, String lang) {
  if (places.isNotEmpty) return [...places];
  return [
    for (final id in areaIds)
      if (areas.where((a) => a.id == id).firstOrNull case final a?) ProPlace(name: a.localizedName(lang), areaId: id),
  ];
}

/// A verified pro's areas: read-only, with the state of their last change
/// request and a button to ask for a new one.
class _LockedAreas extends StatelessWidget {
  const _LockedAreas({required this.setup, required this.request, required this.areas, required this.onRequested});
  final ProSetup setup;
  final AreaChangeRequest? request;
  final List<ServiceArea> areas;
  final ValueChanged<AreaChangeRequest> onRequested;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final request = this.request;
    String name(int id) => areas.where((a) => a.id == id).firstOrNull?.localizedName(context.lang) ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Text(l10n.areasLockedBody, style: theme.textTheme.bodySmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final p in initialPlaces(setup.places, setup.areaIds, areas, context.lang))
              Chip(
                avatar: Icon(p.areaId == setup.baseAreaId ? Icons.home_outlined : Icons.place_outlined, size: 16),
                label: Text(p.name == name(p.areaId) ? p.name : '${p.name} · ${name(p.areaId)}'),
              ),
          ],
        ),
        if (request != null && request.status != 'approved') ...[
          const SizedBox(height: 10),
          FixitCard(
            color: (request.isPending ? FixitColors.warning : theme.colorScheme.error).withValues(alpha: 0.08),
            child: Row(
              children: [
                Icon(
                  request.isPending ? Icons.hourglass_top : Icons.info_outline,
                  color: request.isPending ? FixitColors.warning : theme.colorScheme.error,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        request.isPending ? l10n.areaChangePending : l10n.areaChangeRejected,
                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        request.isPending
                            ? (request.places.isEmpty ? request.areaIds.map(name) : request.places.map((p) => p.name))
                                .join(', ')
                            : (request.adminNote ?? ''),
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () async {
            final sent = await Navigator.of(context).push(
              MaterialPageRoute<AreaChangeRequest>(builder: (_) => AreaChangeScreen(setup: setup, request: request)),
            );
            if (sent != null) onRequested(sent);
          },
          icon: const Icon(Icons.edit_location_alt_outlined),
          label: Text(l10n.requestAreaChange),
        ),
      ],
    );
  }
}

/// Pick new service areas and send them for admin approval.
class AreaChangeScreen extends ConsumerStatefulWidget {
  const AreaChangeScreen({super.key, required this.setup, this.request});
  final ProSetup setup;

  /// The latest request; a pending one is edited instead of the live areas.
  final AreaChangeRequest? request;

  @override
  ConsumerState<AreaChangeScreen> createState() => _AreaChangeScreenState();
}

class _AreaChangeScreenState extends ConsumerState<AreaChangeScreen> {
  late final bool _editingPending = widget.request?.isPending ?? false;
  /// Null until the pro edits; until then the current (or pending) places.
  List<ProPlace>? _places;
  List<ProPlace> _initial(List<ServiceArea> areas) => _editingPending
      ? initialPlaces(widget.request!.places, widget.request!.areaIds, areas, context.lang)
      : initialPlaces(widget.setup.places, widget.setup.areaIds, areas, context.lang);
  late int? _base = _editingPending ? widget.request!.baseAreaId : widget.setup.baseAreaId;
  final _note = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final l10n = context.l10n;
    final places = _places ?? _initial(ref.read(serviceAreasProvider).value ?? const <ServiceArea>[]);
    if (places.isEmpty) return showSnack(context, l10n.addAtLeastOnePlace);
    final areaIds = {for (final p in places) p.areaId};
    final base = areaIds.contains(_base) ? _base! : areaIds.first;
    setState(() => _busy = true);
    final ok = await guarded(context, () async {
      await ref
          .read(proRepositoryProvider)
          .requestAreaChange(places: places, baseAreaId: base, note: _note.text.trim());
      return true;
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok == true) {
      showSnack(context, l10n.areaChangeSent);
      Navigator.of(context).pop(
        AreaChangeRequest(
          id: '',
          areaIds: areaIds,
          baseAreaId: base,
          places: places,
          status: 'pending',
          createdAt: DateTime.now(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final areas = ref.watch(serviceAreasProvider).value ?? const <ServiceArea>[];
    final places = _places ?? _initial(areas);
    final picked = areas.where((a) => places.any((p) => p.areaId == a.id)).toList();
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(title: l10n.areaChangeTitle, subtitle: l10n.areaChangeBody),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                children: [
                  Text(l10n.placesYouCoverBody, style: theme.textTheme.bodySmall),
                  const SizedBox(height: 8),
                  PlacesPicker(places: places, onChanged: (p) => setState(() => _places = p)),
                  const SizedBox(height: 16),
                  if (picked.isNotEmpty)
                    LabeledField(
                      label: l10n.baseAreaLabel,
                      child: DropdownButtonFormField<int>(
                        key: ValueKey(picked.length),
                        initialValue: picked.any((a) => a.id == _base) ? _base : picked.first.id,
                        isExpanded: true,
                        items: [
                          for (final a in picked)
                            DropdownMenuItem(value: a.id, child: Text(a.localizedName(context.lang))),
                        ],
                        onChanged: (v) => setState(() => _base = v),
                      ),
                    ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _note,
                    maxLines: 2,
                    maxLength: 500,
                    decoration: InputDecoration(hintText: l10n.areaChangeNoteHint),
                  ),
                ],
              ),
            ),
            BottomDock(child: ActionButton(label: l10n.sendRequest, busy: _busy, onPressed: _send)),
          ],
        ),
      ),
    );
  }
}

// -------------------------------------------------------- verification ------

/// Verification flow: what you need → trades & areas → documents → submit.
class VerificationScreen extends ConsumerStatefulWidget {
  const VerificationScreen({super.key});

  @override
  ConsumerState<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends ConsumerState<VerificationScreen> {
  int _step = 0;
  bool _busy = false;
  DocumentType? _uploading;

  Future<void> _upload(DocumentType t) async {
    final photos = await PhotoPicker.pick(context, max: 1);
    if (photos.isEmpty || !mounted) return;
    setState(() => _uploading = t);
    await guarded(context, () => ref.read(proRepositoryProvider).uploadDocument(t, photos.first));
    if (!mounted) return;
    setState(() => _uploading = null);
    ref.invalidate(proSetupProvider);
  }

  Future<void> _submit() async {
    setState(() => _busy = true);
    final ok = await guarded(context, () async {
      await ref.read(proRepositoryProvider).submitVerification();
      return true;
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok != true) return;
    refreshPro(ref);
    ref.invalidate(currentProfessionalProvider);
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.hourglass_top, color: FixitColors.primary, size: 44),
        title: Text(context.l10n.submittedTitle),
        content: Text(context.l10n.submittedBody),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(context.l10n.ok))],
      ),
    );
    if (mounted) context.go(Routes.pro);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final setup = ref.watch(proSetupProvider);
    final titles = [l10n.verifyStepNeeds, l10n.verifyStepTrades, l10n.verifyStepDocs];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(title: l10n.getVerified, onBack: _step == 0 ? null : () => setState(() => _step--)),
            FlowProgress(step: _step + 1, total: titles.length, title: titles[_step]),
            Expanded(
              child: switch (setup) {
                AsyncError(:final error) => ErrorRetry(error: error, onRetry: () => ref.invalidate(proSetupProvider)),
                AsyncData(:final value) => switch (_step) {
                  0 => Column(
                    children: [
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                          children: [
                            Text(l10n.verifyIntro, style: theme.textTheme.bodyMedium),
                            const SizedBox(height: 12),
                            for (final (icon, title, body) in [
                              (Icons.badge_outlined, l10n.needId, l10n.needIdBody),
                              (Icons.workspace_premium_outlined, l10n.needTrade, l10n.needTradeBody),
                              (Icons.local_police_outlined, l10n.needPolice, l10n.needPoliceBody),
                              (Icons.face_outlined, l10n.needSelfie, l10n.needSelfieBody),
                            ])
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: FixitCard(
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      IconTile(icon: icon),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              title,
                                              style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                                            ),
                                            Text(body, style: theme.textTheme.bodySmall),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            const SizedBox(height: 8),
                            FixitCard(
                              color: FixitColors.mint.withValues(alpha: 0.15),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.proProtection,
                                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(l10n.proProtectionBody),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(l10n.docsPrivate, style: theme.textTheme.bodySmall),
                          ],
                        ),
                      ),
                      BottomDock(
                        child: ActionButton(label: l10n.continueLabel, onPressed: () => setState(() => _step = 1)),
                      ),
                    ],
                  ),
                  1 => _SetupForm(
                    setup: value,
                    saveLabel: l10n.continueLabel,
                    onSaved: () => setState(() => _step = 2),
                  ),
                  _ => Column(
                    children: [
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                          children: [
                            for (final t in DocumentType.values)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: FixitCard(
                                  onTap: _uploading == null ? () => _upload(t) : null,
                                  borderColor: value.documents.containsKey(t.code) ? FixitColors.primary : null,
                                  child: Row(
                                    children: [
                                      IconTile(
                                        icon: value.documents.containsKey(t.code)
                                            ? Icons.check_circle
                                            : Icons.upload_file_outlined,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              docLabel(context, t),
                                              style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                                            ),
                                            Text(
                                              value.documents.containsKey(t.code)
                                                  ? l10n.uploadedTapReplace
                                                  : t.required
                                                  ? l10n.requiredDoc
                                                  : l10n.optionalDoc,
                                              style: theme.textTheme.bodySmall,
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (_uploading == t)
                                        const SizedBox.square(
                                          dimension: 20,
                                          child: CircularProgressIndicator(strokeWidth: 2),
                                        )
                                      else
                                        const Icon(Icons.chevron_right),
                                    ],
                                  ),
                                ),
                              ),
                            const SizedBox(height: 8),
                            Text(l10n.docsPrivate, style: theme.textTheme.bodySmall),
                          ],
                        ),
                      ),
                      BottomDock(
                        child: ActionButton(
                          label: l10n.submitForReview,
                          busy: _busy,
                          onPressed:
                              DocumentType.values
                                  .where((t) => t.required)
                                  .every((t) => value.documents.containsKey(t.code))
                              ? _submit
                              : null,
                        ),
                      ),
                    ],
                  ),
                },
                _ => const Padding(padding: EdgeInsets.all(16), child: SkeletonList()),
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Edit trades, areas, bio and warranty policy.
class ProSetupScreen extends ConsumerWidget {
  const ProSetupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final setup = ref.watch(proSetupProvider);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(title: l10n.myProProfile, subtitle: l10n.myProProfileBody),
            Expanded(
              child: switch (setup) {
                AsyncData(:final value) => _SetupForm(
                  setup: value,
                  saveLabel: l10n.save,
                  onSaved: () {
                    showSnack(context, l10n.saved);
                    context.pop();
                  },
                ),
                AsyncError(:final error) => ErrorRetry(error: error, onRetry: () => ref.invalidate(proSetupProvider)),
                _ => const Padding(padding: EdgeInsets.all(16), child: SkeletonList()),
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------- profile ------

/// Pro profile tab (Figma P_7): card, stats, verification badges, skills,
/// areas, and the account menu.
class ProProfileTab extends ConsumerWidget {
  const ProProfileTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final profile = ref.watch(currentProfileProvider).value;
    final dash = ref.watch(proDashboardProvider).value;
    final setup = ref.watch(proSetupProvider).value;
    final categories = ref.watch(categoriesProvider).value ?? const <Category>[];
    final areas = ref.watch(serviceAreasProvider).value ?? const <ServiceArea>[];
    final myCats = categories.where((c) => setup?.categoryIds.contains(c.id) ?? false).toList();

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            const ProHeader(),
            const SizedBox(height: 16),
            FixitCard(
              child: Column(
                children: [
                  PersonAvatar(name: profile?.fullName ?? '', size: 80, fixitTeam: dash?.isFixitTeam ?? false),
                  const SizedBox(height: 8),
                  Text(
                    profile?.fullName ?? '',
                    style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  if (myCats.isNotEmpty)
                    Text(
                      myCats.map((c) => c.localizedName(context.lang)).join(' & '),
                      style: theme.textTheme.bodySmall,
                    ),
                  if (dash?.isFixitTeam ?? false) ...[const SizedBox(height: 6), const FixitTeamTag(long: true)],
                  const SizedBox(height: 12),
                  if (dash != null)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _Stat(dash.ratingAvg.toStringAsFixed(1), l10n.ratingShort),
                        _Stat('${dash.jobsCompleted}', l10n.jobsShort),
                        _Stat('${setup?.experienceYears ?? 0}', l10n.yearsShort),
                        _Stat('${dash.acceptanceRate.round()}%', l10n.acceptShort),
                      ],
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            FixitCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.verificationTitle,
                          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      if (dash != null) StatusPill(label: dash.verification.label(l10n).split('.').first),
                    ],
                  ),
                  const SizedBox(height: 6),
                  if ((setup?.badges ?? const []).isEmpty)
                    Text(l10n.noBadgesYet, style: theme.textTheme.bodySmall)
                  else
                    for (final b in setup!.badges)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Row(
                          children: [
                            const Icon(Icons.verified, size: 18, color: FixitColors.primary),
                            const SizedBox(width: 8),
                            Expanded(child: Text(badgeLabel(context, b.type))),
                            if (b.checkedAt != null)
                              Text(context.shortDate(b.checkedAt!), style: theme.textTheme.labelSmall),
                          ],
                        ),
                      ),
                ],
              ),
            ),
            if (setup != null && setup.areaIds.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final a in areas.where((a) => setup.areaIds.contains(a.id)))
                    Chip(
                      avatar: const Icon(Icons.place_outlined, size: 16),
                      label: Text(a.localizedName(context.lang)),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            FixitCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _Menu(
                    Icons.badge_outlined,
                    l10n.myProProfile,
                    l10n.myProProfileBody,
                    () => context.push(Routes.proSetup),
                  ),
                  _Menu(
                    Icons.event_available_outlined,
                    dash?.isFixitTeam ?? false ? l10n.myShifts : l10n.availability,
                    l10n.availabilityMenuBody,
                    () => context.push(Routes.proAvailability),
                  ),
                  _Menu(
                    Icons.shield_outlined,
                    l10n.warrantyClaimsTitle,
                    l10n.warrantyClaimsBody,
                    () => context.push(Routes.proClaims),
                  ),
                  if (dash?.canSubmit ?? false)
                    _Menu(
                      Icons.upload_file_outlined,
                      l10n.getVerified,
                      l10n.verifyStepDocs,
                      () => context.push(Routes.proVerify),
                    ),
                  _Menu(
                    Icons.person_outline,
                    l10n.personalInfo,
                    l10n.personalInfoBody,
                    () => context.push(Routes.editProfile),
                  ),
                  _Menu(Icons.tune, l10n.appSettings, l10n.appSettingsBody, () => context.push(Routes.appSettings)),
                  _Menu(Icons.support_agent, l10n.helpSupport, l10n.helpSupportBody, () => context.push(Routes.help)),
                  _Menu(
                    Icons.privacy_tip_outlined,
                    l10n.termsPrivacy,
                    l10n.privacyShort,
                    () => context.push(Routes.legal),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: FixitColors.error,
                side: BorderSide(color: FixitColors.error.withValues(alpha: 0.4)),
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: () async {
                final ok = await confirmDialog(context, l10n.signOutQ, l10n.signOutBody, yes: l10n.signOut);
                if (ok) {
                  ref.read(locationSharerProvider).stop();
                  await ref.read(authRepositoryProvider).signOut();
                }
              },
              icon: const Icon(Icons.logout),
              label: Text(l10n.signOut),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.value, this.label);
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(
        context.digits(value),
        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
      ),
      Text(label, style: Theme.of(context).textTheme.labelSmall),
    ],
  );
}

class _Menu extends StatelessWidget {
  const _Menu(this.icon, this.title, this.subtitle, this.onTap);
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    onTap: onTap,
    leading: IconTile(
      icon: icon,
      size: 40,
      color: Theme.of(context).colorScheme.onSurface,
      background: FixitPalette.of(context).panel,
    ),
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
    subtitle: Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis),
    trailing: const Icon(Icons.chevron_right),
  );
}

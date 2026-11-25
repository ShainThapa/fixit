import 'package:fixit_core/fixit_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../common/fixit_ui.dart';
import '../../../common/maps.dart';
import '../../../common/status_screens.dart';
import '../../settings/presentation/language_toggle.dart';

/// Name, Nepal mobile number, language and one address (area, ward/tole,
/// required landmark, optional map pin). Saved in one transaction by `complete_onboarding`.
class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _wardTole = TextEditingController();
  final _landmark = TextEditingController();
  District _district = District.kathmandu;
  int? _areaId;
  GeoPoint? _pin;
  bool _locating = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    // Google sign-in may already have given us a name.
    _name.text = ref.read(currentProfileProvider).value?.fullName ?? '';
  }

  @override
  void dispose() {
    for (final c in [_name, _phone, _wardTole, _landmark]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Role from the welcome screen; falls back to the one stored at sign-up.
  UserRole get _role {
    final pending = ref.read(settingsProvider).pendingRole;
    final stored = ref.read(currentProfileProvider).value?.role;
    final role = pending ?? stored ?? UserRole.customer;
    return role.isStaff ? UserRole.customer : role;
  }

  /// Asks for the device's location (permission prompt on first use), then
  /// opens the picker there so the pin can be nudged onto the house. Falls
  /// back to the chosen area, or the valley centre, if location is refused.
  Future<void> _pickPin() async {
    var start = _pin;
    if (start == null) {
      setState(() => _locating = true);
      final here = await ref.read(locateDeviceProvider)();
      if (!mounted) return;
      setState(() => _locating = false);
      if (here != null && inValley(here)) {
        start = here;
      } else {
        // No snackbar here: it would cover the picker's Confirm button, and
        // the picker's own "Use my location" explains any failure.
        final area = (ref.read(serviceAreasProvider).value ?? const <ServiceArea>[])
            .where((a) => a.id == _areaId)
            .firstOrNull;
        start = area?.lat != null ? GeoPoint(area!.lat!, area.lng!) : valleyCentre;
      }
    }
    final picked = await LocationPickerScreen.open(context, start: start, zoom: 18);
    if (picked != null && mounted) setState(() => _pin = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(profileRepositoryProvider)
          .completeOnboarding(
            OnboardingData(
              role: _role,
              fullName: _name.text,
              phone: NepalPhone.toE164(_phone.text)!,
              language: ref.read(settingsProvider).language.name,
              address: Address(
                district: _district,
                areaId: _areaId,
                wardTole: _wardTole.text,
                landmark: _landmark.text,
                lat: _pin?.lat,
                lng: _pin?.lng,
              ),
            ),
          );
      // The router sees the onboarded profile and moves on.
      ref.invalidate(currentProfileProvider);
      ref.invalidate(myAddressesProvider);
    } catch (e) {
      debugPrint('complete_onboarding failed: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.errorGeneric)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final lang = ref.watch(settingsProvider.select((s) => s.language)).name;
    final areas = ref.watch(serviceAreasProvider);
    String? required(String? v) => (v ?? '').trim().isEmpty ? l10n.fieldRequired : null;
    const gap = SizedBox(height: FixitSpacing.md);

    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const FixitTopBar(showBack: false),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  children: [
                    Text(
                      l10n.profileSetupTitle,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.55,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      l10n.profileSetupSubtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontSize: 13,
                        height: 21 / 13,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: FixitSpacing.md),
                    _FormCard(
                      children: [
                        LabeledField(
                          caps: true,
                          label: l10n.fullNameLabel,
                          child: TextFormField(
                            key: const ValueKey('fullName'),
                            controller: _name,
                            textCapitalization: TextCapitalization.words,
                            autofillHints: const [AutofillHints.name],
                            decoration: const InputDecoration(
                              prefixIcon: Icon(Icons.account_circle_outlined, size: 20),
                            ),
                            validator: (v) => (v ?? '').trim().length < 2 ? l10n.fieldRequired : null,
                          ),
                        ),
                        gap,
                        LabeledField(
                          caps: true,
                          label: l10n.phoneLabel,
                          child: TextFormField(
                            key: const ValueKey('phone'),
                            controller: _phone,
                            keyboardType: TextInputType.phone,
                            autofillHints: const [AutofillHints.telephoneNumber],
                            decoration: InputDecoration(hintText: l10n.phoneHint, prefixIcon: const _PhonePrefix()),
                            validator: (v) => NepalPhone.isValidMobile(v ?? '') ? null : l10n.phoneInvalid,
                          ),
                        ),
                        gap,
                        LabeledField(caps: true, label: l10n.languageLabel, child: const LanguageToggle()),
                      ],
                    ),
                    const SizedBox(height: FixitSpacing.lg),
                    Text(
                      _role == UserRole.professional ? l10n.proAreaSection : l10n.addressSection,
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 12),
                    _FormCard(
                      children: [
                        LabeledField(
                          caps: true,
                          label: l10n.districtLabel,
                          child: DropdownButtonFormField<District>(
                            key: const ValueKey('district'),
                            initialValue: _district,
                            items: [
                              for (final d in District.values) DropdownMenuItem(value: d, child: Text(d.label(l10n))),
                            ],
                            onChanged: (d) => setState(() {
                              _district = d!;
                              _areaId = null; // areas belong to a district
                            }),
                          ),
                        ),
                        gap,
                        LabeledField(
                          caps: true,
                          label: l10n.areaLabel,
                          child: AsyncSection<List<ServiceArea>>(
                            value: areas,
                            skeletonHeight: 48,
                            onRetry: () => ref.invalidate(serviceAreasProvider),
                            data: (all) {
                              final inDistrict = all.where((a) => a.district == _district).toList();
                              return DropdownButtonFormField<int>(
                                key: ValueKey('area-$_district'),
                                initialValue: _areaId,
                                items: [
                                  for (final a in inDistrict)
                                    DropdownMenuItem(value: a.id, child: Text(a.localizedName(lang))),
                                ],
                                validator: (v) => v == null ? l10n.fieldRequired : null,
                                onChanged: (v) => setState(() => _areaId = v),
                              );
                            },
                          ),
                        ),
                        gap,
                        LabeledField(
                          caps: true,
                          label: l10n.wardToleLabel,
                          child: TextFormField(
                            key: const ValueKey('wardTole'),
                            controller: _wardTole,
                            decoration: InputDecoration(hintText: l10n.wardToleHint),
                            validator: required,
                          ),
                        ),
                        gap,
                        LabeledField(
                          caps: true,
                          label: '${l10n.landmarkLabel} *',
                          child: TextFormField(
                            key: const ValueKey('landmark'),
                            controller: _landmark,
                            decoration: InputDecoration(
                              hintText: l10n.landmarkHint,
                              helperText: l10n.landmarkHelp,
                              prefixIcon: const Icon(Icons.place_outlined, size: 20),
                            ),
                            validator: (v) => (v ?? '').trim().length < 3 ? l10n.fieldRequired : null,
                          ),
                        ),
                        gap,
                        LabeledField(
                          caps: true,
                          label: l10n.exactLocation,
                          child: _locating
                              ? const SizedBox(height: 72, child: Center(child: CircularProgressIndicator()))
                              : PinCard(
                                  key: const ValueKey('pinLocation'),
                                  pin: _pin,
                                  body: _role == UserRole.professional ? l10n.pinBaseLocationBody : null,
                                  onPick: _pickPin,
                                  onRemove: () => setState(() => _pin = null),
                                ),
                        ),
                      ],
                    ),
                    const SizedBox(height: FixitSpacing.md),
                    _TrustNote(text: l10n.privacyNotice),
                  ],
                ),
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 17, 16, 16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerLowest.withValues(alpha: 0.95),
                  border: const Border(top: BorderSide(color: Color(0xFFE8EFE9))),
                ),
                child: ActionButton(label: l10n.saveAndContinue, busy: _busy, onPressed: _submit),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// White rounded card that groups form fields.
class _FormCard extends StatelessWidget {
  const _FormCard({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(FixitRadius.card),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(color: Color(0x0A0B192C), blurRadius: 3, offset: Offset(0, 1)),
          BoxShadow(color: Color(0x080B192C), blurRadius: 16, offset: Offset(0, 6)),
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
    );
  }
}

/// "+977" with a divider, shown inside the phone field.
class _PhonePrefix extends StatelessWidget {
  const _PhonePrefix();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 14, right: 9),
      child: IntrinsicHeight(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('+977', style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(width: 9),
            const VerticalDivider(width: 1, color: Color(0xFFE2E8F0)),
          ],
        ),
      ),
    );
  }
}

/// Green reassurance panel with a shield icon.
class _TrustNote extends StatelessWidget {
  const _TrustNote({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: dark ? Theme.of(context).colorScheme.surfaceContainerHighest : const Color(0xFFEFF7F2),
        borderRadius: BorderRadius.circular(FixitRadius.control),
        border: Border.all(color: dark ? Colors.transparent : const Color(0xFFD6ECDE)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFC4E3CF)),
            ),
            child: const Icon(Icons.shield_outlined, size: 16, color: FixitColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(fontSize: 13, height: 1.25, color: dark ? null : const Color(0xFF143D2B)),
            ),
          ),
        ],
      ),
    );
  }
}

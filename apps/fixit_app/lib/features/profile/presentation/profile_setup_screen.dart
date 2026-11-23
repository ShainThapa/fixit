import 'package:fixit_core/fixit_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../common/bottom_action.dart';
import '../../../common/status_screens.dart';
import '../../settings/presentation/language_toggle.dart';

/// Name, Nepal mobile number, language and one address (area, ward/tole,
/// required landmark). Saved in one transaction by `complete_onboarding`.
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
              ),
            ),
          );
      // The router sees the onboarded profile and moves on.
      ref.invalidate(currentProfileProvider);
      ref.invalidate(myAddressesProvider);
    } catch (e) {
      debugPrint('complete_onboarding failed: $e');
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(context.l10n.errorGeneric)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = ref.watch(settingsProvider.select((s) => s.language)).name;
    final areas = ref.watch(serviceAreasProvider);
    String? required(String? v) => (v ?? '').trim().isEmpty ? l10n.fieldRequired : null;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.profileSetupTitle)),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: BottomActionLayout(
            action: FilledButton(
              onPressed: _busy ? null : _submit,
              child: _busy
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.saveAndContinue),
            ),
            body: ListView(
              padding: const EdgeInsets.all(FixitSpacing.lg),
              children: [
                TextFormField(
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  autofillHints: const [AutofillHints.name],
                  decoration: InputDecoration(labelText: l10n.fullNameLabel),
                  validator: (v) => (v ?? '').trim().length < 2 ? l10n.fieldRequired : null,
                ),
                const SizedBox(height: FixitSpacing.md),
                TextFormField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  autofillHints: const [AutofillHints.telephoneNumber],
                  decoration: InputDecoration(
                    labelText: l10n.phoneLabel,
                    hintText: l10n.phoneHint,
                    prefixText: '+977 ',
                  ),
                  validator: (v) => NepalPhone.isValidMobile(v ?? '') ? null : l10n.phoneInvalid,
                ),
                const SizedBox(height: FixitSpacing.md),
                Text(l10n.languageLabel, style: Theme.of(context).textTheme.labelLarge),
                const SizedBox(height: FixitSpacing.sm),
                const LanguageToggle(),
                const SizedBox(height: FixitSpacing.lg),
                Text(
                  _role == UserRole.professional ? l10n.proAreaSection : l10n.addressSection,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: FixitSpacing.md),
                DropdownButtonFormField<District>(
                  initialValue: _district,
                  decoration: InputDecoration(labelText: l10n.districtLabel),
                  items: [
                    for (final d in District.values)
                      DropdownMenuItem(value: d, child: Text(d.label(l10n))),
                  ],
                  onChanged: (d) => setState(() {
                    _district = d!;
                    _areaId = null; // areas belong to a district
                  }),
                ),
                const SizedBox(height: FixitSpacing.md),
                AsyncSection<List<ServiceArea>>(
                  value: areas,
                  skeletonHeight: 56,
                  onRetry: () => ref.invalidate(serviceAreasProvider),
                  data: (all) {
                    final inDistrict = all.where((a) => a.district == _district).toList();
                    return DropdownButtonFormField<int>(
                      key: ValueKey(_district),
                      initialValue: _areaId,
                      decoration: InputDecoration(labelText: l10n.areaLabel),
                      items: [
                        for (final a in inDistrict)
                          DropdownMenuItem(value: a.id, child: Text(a.localizedName(lang))),
                      ],
                      validator: (v) => v == null ? l10n.fieldRequired : null,
                      onChanged: (v) => setState(() => _areaId = v),
                    );
                  },
                ),
                const SizedBox(height: FixitSpacing.md),
                TextFormField(
                  controller: _wardTole,
                  decoration: InputDecoration(
                    labelText: l10n.wardToleLabel,
                    hintText: l10n.wardToleHint,
                  ),
                  validator: required,
                ),
                const SizedBox(height: FixitSpacing.md),
                TextFormField(
                  controller: _landmark,
                  decoration: InputDecoration(
                    labelText: '${l10n.landmarkLabel} *',
                    hintText: l10n.landmarkHint,
                    helperText: l10n.landmarkHelp,
                  ),
                  validator: (v) => (v ?? '').trim().length < 3 ? l10n.fieldRequired : null,
                ),
                const SizedBox(height: FixitSpacing.lg),
                Text(l10n.privacyNotice, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

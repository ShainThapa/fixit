import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../common/fixit_ui.dart';
import '../../../common/format.dart';
import '../../../common/widgets.dart';
import '../../../common/maps.dart';
import '../../../common/place_field.dart';
import '../../../router/app_stage.dart';
import '../../bookings/presentation/booking_detail_screen.dart';
import '../../settings/presentation/language_toggle.dart';
import '../../store/mock_payment.dart';

// ------------------------------------------------------- edit profile -------

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: ref.read(currentProfileProvider).value?.fullName ?? '');
  late final _phone = TextEditingController(
    text: (ref.read(currentProfileProvider).value?.phone ?? '').replaceFirst('+977', ''),
  );
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final ok = await guarded(context, () async {
      await ref
          .read(accountRepositoryProvider)
          .updateProfile(
            fullName: _name.text,
            phone: _phone.text.trim().isEmpty ? null : NepalPhone.toE164(_phone.text),
          );
      return true;
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok == true) {
      ref.invalidate(currentProfileProvider);
      showSnack(context, context.l10n.saved);
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final email = ref.watch(accountDetailsProvider).value?.email;
    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _form,
          child: Column(
            children: [
              PageHeader(title: l10n.personalInfo),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    LabeledField(
                      label: l10n.fullNameLabel,
                      child: TextFormField(
                        controller: _name,
                        textCapitalization: TextCapitalization.words,
                        validator: (v) => (v ?? '').trim().length < 2 ? l10n.fieldRequired : null,
                      ),
                    ),
                    const SizedBox(height: 16),
                    LabeledField(
                      label: l10n.phoneLabel,
                      child: TextFormField(
                        controller: _phone,
                        keyboardType: TextInputType.phone,
                        decoration: InputDecoration(prefixText: '+977 ', hintText: l10n.phoneHint),
                        validator: (v) =>
                            (v ?? '').trim().isEmpty || NepalPhone.isValidMobile(v!) ? null : l10n.phoneInvalid,
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (email != null)
                      LabeledField(
                        label: l10n.emailLabel,
                        child: TextFormField(initialValue: email, enabled: false),
                      ),
                    const SizedBox(height: 8),
                    Text(l10n.emailChangeNote, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              BottomDock(
                child: ActionButton(label: l10n.save, busy: _busy, arrow: false, onPressed: _save),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------- addresses -------

class AddressesScreen extends ConsumerWidget {
  const AddressesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final addresses = ref.watch(myAddressesProvider);
    final areas = ref.watch(serviceAreasProvider).value ?? const <ServiceArea>[];
    final repo = ref.read(accountRepositoryProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(title: l10n.savedAddresses),
            Expanded(
              child: switch (addresses) {
                AsyncData(:final value) when value.isEmpty => EmptyState(
                  icon: Icons.location_off_outlined,
                  title: l10n.noAddresses,
                  action: l10n.addNewAddress,
                  onAction: () => context.push(Routes.addressForm),
                ),
                AsyncData(:final value) => ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  children: [
                    for (final a in value)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: FixitCard(
                          borderColor: a.isDefault ? theme.colorScheme.primary : null,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const IconTile(icon: Icons.home_outlined, size: 36),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      a.label,
                                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                  if (a.isDefault) StatusPill(label: l10n.defaultLabel),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '${a.wardTole}, ${a.locality ?? areas.where((x) => x.id == a.areaId).firstOrNull?.localizedName(context.lang) ?? ''}, ${a.district.label(l10n)}',
                              ),
                              Text(a.landmark, style: theme.textTheme.bodySmall),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 4,
                                children: [
                                  TextButton.icon(
                                    onPressed: () => context.push(Routes.addressForm, extra: a),
                                    icon: const Icon(Icons.edit_outlined, size: 18),
                                    label: Text(l10n.edit),
                                  ),
                                  if (!a.isDefault)
                                    TextButton.icon(
                                      onPressed: () async {
                                        await guarded(context, () => repo.setDefaultAddress(a.id!));
                                        ref.invalidate(myAddressesProvider);
                                      },
                                      icon: const Icon(Icons.check_circle_outline, size: 18),
                                      label: Text(l10n.makeDefault),
                                    ),
                                  if (value.length > 1)
                                    TextButton.icon(
                                      style: TextButton.styleFrom(foregroundColor: FixitColors.error),
                                      onPressed: () async {
                                        final ok = await confirmDialog(
                                          context,
                                          l10n.deleteAddressQ,
                                          a.landmark,
                                          destructive: true,
                                        );
                                        if (!ok || !context.mounted) return;
                                        final done = await guarded(context, () async {
                                          await repo.deleteAddress(a.id!);
                                          if (a.isDefault) {
                                            final next = value.firstWhere((x) => x.id != a.id);
                                            await repo.setDefaultAddress(next.id!);
                                          }
                                          return true;
                                        });
                                        if (done == true) ref.invalidate(myAddressesProvider);
                                      },
                                      icon: const Icon(Icons.delete_outline, size: 18),
                                      label: Text(l10n.delete),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
                AsyncError(:final error) => ErrorRetry(
                  error: error,
                  onRetry: () => ref.invalidate(myAddressesProvider),
                ),
                _ => const Padding(padding: EdgeInsets.all(16), child: SkeletonList()),
              },
            ),
            BottomDock(
              child: ActionButton(
                label: l10n.addNewAddress,
                arrow: false,
                onPressed: () => context.push(Routes.addressForm),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Add or edit an address (landmark required: Nepali addresses rely on it).
class AddressFormScreen extends ConsumerStatefulWidget {
  const AddressFormScreen({super.key, this.address});
  final Address? address;

  @override
  ConsumerState<AddressFormScreen> createState() => _AddressFormScreenState();
}

class _AddressFormScreenState extends ConsumerState<AddressFormScreen> {
  final _form = GlobalKey<FormState>();
  late final _label = TextEditingController(text: widget.address?.label ?? '');
  late final _ward = TextEditingController(text: widget.address?.wardTole ?? '');
  late final _landmark = TextEditingController(text: widget.address?.landmark ?? '');
  late District _district = widget.address?.district ?? District.kathmandu;
  late int? _area = widget.address?.areaId;
  late String _place = widget.address?.locality ?? '';
  late bool _default = widget.address?.isDefault ?? false;
  late GeoPoint? _pin = widget.address?.lat == null ? null : GeoPoint(widget.address!.lat!, widget.address!.lng!);
  bool _busy = false;

  Future<void> _pickPin(List<ServiceArea> areas) async {
    final area = areas.where((a) => a.id == _area).firstOrNull;
    final start = _pin ?? (area?.lat != null ? GeoPoint(area!.lat!, area.lng!) : valleyCentre);
    final picked = await LocationPickerScreen.open(context, start: start, zoom: _pin == null ? 16 : 18);
    if (picked != null && mounted) setState(() => _pin = picked);
  }

  @override
  void dispose() {
    _label.dispose();
    _ward.dispose();
    _landmark.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final ok = await guarded(context, () async {
      await ref
          .read(accountRepositoryProvider)
          .saveAddress(
            Address(
              id: widget.address?.id,
              label: _label.text.trim().isEmpty ? context.l10n.home : _label.text.trim(),
              district: _district,
              areaId: _area,
              locality: _place,
              wardTole: _ward.text,
              landmark: _landmark.text,
              lat: _pin?.lat,
              lng: _pin?.lng,
              isDefault: _default,
            ),
          );
      return true;
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok == true) {
      ref.invalidate(myAddressesProvider);
      showSnack(context, context.l10n.saved);
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final areas = (ref.watch(serviceAreasProvider).value ?? const <ServiceArea>[])
        .where((a) => a.district == _district)
        .toList();
    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _form,
          child: Column(
            children: [
              PageHeader(title: widget.address == null ? l10n.addNewAddress : l10n.editAddress),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    LabeledField(
                      label: l10n.addressLabel,
                      child: TextFormField(
                        controller: _label,
                        decoration: InputDecoration(hintText: l10n.addressLabelHint),
                      ),
                    ),
                    const SizedBox(height: 14),
                    LabeledField(
                      label: l10n.districtLabel,
                      child: SegmentedButton<District>(
                        showSelectedIcon: false,
                        segments: [
                          for (final d in District.values) ButtonSegment(value: d, label: Text(d.label(l10n))),
                        ],
                        selected: {_district},
                        onSelectionChanged: (s) => setState(() {
                          _district = s.first;
                          _area = null;
                          _place = '';
                        }),
                      ),
                    ),
                    const SizedBox(height: 14),
                    LabeledField(
                      label: l10n.placeLabel,
                      child: PlaceField(
                        key: ValueKey('place-$_district'),
                        district: _district,
                        initialPlace: _district == widget.address?.district ? widget.address?.locality : null,
                        initialAreaId: _district == widget.address?.district ? widget.address?.areaId : null,
                        onChanged: (place, areaId) => setState(() {
                          _place = place;
                          _area = areaId;
                        }),
                      ),
                    ),
                    const SizedBox(height: 14),
                    LabeledField(
                      label: l10n.wardToleLabel,
                      child: TextFormField(
                        controller: _ward,
                        decoration: InputDecoration(hintText: l10n.wardToleHint),
                        validator: (v) => (v ?? '').trim().isEmpty ? l10n.fieldRequired : null,
                      ),
                    ),
                    const SizedBox(height: 14),
                    LabeledField(
                      label: l10n.landmarkLabel,
                      child: TextFormField(
                        controller: _landmark,
                        decoration: InputDecoration(hintText: l10n.landmarkHint, helperText: l10n.landmarkHelp),
                        validator: (v) => (v ?? '').trim().length < 3 ? l10n.fieldRequired : null,
                      ),
                    ),
                    const SizedBox(height: 14),
                    LabeledField(
                      label: l10n.exactLocation,
                      child: PinCard(
                        pin: _pin,
                        onPick: () => _pickPin(areas),
                        onRemove: () => setState(() => _pin = null),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _default,
                      onChanged: (v) => setState(() => _default = v),
                      title: Text(l10n.makeDefault),
                    ),
                  ],
                ),
              ),
              BottomDock(
                child: ActionButton(label: l10n.save, arrow: false, busy: _busy, onPressed: _save),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------- payment methods -------

class PaymentMethodsScreen extends ConsumerWidget {
  const PaymentMethodsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final current = ref.watch(accountDetailsProvider).value?.preferredPayment ?? PaymentMethod.cash;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(title: l10n.paymentMethods, subtitle: l10n.paymentMethodsBody),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  for (final m in PaymentMethod.values)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: FixitCard(
                        borderColor: m == current ? theme.colorScheme.primary : null,
                        onTap: () async {
                          await guarded(context, () => ref.read(accountRepositoryProvider).setPreferredPayment(m));
                          ref.invalidate(accountDetailsProvider);
                        },
                        child: Row(
                          children: [
                            IconTile(icon: paymentIcon(m)),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    paymentLabel(context, m),
                                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  Text(
                                    m == PaymentMethod.cash ? l10n.cashBody : l10n.walletQrBody,
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              m == current ? Icons.radio_button_checked : Icons.radio_button_off,
                              color: theme.colorScheme.primary,
                              semanticLabel: m == current ? l10n.defaultLabel : null,
                            ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 8),
                  Text(l10n.qrCodesTitle, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  // Screenshot-friendly: customers can save these and pay from the wallet app.
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 16,
                    runSpacing: 16,
                    children: [
                      for (final m in [PaymentMethod.esewa, PaymentMethod.khalti])
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            PaymentQrCode(method: m, size: 150),
                            const SizedBox(height: 4),
                            Text(paymentLabel(context, m), style: theme.textTheme.labelLarge),
                          ],
                        ),
                    ],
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

// ------------------------------------------------------- app settings -------

class AppSettingsScreen extends ConsumerWidget {
  const AppSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final settings = ref.watch(settingsProvider);
    final prefs = ref.watch(accountDetailsProvider).value?.prefs ?? const NotificationPrefs();

    Future<void> setPrefs(NotificationPrefs p) async {
      await guarded(context, () => ref.read(accountRepositoryProvider).setNotificationPrefs(p));
      ref.invalidate(accountDetailsProvider);
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(title: l10n.appSettings),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(l10n.languageLabel, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  const LanguageToggle(),
                  const SizedBox(height: 20),
                  Text(l10n.appearance, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  SegmentedButton<ThemeMode>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(value: ThemeMode.system, label: Text(l10n.themeSystem)),
                      ButtonSegment(value: ThemeMode.light, label: Text(l10n.themeLight)),
                      ButtonSegment(value: ThemeMode.dark, label: Text(l10n.themeDark)),
                    ],
                    selected: {settings.themeMode},
                    onSelectionChanged: (s) => ref.read(settingsProvider.notifier).setThemeMode(s.first),
                  ),
                  const SizedBox(height: 20),
                  Text(l10n.textSize, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  SegmentedButton<double>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(value: 1.0, label: Text(l10n.textNormal)),
                      ButtonSegment(value: 1.15, label: Text(l10n.textLarge)),
                      ButtonSegment(value: 1.3, label: Text(l10n.textLarger)),
                    ],
                    selected: {settings.textScale},
                    onSelectionChanged: (s) => ref.read(settingsProvider.notifier).setTextScale(s.first),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    l10n.notificationPrefs,
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  FixitCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        SwitchListTile(
                          value: true,
                          onChanged: null,
                          title: Text(l10n.notifBookings),
                          subtitle: Text(l10n.notifBookingsBody),
                        ),
                        SwitchListTile(
                          value: prefs.warranty,
                          onChanged: (v) => setPrefs(prefs.copyWith(warranty: v)),
                          title: Text(l10n.notifWarranty),
                        ),
                        SwitchListTile(
                          value: prefs.promotions,
                          onChanged: (v) => setPrefs(prefs.copyWith(promotions: v)),
                          title: Text(l10n.notifPromotions),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  FixitCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.privacy_tip_outlined),
                          title: Text(l10n.termsPrivacy),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => context.push(Routes.legal),
                        ),
                        ListTile(
                          leading: const Icon(Icons.help_outline),
                          title: Text(l10n.helpSupport),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => context.push(Routes.help),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  TextButton.icon(
                    style: TextButton.styleFrom(foregroundColor: FixitColors.error),
                    onPressed: () async {
                      final ok = await confirmDialog(
                        context,
                        l10n.deleteAccountQ,
                        l10n.deleteAccountBody,
                        yes: l10n.deleteAccount,
                        destructive: true,
                      );
                      if (!ok || !context.mounted) return;
                      final done = await guarded(context, () async {
                        await ref.read(accountRepositoryProvider).deleteAccount();
                        return true;
                      });
                      if (done == true) await ref.read(authRepositoryProvider).signOut();
                    },
                    icon: const Icon(Icons.delete_forever_outlined),
                    label: Text(l10n.deleteAccount),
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

// -------------------------------------------------------- help + legal ------

class HelpScreen extends ConsumerWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final faqs = ref.watch(faqsProvider);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(title: l10n.helpSupport),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () => launchUrl(Uri(scheme: 'tel', path: supportPhone)),
                          icon: const Icon(Icons.call_outlined),
                          label: Text(l10n.callUs),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () =>
                              launchUrl(Uri(scheme: 'mailto', path: supportEmail, query: 'subject=Fixit%20help')),
                          icon: const Icon(Icons.mail_outline),
                          label: Text(l10n.emailUs),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(foregroundColor: FixitColors.error),
                    onPressed: () => showEmergencySheet(context),
                    icon: const Icon(Icons.emergency_outlined),
                    label: Text(l10n.emergencyHelp),
                  ),
                  const SizedBox(height: 20),
                  SectionTitle(title: l10n.faqTitle),
                  const SizedBox(height: 8),
                  switch (faqs) {
                    AsyncData(:final value) => FixitCard(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          for (final f in value)
                            ExpansionTile(
                              shape: const Border(),
                              title: Text(
                                localized(f.question, f.questionNe, context.lang),
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                              children: [Text(localized(f.answer, f.answerNe, context.lang))],
                            ),
                        ],
                      ),
                    ),
                    AsyncError(:final error) => ErrorRetry(error: error, onRetry: () => ref.invalidate(faqsProvider)),
                    _ => const SkeletonList(count: 4, height: 56),
                  },
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class LegalScreen extends StatelessWidget {
  const LegalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    Widget section(String title, String body) => Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(body),
        ],
      ),
    );
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(title: l10n.termsPrivacy),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  section(l10n.legalTermsTitle, l10n.legalTermsBody),
                  section(l10n.legalPrivacyTitle, l10n.legalPrivacyBody),
                  section(l10n.legalDataTitle, l10n.legalDataBody),
                  section(l10n.legalWarrantyTitle, l10n.legalWarrantyBody),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

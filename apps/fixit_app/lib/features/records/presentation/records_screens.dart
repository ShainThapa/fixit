import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';

import '../../../common/fixit_ui.dart';
import '../../../common/format.dart';
import '../../../common/photo_picker.dart';
import '../../../common/widgets.dart';
import '../../../router/app_stage.dart';
import '../../booking/booking_draft.dart';
import '../../booking/presentation/booking_steps.dart';
import '../../bookings/presentation/booking_widgets.dart';
import '../../store/mock_payment.dart';
import '../invoice_pdf.dart';

String claimStatusLabel(BuildContext context, ClaimStatus s) => switch (s) {
  ClaimStatus.submitted => context.l10n.claimSubmitted,
  ClaimStatus.accepted => context.l10n.claimAccepted,
  ClaimStatus.revisitScheduled => context.l10n.claimRevisitScheduled,
  ClaimStatus.resolved => context.l10n.claimResolved,
  ClaimStatus.rejected => context.l10n.claimRejected,
  ClaimStatus.escalated => context.l10n.claimEscalated,
};

// -------------------------------------------------------------- list --------

/// Every service record, grouped by year and filterable by category.
class RecordsScreen extends ConsumerStatefulWidget {
  const RecordsScreen({super.key});

  @override
  ConsumerState<RecordsScreen> createState() => _RecordsScreenState();
}

class _RecordsScreenState extends ConsumerState<RecordsScreen> {
  int? _category;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final records = ref.watch(myRecordsProvider);
    final now = DateTime.now();
    final all = records.value ?? const <ServiceRecord>[];
    final categories = <int, ServiceRecord>{for (final r in all) r.categoryId: r};
    final visible = all.where((r) => _category == null || r.categoryId == _category).toList();
    final years = <int, List<ServiceRecord>>{};
    for (final r in visible) {
      years.putIfAbsent(r.completedAt.year, () => []).add(r);
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(
              title: l10n.serviceRecords,
              subtitle: l10n.serviceRecordsBody,
              actions: [
                CircleIconButton(
                  icon: Icons.insights_outlined,
                  tooltip: l10n.householdHistory,
                  onPressed: () => context.push(Routes.householdHistory),
                ),
              ],
            ),
            if (categories.length > 1)
              SizedBox(
                height: 44,
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(l10n.all),
                        selected: _category == null,
                        onSelected: (_) => setState(() => _category = null),
                      ),
                    ),
                    for (final r in categories.values)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          avatar: Icon(categoryIcon(r.categoryIcon), size: 16),
                          label: Text(localized(r.categoryName, r.categoryNameNe, context.lang)),
                          selected: _category == r.categoryId,
                          onSelected: (_) => setState(() => _category = r.categoryId),
                        ),
                      ),
                  ],
                ),
              ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => ref.refresh(myRecordsProvider.future),
                child: switch (records) {
                  AsyncData() when visible.isEmpty => ListView(
                    children: [
                      EmptyState(icon: Icons.folder_open_outlined, title: l10n.noRecords, body: l10n.noRecordsBody),
                    ],
                  ),
                  AsyncData() => ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    children: [
                      for (final entry in years.entries) ...[
                        Padding(
                          padding: const EdgeInsets.only(top: 8, bottom: 8),
                          child: Text(
                            context.digits(entry.key),
                            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                        for (final r in entry.value)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: RecordTile(record: r, now: now),
                          ),
                      ],
                    ],
                  ),
                  AsyncError(:final error) => ListView(
                    children: [ErrorRetry(error: error, onRetry: () => ref.invalidate(myRecordsProvider))],
                  ),
                  _ => const Padding(padding: EdgeInsets.all(16), child: SkeletonList()),
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class RecordTile extends StatelessWidget {
  const RecordTile({super.key, required this.record, required this.now});
  final ServiceRecord record;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final r = record;
    return FixitCard(
      onTap: () => context.push(Routes.record(r.id)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconTile(icon: categoryIcon(r.categoryIcon)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  localized(r.serviceName, r.serviceNameNe, context.lang),
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                Text(
                  '${r.pro.fullName} · ${context.shortDate(r.completedAt)} · ${context.npr(r.total)}',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    WarrantyChip(expiresAt: r.warrantyExpiresAt, now: now),
                    if (r.openClaim != null)
                      StatusPill(
                        label: l10n.claimLabel(claimStatusLabel(context, r.openClaim!.status)),
                        foreground: const Color(0xFF3B5BA9),
                        icon: Icons.assignment_outlined,
                      ),
                    if (r.warrantyByFixit) const FixitTeamTag(),
                  ],
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------ detail --------

/// Record detail: scope, parts, labour, total, photos, notes, warranty,
/// invoice number, PDF invoice, and one-tap warranty claim.
class RecordDetailScreen extends ConsumerWidget {
  const RecordDetailScreen({super.key, required this.recordId});
  final String recordId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    ref.listen(bookingChangesProvider, (_, _) => ref.invalidate(myRecordsProvider));
    final records = ref.watch(myRecordsProvider);
    final r = records.value?.where((x) => x.id == recordId).firstOrNull;
    final now = DateTime.now();

    if (r == null) {
      return Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              PageHeader(title: l10n.serviceRecord),
              Expanded(
                child: records.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : EmptyState(icon: Icons.folder_off_outlined, title: l10n.recordNotFound),
              ),
            ],
          ),
        ),
      );
    }
    final active = r.warrantyActive(now);
    final customerName = ref.watch(currentProfileProvider).value?.fullName ?? '';

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(
              title: localized(r.serviceName, r.serviceNameNe, context.lang),
              subtitle: r.invoiceNo,
              actions: [
                CircleIconButton(
                  icon: Icons.picture_as_pdf_outlined,
                  tooltip: l10n.downloadInvoice,
                  onPressed: () => _pdf(context, r, customerName),
                ),
              ],
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                children: [
                  // Warranty card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: active ? const LinearGradient(colors: [Color(0xFF0B7A55), Color(0xFF006C49)]) : null,
                      color: active ? null : theme.colorScheme.surfaceContainerHighest,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.shield, color: active ? FixitColors.mint : theme.colorScheme.onSurfaceVariant),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                active ? l10n.warrantyActiveDays(r.warrantyDaysLeft(now)) : l10n.warrantyExpired,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: active ? Colors.white : null,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          l10n.warrantyUntil(r.warrantyDays, context.longDate(r.warrantyExpiresAt)),
                          style: theme.textTheme.bodyMedium?.copyWith(color: active ? Colors.white : null),
                        ),
                        Text(
                          l10n.bsLabel(context.bs(r.warrantyExpiresAt)),
                          style: theme.textTheme.bodySmall?.copyWith(color: active ? Colors.white70 : null),
                        ),
                        if (r.warrantyByFixit) ...[
                          const SizedBox(height: 8),
                          Text(
                            l10n.warrantyByFixit,
                            style: theme.textTheme.bodySmall?.copyWith(color: active ? FixitColors.mint : null),
                          ),
                        ],
                        if (r.canClaim(now)) ...[
                          const SizedBox(height: 12),
                          FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: FixitColors.primary,
                            ),
                            onPressed: () => context.push(Routes.claim(r.id)),
                            icon: const Icon(Icons.build_circle_outlined),
                            label: Text(l10n.claimWarranty),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (r.claims.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    for (final c in r.claims) _ClaimCard(claim: c),
                  ],
                  const SizedBox(height: 12),
                  FixitCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.scopeOfWork,
                          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 6),
                        if (r.scopeChips.isNotEmpty)
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [for (final s in r.scopeChips) Chip(label: Text(s))],
                          ),
                        if ((r.scopeText ?? '').isNotEmpty) ...[const SizedBox(height: 6), Text(r.scopeText!)],
                        if ((r.proNotes ?? '').isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Text(l10n.proNotes, style: theme.textTheme.labelSmall),
                          Text(r.proNotes!, style: theme.textTheme.bodySmall),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  FixitCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.invoice, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 6),
                        for (final p in r.parts)
                          SummaryRow(label: '${p.name} × ${context.digits(p.qty)}', value: context.npr(p.total)),
                        if (r.parts.isNotEmpty) const Divider(height: 12),
                        SummaryRow(label: l10n.labour, value: context.npr(r.labourCharge)),
                        if (r.visitCharge > 0) SummaryRow(label: l10n.visitCharge, value: context.npr(r.visitCharge)),
                        SummaryRow(label: l10n.parts, value: context.npr(r.partsTotal)),
                        if (r.discount > 0) SummaryRow(label: l10n.discount, value: '− ${context.npr(r.discount)}'),
                        const Divider(height: 12),
                        SummaryRow(label: l10n.total, value: context.npr(r.total), bold: true),
                        SummaryRow(label: l10n.paymentMethod, value: paymentLabel(context, r.payment)),
                        SummaryRow(label: l10n.invoiceNo, value: r.invoiceNo),
                        SummaryRow(label: l10n.completedLabel, value: context.longDate(r.completedAt)),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: () => _pdf(context, r, customerName),
                          icon: const Icon(Icons.download_outlined),
                          label: Text(l10n.downloadInvoice),
                        ),
                      ],
                    ),
                  ),
                  if (r.photos.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    FixitCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.beforeAfter,
                            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final p in r.photos)
                                _SignedPhoto(path: p.path, label: p.kind == 'before' ? l10n.before : l10n.after),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  FixitCard(
                    child: Row(
                      children: [
                        PersonAvatar(name: r.pro.fullName, fixitTeam: r.pro.isFixitTeam, photoUrl: r.pro.avatarUrl),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                r.pro.fullName,
                                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              Text(r.bookingRef, style: theme.textTheme.bodySmall),
                            ],
                          ),
                        ),
                        if (!r.reviewed)
                          TextButton(
                            onPressed: () => context.push(Routes.review(r.bookingId)),
                            child: Text(l10n.rateJob),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => _bookAgain(context, ref, r),
                    icon: const Icon(Icons.replay),
                    label: Text(l10n.bookAgain),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Future<void> _pdf(BuildContext context, ServiceRecord r, String name) async {
    try {
      await Printing.sharePdf(
        bytes: await buildInvoicePdf(r, customerName: name),
        filename: '${r.invoiceNo}.pdf',
      );
    } on Object {
      if (context.mounted) showSnack(context, context.l10n.errorGeneric);
    }
  }

  static Future<void> _bookAgain(BuildContext context, WidgetRef ref, ServiceRecord r) async {
    final services = await ref.read(allServicesProvider.future);
    final s = services.where((x) => x.id == r.serviceId).firstOrNull;
    if (s == null || !context.mounted) return;
    ref.read(bookingDraftProvider.notifier).start(s);
    context.push(Routes.bookDescribe);
  }
}

class _SignedPhoto extends ConsumerWidget {
  const _SignedPhoto({required this.path, required this.label});
  final String path;
  final String label;

  @override
  Widget build(BuildContext context, WidgetRef ref) => FutureBuilder<String?>(
    future: ref.read(bookingRepositoryProvider).signedUrl('record-photos', path).catchError((_) => null),
    builder: (context, snap) => Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: snap.data == null
              ? Container(
                  width: 96,
                  height: 96,
                  color: FixitPalette.of(context).tint,
                  child: const Icon(Icons.photo_outlined),
                )
              : Image.network(snap.data!, width: 96, height: 96, fit: BoxFit.cover, semanticLabel: label),
        ),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    ),
  );
}

class _ClaimCard extends StatelessWidget {
  const _ClaimCard({required this.claim});
  final WarrantyClaim claim;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    const flow = [ClaimStatus.submitted, ClaimStatus.accepted, ClaimStatus.revisitScheduled, ClaimStatus.resolved];
    final idx = flow.indexOf(claim.status);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: FixitCard(
        color: const Color(0xFFEFF4FF),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.warrantyClaim,
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                StatusPill(
                  label: claimStatusLabel(context, claim.status),
                  foreground: switch (claim.status) {
                    ClaimStatus.rejected => FixitColors.error,
                    ClaimStatus.escalated => const Color(0xFF8A5300),
                    ClaimStatus.resolved => FixitColors.primary,
                    _ => const Color(0xFF3B5BA9),
                  },
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(claim.description),
            if (claim.preferredStart != null)
              Text(
                l10n.preferredRevisit(
                  '${context.dayLabel(claim.preferredStart!)}, ${context.time(claim.preferredStart!)}',
                ),
                style: theme.textTheme.bodySmall,
              ),
            if (idx >= 0) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  for (var i = 0; i < flow.length; i++)
                    Expanded(
                      child: Container(
                        height: 6,
                        margin: const EdgeInsets.only(right: 4),
                        decoration: BoxDecoration(
                          color: i <= idx ? FixitColors.primary : FixitColors.outlineSoft,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 6),
            Text(switch (claim.status) {
              ClaimStatus.submitted when claim.respondBy != null => l10n.claimRespondBy(
                '${context.dayLabel(claim.respondBy!)}, ${context.time(claim.respondBy!)}',
              ),
              ClaimStatus.escalated => l10n.claimEscalatedBody,
              ClaimStatus.rejected => l10n.claimRejectedBody(claim.rejectReason ?? '–'),
              _ => '',
            }, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------- claim --------

/// Claim the warranty: describe the issue, add photos, pick a revisit slot.
class ClaimScreen extends ConsumerStatefulWidget {
  const ClaimScreen({super.key, required this.recordId});
  final String recordId;

  @override
  ConsumerState<ClaimScreen> createState() => _ClaimScreenState();
}

class _ClaimScreenState extends ConsumerState<ClaimScreen> {
  final _text = TextEditingController();
  final _photos = <PickedPhoto>[];
  DateTime _day = DateUtils.dateOnly(DateTime.now().add(const Duration(days: 1)));
  int? _hour;
  bool _busy = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _submit(ServiceRecord r) async {
    setState(() => _busy = true);
    final preferred = _hour == null ? null : DateTime(_day.year, _day.month, _day.day, _hour!);
    final id = await guarded(
      context,
      () => ref
          .read(recordRepositoryProvider)
          .createClaim(record: r, description: _text.text.trim(), photos: _photos, preferredStart: preferred),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (id == null) return;
    ref.invalidate(myRecordsProvider);
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.check_circle, color: FixitColors.primary, size: 48),
        title: Text(context.l10n.claimSentTitle),
        content: Text(r.warrantyByFixit ? context.l10n.claimSentFixit : context.l10n.claimSentBody(r.pro.firstName)),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(context.l10n.ok))],
      ),
    );
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final r = ref.watch(myRecordsProvider).value?.where((x) => x.id == widget.recordId).firstOrNull;
    if (r == null) return const DraftLost();
    final today = DateUtils.dateOnly(DateTime.now());
    final valid = _text.text.trim().length >= 5;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(
              title: l10n.claimWarranty,
              subtitle: '${localized(r.serviceName, r.serviceNameNe, context.lang)} · ${r.invoiceNo}',
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                children: [
                  FixitCard(
                    color: FixitColors.mint.withValues(alpha: 0.15),
                    child: Row(
                      children: [
                        const Icon(Icons.shield, color: FixitColors.primary),
                        const SizedBox(width: 10),
                        Expanded(child: Text(l10n.claimIntro(context.longDate(r.warrantyExpiresAt)))),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  LabeledField(
                    label: l10n.whatsWrongNow,
                    child: TextField(
                      controller: _text,
                      maxLines: 4,
                      maxLength: 1000,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(hintText: l10n.claimHint),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(l10n.addPhotosTitle, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  PhotoStrip(
                    photos: _photos,
                    onAdd: () async {
                      final picked = await PhotoPicker.pick(context, max: 4 - _photos.length);
                      setState(() => _photos.addAll(picked.take(4 - _photos.length)));
                    },
                    onRemove: (i) => setState(() => _photos.removeAt(i)),
                  ),
                  const SizedBox(height: 20),
                  Text(l10n.pickRevisit, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                  Text(l10n.pickRevisitBody, style: theme.textTheme.bodySmall),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 44,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        for (var i = 1; i <= 10; i++)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(context.dayLabel(today.add(Duration(days: i)))),
                              selected: DateUtils.isSameDay(_day, today.add(Duration(days: i))),
                              onSelected: (_) => setState(() => _day = today.add(Duration(days: i))),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final h in const [8, 10, 12, 14, 16, 18])
                        ChoiceChip(
                          label: Text(context.time(DateTime(2000, 1, 1, h))),
                          selected: _hour == h,
                          onSelected: (on) => setState(() => _hour = on ? h : null),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(l10n.bsLabel(context.bs(_day)), style: theme.textTheme.bodySmall),
                  const SizedBox(height: 16),
                  Text(
                    l10n.claimHowItWorks,
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            BottomDock(
              child: ActionButton(label: l10n.submitClaim, busy: _busy, onPressed: valid ? () => _submit(r) : null),
            ),
          ],
        ),
      ),
    );
  }
}

// ----------------------------------------------------------- history --------

/// Household history: spend per year, jobs per category, and the next
/// suggested maintenance.
class HouseholdHistoryScreen extends ConsumerWidget {
  const HouseholdHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final history = ref.watch(householdHistoryProvider);
    final now = DateTime.now();
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(title: l10n.householdHistory, subtitle: l10n.householdHistoryBody),
            Expanded(
              child: switch (history) {
                AsyncData(:final value) when value.years.isEmpty => EmptyState(
                  icon: Icons.home_work_outlined,
                  title: l10n.noRecords,
                  body: l10n.noRecordsBody,
                ),
                AsyncData(:final value) => ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  children: [
                    if (value.suggestions.isNotEmpty) ...[
                      SectionTitle(title: l10n.suggestedMaintenance),
                      const SizedBox(height: 8),
                      for (final s in value.suggestions)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: FixitCard(
                            color: FixitPalette.of(context).warningContainer,
                            borderColor: FixitPalette.of(context).warningBorder,
                            child: Row(
                              children: [
                                const IconTile(
                                  icon: Icons.event_repeat,
                                  color: Color(0xFF8A5300),
                                  background: Color(0xFFFFE9B3),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        localized(s.serviceName, s.serviceNameNe, context.lang),
                                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                                      ),
                                      Text(l10n.lastDoneMonths(s.monthsAgo(now)), style: theme.textTheme.bodySmall),
                                    ],
                                  ),
                                ),
                                TextButton(
                                  onPressed: () async {
                                    final services = await ref.read(allServicesProvider.future);
                                    final svc = services.where((x) => x.id == s.serviceId).firstOrNull;
                                    if (svc == null || !context.mounted) return;
                                    ref.read(bookingDraftProvider.notifier).start(svc);
                                    context.push(Routes.bookDescribe);
                                  },
                                  child: Text(l10n.book),
                                ),
                              ],
                            ),
                          ),
                        ),
                      const SizedBox(height: 8),
                    ],
                    SectionTitle(title: l10n.spendPerYear),
                    const SizedBox(height: 8),
                    FixitCard(
                      child: Column(
                        children: [
                          for (final y in value.years)
                            _Bar(
                              label: context.digits(y.year),
                              value: y.total,
                              max: value.years.map((e) => e.total).reduce((a, b) => a > b ? a : b),
                              trailing: '${context.npr(y.total)} · ${l10n.jobsCount(y.jobs)}',
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    SectionTitle(title: l10n.jobsPerCategory),
                    const SizedBox(height: 8),
                    FixitCard(
                      child: Column(
                        children: [
                          for (final c in value.categories)
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: IconTile(icon: categoryIcon(c.icon), size: 40),
                              title: Text(localized(c.name, c.nameNe, context.lang)),
                              subtitle: Text(context.npr(c.total)),
                              trailing: Text(l10n.jobsCount(c.jobs), style: theme.textTheme.labelLarge),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                AsyncError(:final error) => ErrorRetry(
                  error: error,
                  onRetry: () => ref.invalidate(householdHistoryProvider),
                ),
                _ => const Padding(padding: EdgeInsets.all(16), child: SkeletonList()),
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.label, required this.value, required this.max, required this.trailing});
  final String label;
  final int value;
  final int max;
  final String trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(label, style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700)),
              ),
              Text(trailing, style: theme.textTheme.bodySmall),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: max == 0 ? 0 : value / max,
              minHeight: 10,
              backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.1),
            ),
          ),
        ],
      ),
    );
  }
}

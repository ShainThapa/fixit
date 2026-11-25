import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/admin_api.dart';
import '../ui/kit.dart';

const badgeLabels = {
  'id_verified': 'ID verified',
  'trade_certified': 'Trade certified',
  'police_cleared': 'Police cleared',
  'background_checked': 'Background checked',
};

const docLabels = {
  'citizenship_front': 'Citizenship (front)',
  'citizenship_back': 'Citizenship (back)',
  'trade_certificate': 'Trade certificate',
  'police_clearance': 'Police clearance',
  'selfie': 'Selfie with ID',
};

/// Verification desk (Figma screen 3): applicant queue on the left,
/// dossier with documents and the decision bar on the right.
class VerificationSection extends ConsumerStatefulWidget {
  const VerificationSection({super.key});

  @override
  ConsumerState<VerificationSection> createState() => _VerificationSectionState();
}

class _VerificationSectionState extends ConsumerState<VerificationSection> {
  String _tab = 'pending';
  String? _selected;

  @override
  Widget build(BuildContext context) {
    return AsyncView<List<J>>(
      value: ref.watch(prosProvider),
      onRetry: () => ref.invalidate(prosProvider),
      data: (all) {
        final list = all.where((p) => p.s('verification_status') == _tab).toList()
          ..sort((a, b) => (a.t('submitted_at') ?? DateTime(0)).compareTo(b.t('submitted_at') ?? DateTime(0)));
        final sel = all.where((p) => p.id == _selected).firstOrNull ?? list.firstOrNull;
        final theme = Theme.of(context);
        return MasterDetail(
          onCloseDetail: () => setState(() => _selected = null),
          master: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SectionHeader('Professional verification', 'Check documents, set badges and decide.'),
              Wrap(
                spacing: 8,
                children: [
                  for (final t in ['pending', 'needs_info', 'rejected', 'approved', 'draft'])
                    ChoiceChip(
                      label: Text('${titleCase(t)} (${all.where((p) => p.s('verification_status') == t).length})'),
                      selected: _tab == t,
                      onSelected: (_) => setState(() {
                        _tab = t;
                        _selected = null;
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              if (list.isEmpty) const Panel(child: Text('No applicants in this queue.')),
              for (final p in list)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Material(
                    color: p.id == sel?.id ? FixitColors.mint.withValues(alpha: 0.18) : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    child: ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: const BorderSide(color: FixitColors.outlineSoft),
                      ),
                      onTap: () => setState(() => _selected = p.id),
                      leading: CircleAvatar(
                        backgroundColor: FixitColors.mint,
                        child: Text(
                          p.s('full_name').isEmpty ? '?' : p.s('full_name')[0],
                          style: const TextStyle(color: FixitColors.onMint),
                        ),
                      ),
                      title: Text(p.s('full_name'), style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text(
                        '${p.strings('skills').join(', ')} · ${p.i('experience_years')} yrs · ${p.strings('areas').take(2).join(', ')}',
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('${p.l('documents').length}/5 docs', style: theme.textTheme.labelSmall),
                          Text(ago(p.t('submitted_at')), style: theme.textTheme.labelSmall),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
          detail: sel == null ? null : _Dossier(key: ValueKey(sel.id), pro: sel),
        );
      },
    );
  }
}

class _Dossier extends ConsumerStatefulWidget {
  const _Dossier({super.key, required this.pro});
  final J pro;

  @override
  ConsumerState<_Dossier> createState() => _DossierState();
}

class _DossierState extends ConsumerState<_Dossier> {
  late final Set<String> _badges = {
    ...widget.pro.l('badges').map((b) => b.s('badge')),
    if (widget.pro.l('badges').isEmpty) ...{
      if (_has('citizenship_front') && _has('citizenship_back')) 'id_verified',
      if (_has('trade_certificate')) 'trade_certified',
      if (_has('police_clearance')) 'police_cleared',
    },
  };
  late final _note = TextEditingController(text: widget.pro.s('verification_note'));

  bool _has(String doc) => widget.pro.l('documents').any((d) => d.s('type') == doc);

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _decide(String decision) async {
    await act(
      context,
      ref,
      () => ref.read(adminApiProvider).rpc('admin_decide_verification', {
        'p_pro': widget.pro.id,
        'p_decision': decision,
        'p_note': _note.text,
        'p_badges': _badges.toList(),
      }),
      done: switch (decision) {
        'approved' => '${widget.pro.s('full_name')} approved',
        'needs_info' => 'Asked ${widget.pro.s('full_name')} for more information',
        _ => '${widget.pro.s('full_name')} rejected',
      },
      invalidate: [prosProvider],
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.pro;
    final theme = Theme.of(context);
    final decided = p.s('verification_status') == 'approved';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Panel(
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(p.s('full_name'), style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
              Chipish(p.s('verification_status')),
              if (p.s('pro_type') == 'fixit_team') const Chipish('Fixit Team', color: FixitColors.primary),
              const SizedBox(width: 12),
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: FixitColors.primary),
                onPressed: () => _decide('approved'),
                icon: const Icon(Icons.verified),
                label: Text(decided ? 'Update badges' : 'Approve'),
              ),
              OutlinedButton.icon(
                onPressed: () => _decide('needs_info'),
                icon: const Icon(Icons.help_outline),
                label: const Text('Request info'),
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: FixitColors.error),
                onPressed: () => _decide('rejected'),
                icon: const Icon(Icons.block),
                label: const Text('Reject'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Panel(
          title: 'Identity & contact',
          child: Column(
            children: [
              Kv('Phone', p.s('phone')),
              Kv('Email', p.s('email')),
              Kv('Joined', fmtDate(p.t('joined'))),
              Kv('Submitted', fmtDateTime(p.t('submitted_at'))),
              Kv('Account', titleCase(p.s('account_status'))),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Panel(
          title: 'Trade profile',
          child: Column(
            children: [
              Kv('Trades', p.strings('skills').join(', ')),
              Kv('Service areas', p.strings('areas').join(', ')),
              Kv('Base area', p.s('base_area')),
              Kv('Experience', '${p.i('experience_years')} years'),
              Kv('About', p.s('bio')),
              Kv('Warranty policy', p.s('warranty_policy')),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Panel(
          title: 'Documents',
          subtitle: 'Private bucket · links expire after an hour',
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final entry in docLabels.entries)
                Column(
                  children: [
                    if (p.l('documents').where((d) => d.s('type') == entry.key).firstOrNull case final d?)
                      SignedImage(bucket: 'verification-docs', path: d.s('path'), size: 150, label: entry.value)
                    else
                      Container(
                        width: 150,
                        height: 112,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: FixitColors.outlineSoft),
                        ),
                        child: const Text('Not uploaded'),
                      ),
                    const SizedBox(height: 4),
                    Text(entry.value, style: theme.textTheme.labelSmall),
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Panel(
          title: 'Badges to show customers',
          subtitle: 'Each badge shows the date it was checked',
          child: Column(
            children: [
              for (final b in badgeLabels.entries)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _badges.contains(b.key),
                  onChanged: (v) => setState(() => v == true ? _badges.add(b.key) : _badges.remove(b.key)),
                  title: Text(b.value),
                  subtitle: p
                      .l('badges')
                      .where((x) => x.s('badge') == b.key)
                      .firstOrNull
                      ?.let((x) => Text('Checked ${fmtDate(x.t('checked_at'))}')),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Panel(
          title: 'Reviewer note',
          subtitle: 'Sent to the professional for "Request info" and "Reject"',
          child: TextField(
            controller: _note,
            maxLines: 3,
            decoration: const InputDecoration(hintText: 'e.g. The citizenship photo is blurred'),
          ),
        ),
      ],
    );
  }
}

extension Let<T> on T {
  R let<R>(R Function(T) f) => f(this);
}

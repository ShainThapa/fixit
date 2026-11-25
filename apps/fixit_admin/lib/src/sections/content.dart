import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/admin_api.dart';
import '../ui/kit.dart';

/// FAQs shown in the apps, and in-app announcements to customers, pros or
/// everyone.
class ContentSection extends ConsumerStatefulWidget {
  const ContentSection({super.key});

  @override
  ConsumerState<ContentSection> createState() => _ContentSectionState();
}

class _ContentSectionState extends ConsumerState<ContentSection> {
  String _audience = 'everyone';
  final _title = TextEditingController();
  final _body = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _editFaq(J? f) async {
    final v = await editDialog(
      context,
      title: f == null ? 'New FAQ' : 'Edit FAQ',
      fields: [
        field('question', 'Question', f?['question']),
        field('answer', 'Answer', f?['answer'], multiline: true),
        field('question_ne', 'Question (Nepali)', f?['question_ne']),
        field('answer_ne', 'Answer (Nepali)', f?['answer_ne'], multiline: true),
        field('sort_order', 'Order', f?['sort_order'] ?? 0, number: true),
      ],
    );
    if (v == null || !mounted) return;
    await act(
      context,
      ref,
      () => ref.read(adminApiProvider).upsert('faqs', {
        'id': ?f?['id'],
        'question': v['question'],
        'answer': v['answer'],
        'question_ne': v['question_ne']!.isEmpty ? null : v['question_ne'],
        'answer_ne': v['answer_ne']!.isEmpty ? null : v['answer_ne'],
        'sort_order': int.tryParse(v['sort_order']!) ?? 0,
      }),
      done: 'FAQ saved',
      invalidate: [faqsAdminProvider],
    );
  }

  @override
  Widget build(BuildContext context) {
    final faqs = ref.watch(faqsAdminProvider);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionHeader('Content & announcements', 'Help content in both languages, and broadcasts.'),
          Panel(
            title: 'Broadcast an announcement',
            subtitle: 'Appears in the in-app notification centre',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'everyone', label: Text('Everyone')),
                    ButtonSegment(value: 'customers', label: Text('Customers')),
                    ButtonSegment(value: 'pros', label: Text('Professionals')),
                  ],
                  selected: {_audience},
                  onSelectionChanged: (s) => setState(() => _audience = s.first),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _title,
                  decoration: const InputDecoration(labelText: 'Title'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _body,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Message'),
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerLeft,
                  child: FilledButton.icon(
                    onPressed: () async {
                      int sent = 0;
                      final ok = await act(
                        context,
                        ref,
                        () async => sent = (await ref.read(adminApiProvider).rpc('admin_broadcast', {
                          'p_audience': _audience,
                          'p_title': _title.text,
                          'p_body': _body.text,
                        }) as num).toInt(),
                      );
                      if (ok && context.mounted) {
                        toast(context, 'Sent to $sent people');
                        _title.clear();
                        _body.clear();
                      }
                    },
                    icon: const Icon(Icons.campaign_outlined),
                    label: const Text('Send'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Panel(
            title: 'Help & FAQ',
            trailing: FilledButton.tonalIcon(
              onPressed: () => _editFaq(null),
              icon: const Icon(Icons.add),
              label: const Text('FAQ'),
            ),
            child: AsyncView<List<J>>(
              value: faqs,
              onRetry: () => ref.invalidate(faqsAdminProvider),
              data: (list) => Column(
                children: [
                  for (final f in list)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(f.s('question'), style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text(
                        '${f.s('answer')}\n${f.s('question_ne')}',
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      isThreeLine: true,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Edit',
                            onPressed: () => _editFaq(f),
                            icon: const Icon(Icons.edit_outlined),
                          ),
                          IconButton(
                            tooltip: 'Delete',
                            onPressed: () => act(
                              context,
                              ref,
                              () => ref.read(adminApiProvider).delete('faqs', 'id', f.i('id')),
                              done: 'FAQ deleted',
                              invalidate: [faqsAdminProvider],
                            ),
                            icon: const Icon(Icons.delete_outline),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

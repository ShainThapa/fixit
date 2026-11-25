import 'package:fixit_core/fixit_core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderOrFamily;
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nepali_utils/nepali_utils.dart';

import '../data/admin_api.dart';
import 'csv_download.dart';

// ------------------------------------------------------------- formatting ---

String npr(num v) => Npr.format(v);
String fmtDate(DateTime? d) => d == null ? '–' : DateFormat('d MMM yyyy').format(d);
String fmtDateTime(DateTime? d) => d == null ? '–' : DateFormat('d MMM yyyy, h:mm a').format(d);
String fmtBs(DateTime? d) {
  if (d == null) return '';
  try {
    return NepaliDateFormat.yMMMMd().format(d.toNepaliDateTime());
  } on Object {
    return '';
  }
}

String ago(DateTime? d) {
  if (d == null) return '–';
  final m = DateTime.now().difference(d).inMinutes;
  if (m < 1) return 'just now';
  if (m < 60) return '$m min ago';
  if (m < 60 * 24) return '${m ~/ 60} h ago';
  return '${m ~/ (60 * 24)} d ago';
}

String titleCase(String s) => s
    .replaceAll('_', ' ')
    .split(' ')
    .where((w) => w.isNotEmpty)
    .map((w) => w[0].toUpperCase() + w.substring(1))
    .join(' ');

/// Shown after an action: success (green) or the backend's message.
void toast(BuildContext context, String message, {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message), backgroundColor: error ? FixitColors.error : null, width: 420));
}

/// Runs an admin action, shows its outcome, and refreshes [invalidate].
Future<bool> act(
  BuildContext context,
  WidgetRef ref,
  Future<void> Function() action, {
  String? done,
  List<ProviderOrFamily> invalidate = const [],
}) async {
  try {
    await action();
    for (final p in invalidate) {
      ref.invalidate(p);
    }
    ref.invalidate(dashboardProvider);
    ref.invalidate(auditProvider);
    if (context.mounted && done != null) toast(context, done);
    return true;
  } on AppFailure catch (e) {
    if (context.mounted) toast(context, e.message, error: true);
  } on Object catch (e) {
    if (context.mounted) toast(context, '$e', error: true);
  }
  return false;
}

// ----------------------------------------------------------------- pieces ---

/// White rounded panel with an optional title row (Figma cards).
class Panel extends StatelessWidget {
  const Panel({super.key, this.title, this.subtitle, this.trailing, required this.child, this.padding = 16});
  final String? title;
  final String? subtitle;
  final Widget? trailing;
  final Widget child;
  final double padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // A Material (not a coloured Container) so list tiles inside show their
    // ink splashes.
    return Material(
      color: theme.brightness == Brightness.dark ? theme.colorScheme.surfaceContainerHighest : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: FixitColors.outlineSoft),
      ),
      child: Padding(
        padding: EdgeInsets.all(padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (title != null) ...[
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title!, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                        if (subtitle != null)
                          Text(
                            subtitle!,
                            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                          ),
                      ],
                    ),
                  ),
                  ?trailing,
                ],
              ),
              const SizedBox(height: 12),
            ],
            child,
          ],
        ),
      ),
    );
  }
}

class KpiCard extends StatelessWidget {
  const KpiCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.note,
    this.color,
    this.onTap,
  });
  final String label;
  final String value;
  final IconData icon;
  final String? note;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = color ?? FixitColors.primary;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: FixitColors.outlineSoft),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: c.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                child: Icon(icon, color: c),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                    Text(value, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                    if (note != null) Text(note!, style: theme.textTheme.labelSmall?.copyWith(color: c)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Coloured status chip with text (never colour alone).
class Chipish extends StatelessWidget {
  const Chipish(this.label, {super.key, this.color});
  final String label;
  final Color? color;

  static Color colorFor(String status) => switch (status) {
    'approved' ||
    'active' ||
    'completed' ||
    'closed' ||
    'delivered' ||
    'resolved' ||
    'succeeded' ||
    'accepted' ||
    'success' => FixitColors.primary,
    'pending' ||
    'submitted' ||
    'requested' ||
    'placed' ||
    'packed' ||
    'open' ||
    'under_review' => const Color(0xFF3B5BA9),
    'needs_info' ||
    'escalated' ||
    'awaiting_dispatch' ||
    'disputed' ||
    'assisted' ||
    'out_for_delivery' ||
    'on_the_way' ||
    'arrived' ||
    'in_progress' ||
    'revisit_scheduled' => const Color(0xFF8A5300),
    'rejected' ||
    'suspended' ||
    'deleted' ||
    'cancelled' ||
    'cancelled_by_customer' ||
    'cancelled_by_pro' ||
    'expired' ||
    'fail' ||
    'failed' ||
    'refunded' => FixitColors.error,
    _ => FixitColors.textSecondary,
  };

  @override
  Widget build(BuildContext context) {
    final c = color ?? colorFor(label);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: c.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)),
      child: Text(
        titleCase(label),
        style: TextStyle(color: c, fontWeight: FontWeight.w700, fontSize: 12),
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

class Kv extends StatelessWidget {
  const Kv(this.label, this.value, {super.key, this.bold = false});
  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 150,
            child: Text(label, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ),
          Expanded(
            child: SelectableText(
              value.isEmpty ? '–' : value,
              style: theme.textTheme.bodyMedium?.copyWith(fontWeight: bold ? FontWeight.w700 : FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}

/// Async wrapper with loading / error-with-retry states.
class AsyncView<T> extends StatelessWidget {
  const AsyncView({super.key, required this.value, required this.data, required this.onRetry});
  final AsyncValue<T> value;
  final Widget Function(T) data;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => switch (value) {
    AsyncData(:final value) => data(value),
    AsyncError(:final error) => Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.cloud_off_outlined, size: 40),
          const SizedBox(height: 8),
          Text(error is AppFailure ? error.message : 'Could not load this data.'),
          const SizedBox(height: 8),
          OutlinedButton.icon(onPressed: onRetry, icon: const Icon(Icons.refresh), label: const Text('Retry')),
        ],
      ),
    ),
    _ => const Center(child: CircularProgressIndicator()),
  };
}

// ------------------------------------------------------------------ table ---

class Col {
  const Col(this.label, this.value, {this.flex = 2, this.cell, this.numeric = false});
  final String label;

  /// Used for sorting, search and CSV.
  final Object? Function(J row) value;
  final int flex;
  final Widget Function(J row)? cell;
  final bool numeric;
}

typedef RowFilter = ({String label, bool Function(J row) test});

/// Every admin list: search, filter chips, sorting, pagination and CSV export.
class AdminTable extends StatefulWidget {
  const AdminTable({
    super.key,
    required this.rows,
    required this.columns,
    required this.csvName,
    this.filters = const [],
    this.onTap,
    this.selectedId,
    this.pageSize = 20,
    this.actions = const [],
    this.idOf,
  });

  final List<J> rows;
  final List<Col> columns;
  final String csvName;
  final List<RowFilter> filters;
  final ValueChanged<J>? onTap;
  final String? selectedId;
  final int pageSize;
  final List<Widget> actions;
  final String Function(J row)? idOf;

  @override
  State<AdminTable> createState() => _AdminTableState();
}

class _AdminTableState extends State<AdminTable> {
  String _q = '';
  int _filter = 0;
  int? _sortCol;
  bool _asc = true;
  int _page = 0;

  String _text(Object? v) => switch (v) {
    null => '',
    DateTime d => fmtDateTime(d),
    _ => v.toString(),
  };

  List<J> get _visible {
    final q = _q.trim().toLowerCase();
    var list = widget.rows.where((r) {
      if (widget.filters.isNotEmpty && _filter > 0 && !widget.filters[_filter - 1].test(r)) return false;
      if (q.isEmpty) return true;
      return widget.columns.any((c) => _text(c.value(r)).toLowerCase().contains(q));
    }).toList();
    if (_sortCol != null) {
      final c = widget.columns[_sortCol!];
      list.sort((a, b) {
        final x = c.value(a);
        final y = c.value(b);
        final r = x is Comparable && y is Comparable && x.runtimeType == y.runtimeType
            ? Comparable.compare(x, y)
            : _text(x).compareTo(_text(y));
        return _asc ? r : -r;
      });
    }
    return list;
  }

  void _export(List<J> list) {
    String esc(String v) => v.contains(RegExp(r'[",\n]')) ? '"${v.replaceAll('"', '""')}"' : v;
    final csv = StringBuffer()
      ..writeln(widget.columns.map((c) => esc(c.label)).join(','))
      ..writeAll(list.map((r) => '${widget.columns.map((c) => esc(_text(c.value(r)))).join(',')}\n'));
    final name = '${widget.csvName}-${DateFormat('yyyyMMdd-HHmm').format(DateTime.now())}.csv';
    if (!downloadCsv(name, csv.toString())) {
      Clipboard.setData(ClipboardData(text: csv.toString()));
      toast(context, 'CSV copied to the clipboard');
    } else {
      toast(context, 'Downloaded $name');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final list = _visible;
    final pages = (list.length / widget.pageSize).ceil().clamp(1, 9999);
    final page = _page.clamp(0, pages - 1);
    final shown = list.skip(page * widget.pageSize).take(widget.pageSize).toList();
    final idOf = widget.idOf ?? (J r) => r.id;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: 280,
              child: TextField(
                onChanged: (v) => setState(() {
                  _q = v;
                  _page = 0;
                }),
                decoration: const InputDecoration(
                  isDense: true,
                  hintText: 'Search',
                  prefixIcon: Icon(Icons.search, size: 18),
                ),
              ),
            ),
            if (widget.filters.isNotEmpty)
              for (var i = 0; i <= widget.filters.length; i++)
                ChoiceChip(
                  label: Text(i == 0 ? 'All' : widget.filters[i - 1].label),
                  selected: _filter == i,
                  onSelected: (_) => setState(() {
                    _filter = i;
                    _page = 0;
                  }),
                ),
            ...widget.actions,
            OutlinedButton.icon(
              onPressed: () => _export(list),
              icon: const Icon(Icons.download, size: 18),
              label: const Text('CSV'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: FixitColors.outlineSoft),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: const BoxDecoration(
                  color: FixitColors.surfaceMuted,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                ),
                child: Row(
                  children: [
                    for (var i = 0; i < widget.columns.length; i++)
                      Expanded(
                        flex: widget.columns[i].flex,
                        // Gap so right-aligned numbers never touch the next column.
                        child: Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: InkWell(
                            onTap: () => setState(() {
                              _asc = _sortCol == i ? !_asc : true;
                              _sortCol = i;
                            }),
                            child: Row(
                              mainAxisAlignment: widget.columns[i].numeric
                                  ? MainAxisAlignment.end
                                  : MainAxisAlignment.start,
                              children: [
                                Flexible(
                                  child: Text(
                                    widget.columns[i].label.toUpperCase(),
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ),
                                if (_sortCol == i) Icon(_asc ? Icons.arrow_upward : Icons.arrow_downward, size: 12),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (shown.isEmpty)
                const Padding(padding: EdgeInsets.all(24), child: Text('Nothing here'))
              else
                for (final r in shown)
                  Material(
                    color: idOf(r) == widget.selectedId ? FixitColors.mint.withValues(alpha: 0.18) : Colors.transparent,
                    child: InkWell(
                      onTap: widget.onTap == null ? null : () => widget.onTap!(r),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: const BoxDecoration(
                          border: Border(top: BorderSide(color: FixitColors.outlineSoft)),
                        ),
                        child: Row(
                          children: [
                            for (final c in widget.columns)
                              Expanded(
                                flex: c.flex,
                                child: Padding(
                                  padding: const EdgeInsets.only(right: 12),
                                  child: Align(
                                    alignment: c.numeric ? Alignment.centerRight : Alignment.centerLeft,
                                    child:
                                        c.cell?.call(r) ??
                                        Text(_text(c.value(r)), overflow: TextOverflow.ellipsis, maxLines: 2),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Text('${list.length} rows', style: theme.textTheme.bodySmall),
            const Spacer(),
            IconButton(
              tooltip: 'Previous page',
              onPressed: page > 0 ? () => setState(() => _page = page - 1) : null,
              icon: const Icon(Icons.chevron_left),
            ),
            Text('Page ${page + 1} of $pages'),
            IconButton(
              tooltip: 'Next page',
              onPressed: page < pages - 1 ? () => setState(() => _page = page + 1) : null,
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
      ],
    );
  }
}

/// Table on the left, details on the right (Figma master-detail). On narrow
/// screens the detail opens full width instead.
class MasterDetail extends StatelessWidget {
  const MasterDetail({super.key, required this.master, required this.detail, this.onCloseDetail});
  final Widget master;
  final Widget? detail;
  final VoidCallback? onCloseDetail;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        if (c.maxWidth < 1000) {
          if (detail == null) return SingleChildScrollView(padding: const EdgeInsets.all(20), child: master);
          return Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: onCloseDetail,
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Back to list'),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(padding: const EdgeInsets.all(20), child: detail),
              ),
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 7,
              child: SingleChildScrollView(padding: const EdgeInsets.all(20), child: master),
            ),
            if (detail != null)
              Expanded(
                flex: 5,
                child: Container(
                  decoration: const BoxDecoration(
                    border: Border(left: BorderSide(color: FixitColors.outlineSoft)),
                  ),
                  child: SingleChildScrollView(padding: const EdgeInsets.all(20), child: detail),
                ),
              ),
          ],
        );
      },
    );
  }
}

// ---------------------------------------------------------------- dialogs ---

/// Asks for a written reason (audit log justification). Null = cancelled.
Future<String?> askReason(
  BuildContext context, {
  required String title,
  required String action,
  String? hint,
  bool danger = false,
}) {
  final c = TextEditingController();
  return showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: SizedBox(
        width: 420,
        child: TextField(
          controller: c,
          autofocus: true,
          maxLines: 3,
          decoration: InputDecoration(hintText: hint ?? 'Reason (kept in the audit log)'),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          style: danger ? FilledButton.styleFrom(backgroundColor: FixitColors.error) : null,
          onPressed: () => Navigator.pop(context, c.text.trim()),
          child: Text(action),
        ),
      ],
    ),
  );
}

/// A simple form dialog: one text field per entry. Returns the values.
Future<Map<String, String>?> editDialog(
  BuildContext context, {
  required String title,
  required List<({String key, String label, String value, bool number, bool multiline})> fields,
  List<({String key, String label, bool value})> switches = const [],
  Widget? top,
}) {
  final ctrls = {for (final f in fields) f.key: TextEditingController(text: f.value)};
  final flags = {for (final s in switches) s.key: s.value};
  return showDialog<Map<String, String>>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: 520,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ?top,
                for (final f in fields)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: TextField(
                      controller: ctrls[f.key],
                      maxLines: f.multiline ? 3 : 1,
                      keyboardType: f.number ? TextInputType.number : null,
                      decoration: InputDecoration(labelText: f.label),
                    ),
                  ),
                for (final s in switches)
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(s.label),
                    value: flags[s.key]!,
                    onChanged: (v) => setState(() => flags[s.key] = v),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(context, {
              for (final e in ctrls.entries) e.key: e.value.text.trim(),
              for (final e in flags.entries) e.key: '${e.value}',
            }),
            child: const Text('Save'),
          ),
        ],
      ),
    ),
  );
}

({String key, String label, String value, bool number, bool multiline}) field(
  String key,
  String label,
  Object? value, {
  bool number = false,
  bool multiline = false,
}) => (key: key, label: label, value: value?.toString() ?? '', number: number, multiline: multiline);

/// Page title used at the top of each section.
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, this.subtitle, {super.key, this.actions = const []});
  final String title;
  final String subtitle;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                Text(subtitle, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              ],
            ),
          ),
          ...actions,
        ],
      ),
    );
  }
}

/// Signed-URL image thumbnail (private buckets).
class SignedImage extends ConsumerWidget {
  const SignedImage({super.key, required this.bucket, required this.path, this.size = 120, this.label});
  final String bucket;
  final String path;
  final double size;
  final String? label;

  @override
  Widget build(BuildContext context, WidgetRef ref) => FutureBuilder<String?>(
    future: ref.read(adminApiProvider).signedUrl(bucket, path).catchError((_) => null),
    builder: (context, s) {
      final placeholder = Container(
        width: size,
        height: size * 0.75,
        alignment: Alignment.center,
        color: FixitColors.surfaceTint,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.description_outlined),
            if (label != null) Text(label!, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11)),
          ],
        ),
      );
      final img = s.data == null
          ? placeholder
          : Image.network(
              s.data!,
              width: size,
              height: size * 0.75,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => placeholder,
            );
      return InkWell(
        onTap: s.data == null
            ? null
            : () => showDialog<void>(
                context: context,
                builder: (context) => Dialog(child: InteractiveViewer(child: Image.network(s.data!))),
              ),
        child: ClipRRect(borderRadius: BorderRadius.circular(10), child: img),
      );
    },
  );
}

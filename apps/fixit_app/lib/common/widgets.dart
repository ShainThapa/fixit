import 'package:fixit_core/fixit_core.dart';
import 'package:material_ui/material_ui.dart';

import 'format.dart';

/// Maps the catalogue's icon names (set by the admin) to Material icons.
IconData categoryIcon(String name) => switch (name) {
  'plumbing' => Icons.plumbing,
  'electrical_services' => Icons.electrical_services,
  'cleaning_services' => Icons.cleaning_services,
  'carpenter' => Icons.carpenter,
  'kitchen' => Icons.kitchen,
  'local_shipping' => Icons.local_shipping,
  'format_paint' => Icons.format_paint,
  'pest_control' => Icons.pest_control,
  'construction' => Icons.construction,
  'videocam' => Icons.videocam,
  'computer' => Icons.computer,
  'yard' => Icons.yard,
  _ => Icons.home_repair_service,
};

/// Icon for a store category (by position; the admin sets the names).
IconData productCategoryIcon(int index) => switch (index % 4) {
  0 => Icons.water_drop_outlined,
  1 => Icons.cable_outlined,
  2 => Icons.cleaning_services_outlined,
  _ => Icons.handyman_outlined,
};

/// Shows a floating snackbar, replacing any visible one.
void showSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// Runs a backend action and shows its failure message instead of
/// throwing. Returns null when it failed.
Future<T?> guarded<T>(BuildContext context, Future<T> Function() action) async {
  try {
    return await action();
  } on AppFailure catch (e) {
    if (context.mounted) showSnack(context, e.message);
  } on Exception {
    if (context.mounted) showSnack(context, context.l10n.errorGeneric);
  }
  return null;
}

/// White rounded card with the soft outline used across the Figma screens.
class FixitCard extends StatelessWidget {
  const FixitCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(FixitSpacing.md),
    this.onTap,
    this.color,
    this.borderColor,
    this.radius = FixitRadius.card,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;
  final Color? borderColor;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: BorderSide(color: borderColor ?? (dark ? theme.colorScheme.outlineVariant : FixitColors.outlineSoft)),
    );
    return Material(
      color: color ?? FixitPalette.of(context).card,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Rounded tinted square holding an icon (list rows, cards).
class IconTile extends StatelessWidget {
  const IconTile({super.key, required this.icon, this.size = 44, this.color, this.background});
  final IconData icon;
  final double size;
  final Color? color;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: background ?? primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(size >= 44 ? 12 : 10),
        ),
        child: Icon(icon, size: size * 0.5, color: color ?? primary),
      ),
    );
  }
}

/// "Services ........ See all →"
class SectionTitle extends StatelessWidget {
  const SectionTitle({super.key, required this.title, this.subtitle, this.action, this.onAction});
  final String title;
  final String? subtitle;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(fontSize: 18, fontWeight: FontWeight.w700),
                ),
              ),
              if (subtitle != null)
                Text(subtitle!, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            ],
          ),
        ),
        if (action != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(textStyle: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [Text(action!), const SizedBox(width: 2), const Icon(Icons.arrow_forward, size: 14)],
            ),
          ),
      ],
    );
  }
}

/// Small status pill. Always has text, so colour is never the only signal.
class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.label, this.foreground, this.background, this.icon, this.dot = false});
  final String label;
  final Color? foreground;
  final Color? background;
  final IconData? icon;
  final bool dot;

  @override
  Widget build(BuildContext context) {
    final fg = foreground ?? Theme.of(context).colorScheme.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background ?? fg.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(FixitRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot) ...[
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
          ],
          if (icon != null) ...[Icon(icon, size: 13, color: fg), const SizedBox(width: 4)],
          Flexible(
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(color: fg, fontWeight: FontWeight.w700, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}

/// 44 dp circle icon button (48 dp tap area) with an optional dot badge.
class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.tooltip,
    this.badge = 0,
    this.filled = false,
  });
  final IconData icon;
  final VoidCallback? onPressed;
  final String tooltip;
  final int badge;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final button = IconButton(
      onPressed: onPressed,
      tooltip: badge > 0 ? '$tooltip ($badge)' : tooltip,
      icon: Icon(icon, size: 20),
      style: IconButton.styleFrom(
        fixedSize: const Size.square(44),
        backgroundColor: filled ? scheme.primary : FixitPalette.of(context).panel,
        foregroundColor: filled ? scheme.onPrimary : scheme.onSurface,
      ),
    );
    if (badge <= 0) return button;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        button,
        Positioned(
          right: 4,
          top: 4,
          child: ExcludeSemantics(
            child: Container(
              constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
              padding: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: FixitColors.error,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              child: Text(
                badge > 9 ? '9+' : '$badge',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Screen header from the Figma pages: round back button, bold title,
/// optional subtitle and round action buttons.
class PageHeader extends StatelessWidget {
  const PageHeader({super.key, required this.title, this.subtitle, this.onBack, this.actions = const []});
  final String title;
  final String? subtitle;
  final VoidCallback? onBack;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final canPop = Navigator.of(context).canPop();
    final back = onBack ?? (canPop ? () => Navigator.of(context).maybePop() : null);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Row(
        children: [
          if (back != null) ...[
            CircleIconButton(icon: Icons.arrow_back, onPressed: back, tooltip: context.l10n.back),
            const SizedBox(width: 8),
          ] else
            const SizedBox(width: 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 20,
                      letterSpacing: -0.4,
                    ),
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
              ],
            ),
          ),
          for (final a in actions) Padding(padding: const EdgeInsets.only(left: 6), child: a),
        ],
      ),
    );
  }
}

/// Centered icon, title, body and optional action for empty lists.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, this.body, this.action, this.onAction});
  final IconData icon;
  final String title;
  final String? body;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconTile(icon: icon, size: 64),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          if (body != null) ...[
            const SizedBox(height: 6),
            Text(
              body!,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
          if (action != null) ...[const SizedBox(height: 16), FilledButton(onPressed: onAction, child: Text(action!))],
        ],
      ),
    );
  }
}

/// Error card with a retry button (every async screen uses it).
class ErrorRetry extends StatelessWidget {
  const ErrorRetry({super.key, required this.onRetry, this.error});
  final VoidCallback onRetry;
  final Object? error;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final message = error is AppFailure ? (error! as AppFailure).message : l10n.errorGeneric;
    return Padding(
      padding: const EdgeInsets.all(FixitSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const IconTile(icon: Icons.cloud_off_outlined, size: 56),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          OutlinedButton.icon(onPressed: onRetry, icon: const Icon(Icons.refresh), label: Text(l10n.retry)),
        ],
      ),
    );
  }
}

/// Loading placeholder rows (skeletons) for lists.
class SkeletonList extends StatelessWidget {
  const SkeletonList({super.key, this.count = 3, this.height = 96});
  final int count;
  final double height;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerHighest;
    return Semantics(
      label: context.l10n.loading,
      child: Column(
        children: [
          for (var i = 0; i < count; i++)
            Container(
              height: height,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(FixitRadius.card)),
            ),
        ],
      ),
    );
  }
}

/// Round avatar: the person's photo when they have one, otherwise initials,
/// with a green shield for Fixit Team members.
class PersonAvatar extends StatelessWidget {
  const PersonAvatar({super.key, required this.name, this.size = 48, this.fixitTeam = false, this.photoUrl});
  final String name;
  final double size;
  final bool fixitTeam;
  final String? photoUrl;

  @override
  Widget build(BuildContext context) {
    final initials = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p.characters.first.toUpperCase())
        .join();
    final primary = Theme.of(context).colorScheme.primary;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: size,
              height: size,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: FixitColors.mint.withValues(alpha: 0.45),
                border: Border.all(color: primary.withValues(alpha: 0.25), width: 2),
              ),
              child: photoUrl == null
                  ? Text(
                      initials,
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: size * 0.34, color: FixitColors.onMint),
                    )
                  : ClipOval(
                      child: Image.network(
                        photoUrl!,
                        width: size,
                        height: size,
                        fit: BoxFit.cover,
                        // Offline or a removed photo: fall back to initials.
                        errorBuilder: (_, _, _) => Text(
                          initials,
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: size * 0.34, color: FixitColors.onMint),
                        ),
                      ),
                    ),
            ),
            if (fixitTeam)
              Positioned(
                right: -2,
                bottom: -2,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: Icon(Icons.shield, size: size * 0.22, color: Colors.white),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// "★ 4.8"
class RatingPill extends StatelessWidget {
  const RatingPill({super.key, required this.rating, this.count});
  final double rating;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final text = rating > 0 ? rating.toStringAsFixed(1) : '–';
    return Semantics(
      label: context.l10n.ratingLabel(text),
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF7E0),
          borderRadius: BorderRadius.circular(FixitRadius.pill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.star_rounded, size: 14, color: Color(0xFFB7791F)),
            const SizedBox(width: 2),
            Text(
              count == null ? context.digits(text) : '${context.digits(text)} (${context.digits(count!)})',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF7A4F0D)),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Fixit Team" shield chip: employed and trained by Fixit.
class FixitTeamTag extends StatelessWidget {
  const FixitTeamTag({super.key, this.long = false});
  final bool long;

  @override
  Widget build(BuildContext context) => StatusPill(
    label: long ? context.l10n.fixitTeamBadgeLong : context.l10n.fixitTeamBadge,
    icon: Icons.shield,
    foreground: FixitColors.onMint,
    background: FixitColors.mint.withValues(alpha: 0.45),
  );
}

/// Translucent bottom bar holding the primary action (thumb zone).
class BottomDock extends StatelessWidget {
  const BottomDock({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.96),
        border: const Border(top: BorderSide(color: Color(0x33C5C6CD))),
      ),
      child: SafeArea(top: false, child: child),
    );
  }
}

/// "Step 2 of 5" bar with a title, used by the booking flow.
class FlowProgress extends StatelessWidget {
  const FlowProgress({super.key, required this.step, required this.total, required this.title});
  final int step;
  final int total;
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.stepOf(context.digits(step), context.digits(total)),
            style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.primary, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: step / total,
              minHeight: 6,
              backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.12),
            ),
          ),
          const SizedBox(height: 14),
          Semantics(
            header: true,
            child: Text(
              title,
              style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700, fontSize: 24),
            ),
          ),
        ],
      ),
    );
  }
}

/// − 1 + quantity stepper with 48 dp buttons.
class QtyStepper extends StatelessWidget {
  const QtyStepper({super.key, required this.value, required this.onChanged, this.min = 1, this.max = 50});
  final int value;
  final ValueChanged<int> onChanged;
  final int min;
  final int max;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: FixitColors.outlineSoft),
        borderRadius: BorderRadius.circular(FixitRadius.control),
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: l10n.decrease,
            onPressed: value > min ? () => onChanged(value - 1) : null,
            icon: const Icon(Icons.remove, size: 18),
          ),
          Semantics(
            label: l10n.quantityLabel(value),
            excludeSemantics: true,
            child: SizedBox(
              width: 28,
              child: Text(
                context.digits(value),
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          IconButton(
            tooltip: l10n.increase,
            onPressed: value < max ? () => onChanged(value + 1) : null,
            icon: const Icon(Icons.add, size: 18),
          ),
        ],
      ),
    );
  }
}

/// A label/value row for receipts and summaries.
class SummaryRow extends StatelessWidget {
  const SummaryRow({super.key, required this.label, required this.value, this.bold = false, this.valueColor});
  final String label;
  final String value;
  final bool bold;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = bold
        ? theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)
        : theme.textTheme.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: LayoutBuilder(
        builder: (context, c) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(label, style: bold ? style : style?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            ),
            const SizedBox(width: 12),
            // Long values (dates, addresses) wrap at 60% of the row instead
            // of overflowing; short ones stay on the right edge.
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: c.maxWidth * 0.6),
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: style?.copyWith(color: valueColor, fontWeight: bold ? FontWeight.w700 : FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Grey rounded placeholder for product images (with the category icon).
class ProductImage extends StatelessWidget {
  const ProductImage({super.key, required this.product, this.height = 120, this.iconIndex = 0});
  final Product product;
  final double height;
  final int iconIndex;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final placeholder = Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(color: FixitPalette.of(context).tint, borderRadius: BorderRadius.circular(12)),
      child: Icon(productCategoryIcon(iconIndex), size: height * 0.36, color: primary.withValues(alpha: 0.7)),
    );
    if (product.imageUrl == null) return ExcludeSemantics(child: placeholder);
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.network(
        product.imageUrl!,
        height: height,
        width: double.infinity,
        fit: BoxFit.cover,
        semanticLabel: product.name,
        errorBuilder: (_, _, _) => placeholder,
      ),
    );
  }
}

/// Yes/No confirmation dialog. Returns true on "Yes".
Future<bool> confirmDialog(
  BuildContext context,
  String title,
  String body, {
  String? yes,
  bool destructive = false,
}) async {
  final l10n = context.l10n;
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.no)),
        FilledButton(
          style: destructive ? FilledButton.styleFrom(backgroundColor: FixitColors.error) : null,
          onPressed: () => Navigator.pop(context, true),
          child: Text(yes ?? l10n.yes),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// A dialog with a message and a text box; returns the text on [confirm], or
/// null when cancelled. The dialog owns its controller so it stays alive
/// until the dialog has finished closing.
Future<String?> showTextDialog(
  BuildContext context, {
  required String title,
  required String body,
  required String hint,
  required String confirm,
  required String cancel,
  bool danger = false,
  int maxLines = 1,
  int? maxLength,
}) => showDialog<String>(
  context: context,
  builder: (_) => _TextDialog(
    title: title,
    body: body,
    hint: hint,
    confirm: confirm,
    cancel: cancel,
    danger: danger,
    maxLines: maxLines,
    maxLength: maxLength,
  ),
);

class _TextDialog extends StatefulWidget {
  const _TextDialog({
    required this.title,
    required this.body,
    required this.hint,
    required this.confirm,
    required this.cancel,
    required this.danger,
    required this.maxLines,
    required this.maxLength,
  });
  final String title, body, hint, confirm, cancel;
  final bool danger;
  final int maxLines;
  final int? maxLength;

  @override
  State<_TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<_TextDialog> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(widget.body),
        const SizedBox(height: 12),
        TextField(
          controller: _text,
          maxLines: widget.maxLines,
          maxLength: widget.maxLength,
          decoration: InputDecoration(hintText: widget.hint),
        ),
      ],
    ),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: Text(widget.cancel)),
      FilledButton(
        style: widget.danger ? FilledButton.styleFrom(backgroundColor: FixitColors.error) : null,
        onPressed: () => Navigator.pop(context, _text.text),
        child: Text(widget.confirm),
      ),
    ],
  );
}

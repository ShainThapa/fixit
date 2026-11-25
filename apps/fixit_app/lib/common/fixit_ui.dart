import 'package:fixit_core/fixit_core.dart';
import 'package:material_ui/material_ui.dart';

/// Shared building blocks for the Figma "FixIt OS" look: brand header,
/// round back button, navy action button, step dots, labelled fields.

const _logoAsset = 'assets/fixit_logo.png';

/// The app icon on a white rounded tile.
class FixitLogoMark extends StatelessWidget {
  const FixitLogoMark({super.key, this.size = 32});
  final double size;

  @override
  Widget build(BuildContext context) {
    final radius = size >= 64 ? 16.0 : 8.0;
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.125),
      decoration: BoxDecoration(
        color: FixitColors.surface, // logo artwork needs a white tile
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: FixitColors.outlineSoft),
        boxShadow: const [BoxShadow(color: Color(0x0D000000), blurRadius: 2, offset: Offset(0, 1))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius * 0.75),
        child: Image.asset(_logoAsset, fit: BoxFit.contain),
      ),
    );
  }
}

/// Logo tile + "Fixit" wordmark + mint "OS" pill, as in the Figma header.
class FixitBrandTitle extends StatelessWidget {
  const FixitBrandTitle({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      header: true,
      label: context.l10n.appName,
      excludeSemantics: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const FixitLogoMark(),
            const SizedBox(width: FixitSpacing.sm),
            Text(
              context.l10n.appName,
              style: text.titleMedium?.copyWith(fontSize: 17, fontWeight: FontWeight.w700, letterSpacing: -0.425),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: FixitColors.mint.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(FixitRadius.pill),
              ),
              child: Text(
                'OS',
                style: text.labelSmall?.copyWith(fontSize: 11, fontWeight: FontWeight.w600, color: FixitColors.onMint),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 36 dp white circle with a back arrow; the tap area stays 48 dp.
class CircleBackButton extends StatelessWidget {
  const CircleBackButton({super.key, required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: context.l10n.back,
      icon: const Icon(Icons.arrow_back, size: 18),
      style: IconButton.styleFrom(
        fixedSize: const Size.square(36),
        minimumSize: const Size.square(36),
        backgroundColor: FixitColors.surface.withValues(alpha: 0.8),
        foregroundColor: FixitColors.textPrimary,
        side: const BorderSide(color: FixitColors.outlineSoft),
        tapTargetSize: MaterialTapTargetSize.padded,
      ),
    );
  }
}

/// 56 dp header: optional back button, centred brand, optional trailing.
/// The back button shows only when [onBack] is given or the route can pop.
class FixitTopBar extends StatelessWidget {
  const FixitTopBar({super.key, this.onBack, this.trailing, this.showBack = true});

  final VoidCallback? onBack;
  final Widget? trailing;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final navigator = Navigator.of(context);
    final back = onBack ?? (navigator.canPop() ? navigator.pop : null);
    return SizedBox(
      height: 56,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: NavigationToolbar(
          leading: showBack && back != null ? Center(widthFactor: 1, child: CircleBackButton(onPressed: back)) : null,
          middle: const FixitBrandTitle(),
          trailing: trailing,
        ),
      ),
    );
  }
}

/// Label above a field; screen readers hear the label on the field.
class LabeledField extends StatelessWidget {
  const LabeledField({super.key, required this.label, required this.child, this.trailing, this.caps = false});

  final String label;
  final Widget child;
  final Widget? trailing;

  /// Small uppercase label (profile form) instead of the default 12 dp label.
  final bool caps;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelMedium?.copyWith(
      fontSize: caps ? 11 : 12,
      fontWeight: caps ? FontWeight.w600 : FontWeight.w500,
      letterSpacing: caps ? 0.55 : 0.24,
      color: caps ? Theme.of(context).colorScheme.onSurfaceVariant : null,
    );
    // The visible label is hidden from screen readers and re-attached to the
    // field itself, so it is announced together with the field.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: ExcludeSemantics(child: Text(caps ? label.toUpperCase() : label, style: style)),
            ),
            ?trailing,
          ],
        ),
        const SizedBox(height: 6),
        Semantics(label: label, child: child),
      ],
    );
  }
}

/// Navy primary button with a trailing arrow. [pill] gives the fully
/// rounded shape used on the onboarding slides.
class ActionButton extends StatelessWidget {
  const ActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.busy = false,
    this.pill = false,
    this.arrow = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool busy;
  final bool pill;
  final bool arrow;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: busy ? null : onPressed,
        style: pill ? FilledButton.styleFrom(shape: const StadiumBorder()) : null,
        child: busy
            ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(child: Text(label, textAlign: TextAlign.center)),
                  if (arrow) ...[const SizedBox(width: FixitSpacing.sm), const Icon(Icons.arrow_forward, size: 16)],
                ],
              ),
      ),
    );
  }
}

/// Progress dots: past and current are green, current is a wide pill.
class StepDots extends StatelessWidget {
  const StepDots({super.key, required this.count, required this.index});
  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return ExcludeSemantics(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < count; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: i == index ? 28 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: i <= index ? primary : FixitColors.outline.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(FixitRadius.pill),
              ),
            ),
        ],
      ),
    );
  }
}

/// Soft mint glow at the top of the screen (light mode only).
class FixitBackdrop extends StatelessWidget {
  const FixitBackdrop({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (Theme.of(context).brightness == Brightness.dark) return child;
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0, -1.1),
          radius: 1.3,
          colors: [Color(0xFFDCFCE7), Color(0xFFF0FDF4), FixitColors.background],
          stops: [0, 0.45, 1],
        ),
      ),
      child: child,
    );
  }
}

/// Small rounded pill with an optional leading icon.
class InfoPill extends StatelessWidget {
  const InfoPill({super.key, required this.label, this.icon, this.color, this.foreground});

  final String label;
  final IconData? icon;
  final Color? color;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final fg = foreground ?? Theme.of(context).colorScheme.onSurfaceVariant;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color ?? FixitPalette.of(context).panel,
        borderRadius: BorderRadius.circular(FixitRadius.pill),
        border: Border.all(color: FixitColors.outlineSoft),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 14, color: fg), const SizedBox(width: 6)],
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.44, color: fg),
            ),
          ),
        ],
      ),
    );
  }
}

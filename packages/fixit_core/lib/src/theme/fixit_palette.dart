import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// Fixit colours that change between light and dark themes but have no
/// Material [ColorScheme] slot. Read with `FixitPalette.of(context)`.
///
/// Text drawn on these surfaces should use the theme's text colours
/// (`onSurface` / `onSurfaceVariant`); every pair is ≥ 4.5:1 in both themes.
@immutable
class FixitPalette extends ThemeExtension<FixitPalette> {
  const FixitPalette({
    required this.card,
    required this.panel,
    required this.tint,
    required this.warning,
    required this.warningContainer,
    required this.warningBorder,
  });

  // Ratios below are checked by apps/fixit_app/test/palette_contrast_test.dart.

  /// Plain card / bubble background (white in light theme).
  final Color card;

  /// Tinted panel / summary card behind body text (e.g. "Cost & payout").
  final Color panel;

  /// Small tinted fills: icon pills, photo placeholders, segmented tabs.
  final Color tint;

  /// Amber used for warning icons and text.
  final Color warning;

  /// Background of an amber notice card ("Warranties expiring soon").
  final Color warningContainer;
  final Color warningBorder;

  static const light = FixitPalette(
    card: FixitColors.surface,
    panel: FixitColors.surfaceMuted, // textPrimary 15.6:1, textSecondary 8.5:1
    tint: FixitColors.surfaceTint,
    warning: FixitColors.warning, // on warningContainer 5.9:1
    warningContainer: Color(0xFFFFF7E0), // textPrimary 16.1:1
    warningBorder: Color(0xFFF5D58A),
  );

  static const dark = FixitPalette(
    card: FixitColors.surfaceMutedDark, // same as the dark card theme
    panel: Color(0xFF26332C), // onSurface 10.2:1, onSurfaceVariant 7.8:1
    tint: Color(0xFF2E3D35), // onSurface 8.9:1
    warning: Color(0xFFF2C36B),
    warningContainer: Color(0xFF33290F), // onSurface 11.1:1
    warningBorder: Color(0xFF6B5321),
  );

  static FixitPalette of(BuildContext context) =>
      Theme.of(context).extension<FixitPalette>() ?? (Theme.of(context).brightness == Brightness.dark ? dark : light);

  @override
  FixitPalette copyWith({
    Color? card,
    Color? panel,
    Color? tint,
    Color? warning,
    Color? warningContainer,
    Color? warningBorder,
  }) => FixitPalette(
    card: card ?? this.card,
    panel: panel ?? this.panel,
    tint: tint ?? this.tint,
    warning: warning ?? this.warning,
    warningContainer: warningContainer ?? this.warningContainer,
    warningBorder: warningBorder ?? this.warningBorder,
  );

  @override
  FixitPalette lerp(FixitPalette? other, double t) {
    if (other == null) return this;
    return FixitPalette(
      card: Color.lerp(card, other.card, t)!,
      panel: Color.lerp(panel, other.panel, t)!,
      tint: Color.lerp(tint, other.tint, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningContainer: Color.lerp(warningContainer, other.warningContainer, t)!,
      warningBorder: Color.lerp(warningBorder, other.warningBorder, t)!,
    );
  }
}

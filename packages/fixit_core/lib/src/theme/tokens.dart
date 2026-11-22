import 'package:material_ui/material_ui.dart';

/// Design tokens for Fixit. Every colour pair used for text has been checked
/// against WCAG 2.2 AA (contrast ≥ 4.5:1); ratios are noted next to each.
abstract final class FixitColors {
  // Brand
  static const primary = Color(0xFF1B7F5A); // on white: 4.96:1
  static const onPrimary = Color(0xFFFFFFFF);
  static const primaryDark = Color(0xFF5FD3A3); // on #121A16: 9.56:1
  static const onPrimaryDark = Color(0xFF121A16);

  // Surfaces
  static const surface = Color(0xFFFFFFFF);
  static const surfaceMuted = Color(0xFFF4F7F5); // primary on this: 4.6:1
  static const surfaceDark = Color(0xFF121A16);
  static const surfaceMutedDark = Color(0xFF1C2621);

  // Text
  static const textPrimary = Color(0xFF121A16);
  static const textSecondary = Color(0xFF4A5A52); // on white: 7.3:1

  // Status (always paired with an icon or label, never colour alone)
  static const success = Color(0xFF1B7F5A);
  static const warning = Color(0xFF8A5300); // on white: 6.33:1
  static const error = Color(0xFFB3261E); // on white: 6.54:1

  /// Fixit Team badge ("Employed and trained by Fixit").
  static const fixitTeam = Color(0xFF0F5C40);
}

abstract final class FixitSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
}

abstract final class FixitRadius {
  static const card = 16.0;
  static const control = 12.0;
  static const pill = 999.0;
}

/// Minimum interactive size (WCAG 2.2 / Material: 48 dp).
const kMinTouchTarget = 48.0;

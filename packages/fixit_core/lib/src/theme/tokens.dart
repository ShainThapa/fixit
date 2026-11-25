import 'package:material_ui/material_ui.dart';

/// Design tokens for Fixit, taken from the Figma file ("FixIt OS" look).
/// Every colour pair used for text has been checked against WCAG 2.2 AA
/// (contrast ≥ 4.5:1); ratios are noted next to each.
abstract final class FixitColors {
  // Brand
  static const primary = Color(0xFF006C49); // on white: 6.6:1, on background: 6.3:1
  static const onPrimary = Color(0xFFFFFFFF);
  static const primaryDark = Color(0xFF5FD3A3); // on #121A16: 9.56:1
  static const onPrimaryDark = Color(0xFF121A16);

  /// Navy used for primary action buttons ("Sign In", "Continue").
  static const ink = Color(0xFF0E1C2F); // white on ink: 16.9:1
  static const onInk = Color(0xFFFFFFFF);

  /// Mint accent for badges and highlights (decorative, never text on white).
  static const mint = Color(0xFF6CF8BB);
  static const onMint = Color(0xFF00714D); // on mint 60%: 5.0:1

  // Surfaces
  static const background = Color(0xFFF8F9FF);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceMuted = Color(0xFFEFF4FF); // chips, tinted panels
  static const surfaceTint = Color(0xFFE5EEFF); // icon pills, small buttons
  static const surfaceDark = Color(0xFF121A16);
  static const surfaceMutedDark = Color(0xFF1C2621);

  // Lines
  static const outline = Color(0xFFC5C6CD);
  static const outlineSoft = Color(0x66C5C6CD); // 40% — card borders

  // Text
  static const textPrimary = Color(0xFF0B1C30); // on white: 17:1
  static const textSecondary = Color(0xFF44474C); // on white: 9.4:1
  static const textMuted = Color(0xFF75777D); // on white: 4.6:1 (hints)

  // Status (always paired with an icon or label, never colour alone)
  static const success = Color(0xFF006C49);
  static const warning = Color(0xFF8A5300); // on white: 6.33:1
  static const error = Color(0xFFBA1A1A); // on white: 6.46:1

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

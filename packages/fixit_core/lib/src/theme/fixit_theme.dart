import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import 'fixit_palette.dart';
import 'tokens.dart';

/// Light and dark Material 3 themes built from [FixitColors].
abstract final class FixitTheme {
  /// Plus Jakarta Sans via google_fonts. Tests set this to false (no network
  /// in tests); the default Material font is used instead.
  static bool useGoogleFonts = true;

  static ThemeData light() => _build(
    ColorScheme.fromSeed(
      seedColor: FixitColors.primary,
      primary: FixitColors.primary,
      onPrimary: FixitColors.onPrimary,
      surface: FixitColors.background,
      onSurface: FixitColors.textPrimary,
      onSurfaceVariant: FixitColors.textSecondary,
      surfaceContainerLowest: FixitColors.surface,
      surfaceContainerHighest: FixitColors.surfaceMuted,
      outline: FixitColors.outline,
      outlineVariant: FixitColors.outlineSoft,
      inverseSurface: FixitColors.ink,
      onInverseSurface: FixitColors.onInk,
      error: FixitColors.error,
    ),
  );

  static ThemeData dark() => _build(
    ColorScheme.fromSeed(
      seedColor: FixitColors.primary,
      brightness: Brightness.dark,
      primary: FixitColors.primaryDark,
      onPrimary: FixitColors.onPrimaryDark,
      surface: FixitColors.surfaceDark,
      surfaceContainerHighest: FixitColors.surfaceMutedDark,
    ),
  );

  static ThemeData _build(ColorScheme scheme) {
    final base = ThemeData(colorScheme: scheme, useMaterial3: true);
    final isLight = scheme.brightness == Brightness.light;
    final controlRadius = BorderRadius.circular(FixitRadius.control);
    final controlShape = RoundedRectangleBorder(borderRadius: controlRadius);
    const buttonSize = Size(kMinTouchTarget, kMinTouchTarget);
    final textTheme = useGoogleFonts ? GoogleFonts.plusJakartaSansTextTheme(base.textTheme) : base.textTheme;
    final buttonText = textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600, letterSpacing: 0.14);
    // Primary actions are navy in the light design; dark mode keeps the
    // bright green so they stand out on a dark background.
    final actionBg = isLight ? FixitColors.ink : scheme.primary;
    final actionFg = isLight ? FixitColors.onInk : scheme.onPrimary;
    final cardSurface = isLight ? FixitColors.surface : scheme.surfaceContainerHighest;
    final fieldBorder = BorderSide(color: isLight ? FixitColors.outline : scheme.outline);

    return base.copyWith(
      extensions: [if (isLight) FixitPalette.light else FixitPalette.dark],
      textTheme: textTheme.apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface),
      scaffoldBackgroundColor: scheme.surface,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: scheme.onSurface),
      ),
      cardTheme: CardThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(FixitRadius.card),
          side: BorderSide(color: isLight ? FixitColors.outlineSoft : scheme.outlineVariant),
        ),
        elevation: 0,
        color: cardSurface,
        margin: EdgeInsets.zero,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: buttonSize,
          shape: controlShape,
          backgroundColor: actionBg,
          foregroundColor: actionFg,
          textStyle: buttonText,
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: buttonSize,
          shape: controlShape,
          backgroundColor: cardSurface,
          foregroundColor: scheme.onSurface,
          textStyle: buttonText,
          side: BorderSide(color: isLight ? const Color(0x99C5C6CD) : scheme.outline),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(minimumSize: const Size(kMinTouchTarget, kMinTouchTarget), textStyle: buttonText),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardSurface,
        hintStyle: textTheme.bodyMedium?.copyWith(color: isLight ? FixitColors.textMuted : scheme.onSurfaceVariant),
        prefixIconColor: scheme.onSurfaceVariant,
        suffixIconColor: scheme.onSurfaceVariant,
        border: OutlineInputBorder(borderRadius: controlRadius, borderSide: fieldBorder),
        enabledBorder: OutlineInputBorder(borderRadius: controlRadius, borderSide: fieldBorder),
        focusedBorder: OutlineInputBorder(
          borderRadius: controlRadius,
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: controlRadius,
          borderSide: BorderSide(color: scheme.error, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: controlRadius,
          borderSide: BorderSide(color: scheme.error, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: FixitSpacing.md, vertical: 14),
      ),
      chipTheme: base.chipTheme.copyWith(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(FixitRadius.pill)),
      ),
      dividerTheme: DividerThemeData(
        color: isLight ? const Color(0x80C5C6CD) : scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          backgroundColor: cardSurface,
          selectedBackgroundColor: scheme.primary.withValues(alpha: 0.12),
          selectedForegroundColor: scheme.primary,
          side: fieldBorder,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: controlShape,
        backgroundColor: isLight ? FixitColors.ink : null,
      ),
    );
  }
}

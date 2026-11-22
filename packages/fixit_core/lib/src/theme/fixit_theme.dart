import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import 'tokens.dart';

/// Light and dark Material 3 themes built from [FixitColors].
abstract final class FixitTheme {
  /// Inter via google_fonts. Tests set this to false (no network in tests);
  /// the default Material font is used instead.
  static bool useGoogleFonts = true;

  static ThemeData light() => _build(
    ColorScheme.fromSeed(
      seedColor: FixitColors.primary,
      primary: FixitColors.primary,
      onPrimary: FixitColors.onPrimary,
      surface: FixitColors.surface,
      onSurface: FixitColors.textPrimary,
      onSurfaceVariant: FixitColors.textSecondary,
      surfaceContainerHighest: FixitColors.surfaceMuted,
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
    final cardShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(FixitRadius.card));
    final controlShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(FixitRadius.control),
    );
    const buttonSize = Size(kMinTouchTarget, 52);

    return base.copyWith(
      textTheme: useGoogleFonts ? GoogleFonts.interTextTheme(base.textTheme) : base.textTheme,
      scaffoldBackgroundColor: scheme.surface,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        shape: cardShape,
        elevation: 0,
        color: scheme.surfaceContainerHighest,
        margin: EdgeInsets.zero,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(minimumSize: buttonSize, shape: controlShape),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(minimumSize: buttonSize, shape: controlShape),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(minimumSize: const Size(kMinTouchTarget, kMinTouchTarget)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(FixitRadius.control),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(FixitRadius.control),
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(FixitRadius.control),
          borderSide: BorderSide(color: scheme.error, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: FixitSpacing.md,
          vertical: FixitSpacing.md,
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(FixitRadius.pill)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        indicatorColor: scheme.primary.withValues(alpha: 0.16),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
    );
  }
}

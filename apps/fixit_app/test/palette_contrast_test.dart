import 'dart:math' as math;

import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  FixitTheme.useGoogleFonts = false;

  for (final (name, build) in [('light', FixitTheme.light), ('dark', FixitTheme.dark)]) {
    test('$name: text on palette surfaces meets WCAG AA (4.5:1)', () {
      final theme = build();
      final scheme = theme.colorScheme;
      final p = theme.extension<FixitPalette>()!;
      final surfaces = {'card': p.card, 'panel': p.panel, 'tint': p.tint, 'warningContainer': p.warningContainer};
      for (final MapEntry(key: surface, value: bg) in surfaces.entries) {
        for (final (fgName, fg) in [('onSurface', scheme.onSurface), ('onSurfaceVariant', scheme.onSurfaceVariant)]) {
          final ratio = _contrast(fg, bg);
          expect(ratio, greaterThanOrEqualTo(4.5), reason: '$name $fgName on $surface');
        }
      }
      expect(_contrast(p.warning, p.warningContainer), greaterThanOrEqualTo(4.5));
      expect(_contrast(scheme.primary, p.panel), greaterThanOrEqualTo(4.5), reason: 'price on panel');
    });
  }
}

import 'dart:math';

import 'package:avenza_core/avenza_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// WCAG 2.x contrast ratio.
double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (max(la, lb) + 0.05) / (min(la, lb) + 0.05);
}

void main() {
  group('blueprint tokens meet WCAG AA (4.5:1) for normal text', () {
    final pairs = <String, (Color, Color)>{
      'body text on surface': (AvenzaColors.bodyText, AvenzaColors.surface),
      'navy on surface': (AvenzaColors.navy, AvenzaColors.surface),
      'primary on white': (AvenzaColors.primary, AvenzaColors.white),
      'white on primary': (AvenzaColors.white, AvenzaColors.primary),
      'white on success': (AvenzaColors.white, AvenzaColors.success),
      'white on warning': (AvenzaColors.white, AvenzaColors.warning),
      'white on danger': (AvenzaColors.white, AvenzaColors.danger),
      'success on white': (AvenzaColors.success, AvenzaColors.white),
      'warning on white': (AvenzaColors.warning, AvenzaColors.white),
      'danger on white': (AvenzaColors.danger, AvenzaColors.white),
    };
    for (final MapEntry(key: name, value: (fg, bg)) in pairs.entries) {
      test(name, () {
        expect(_contrast(fg, bg), greaterThanOrEqualTo(4.5));
      });
    }
  });

  group('buildAvenzaLightTheme', () {
    final theme = buildAvenzaLightTheme();

    test('uses the blueprint colours', () {
      expect(theme.colorScheme.primary, AvenzaColors.primary);
      expect(theme.colorScheme.secondary, AvenzaColors.navy);
      expect(theme.colorScheme.error, AvenzaColors.danger);
      expect(theme.colorScheme.outline, AvenzaColors.border);
      expect(theme.scaffoldBackgroundColor, AvenzaColors.surface);
      expect(theme.extension<AvenzaStatusColors>(), AvenzaStatusColors.light);
    });

    test('buttons have 48dp minimum touch targets', () {
      const min = Size(48, 48);
      final styles = [
        theme.filledButtonTheme.style,
        theme.outlinedButtonTheme.style,
        theme.textButtonTheme.style,
      ];
      for (final style in styles) {
        expect(style?.minimumSize?.resolve({}), min);
      }
      expect(theme.materialTapTargetSize, MaterialTapTargetSize.padded);
    });

    test('status colours interpolate', () {
      const other = AvenzaStatusColors(
        success: Color(0xFF000000),
        onSuccess: Color(0xFF000000),
        warning: Color(0xFF000000),
        onWarning: Color(0xFF000000),
      );
      expect(AvenzaStatusColors.light.lerp(other, 0), AvenzaStatusColors.light);
      expect(
        AvenzaStatusColors.light.lerp(null, 0.5),
        AvenzaStatusColors.light,
      );
      expect(
        AvenzaStatusColors.light.copyWith(success: other.success).success,
        other.success,
      );
    });
  });
}

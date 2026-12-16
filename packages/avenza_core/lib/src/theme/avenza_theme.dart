import 'package:avenza_core/src/theme/avenza_status_colors.dart';
import 'package:avenza_core/src/theme/avenza_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Builds the AVENZA light theme from the blueprint tokens.
///
/// Uses the platform fonts (Roboto on Android, San Francisco on iOS) until
/// the Figma foundations choose a typeface. Text scales with the system
/// setting; nothing clamps it.
ThemeData buildAvenzaLightTheme() {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: AvenzaColors.primary,
    primary: AvenzaColors.primary,
    onPrimary: AvenzaColors.white,
    secondary: AvenzaColors.navy,
    onSecondary: AvenzaColors.white,
    error: AvenzaColors.danger,
    onError: AvenzaColors.white,
    surface: AvenzaColors.white,
    onSurface: AvenzaColors.bodyText,
    outline: AvenzaColors.border,
    outlineVariant: AvenzaColors.border,
  );

  final base = ThemeData(
    colorScheme: colorScheme,
    scaffoldBackgroundColor: AvenzaColors.surface,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    visualDensity: VisualDensity.standard,
  );

  const minButtonSize = Size(
    AvenzaSizes.minTouchTarget,
    AvenzaSizes.minTouchTarget,
  );
  final buttonShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AvenzaRadius.sm),
  );

  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: AvenzaColors.bodyText,
      displayColor: AvenzaColors.navy,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AvenzaColors.surface,
      foregroundColor: AvenzaColors.navy,
      elevation: 0,
      scrolledUnderElevation: 1,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: AvenzaColors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AvenzaRadius.md),
        side: const BorderSide(color: AvenzaColors.border),
      ),
    ),
    dividerTheme: const DividerThemeData(color: AvenzaColors.border),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: minButtonSize,
        shape: buttonShape,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: minButtonSize,
        shape: buttonShape,
        side: const BorderSide(color: AvenzaColors.border),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(minimumSize: minButtonSize),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AvenzaColors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AvenzaRadius.sm),
        borderSide: const BorderSide(color: AvenzaColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AvenzaRadius.sm),
        borderSide: const BorderSide(color: AvenzaColors.border),
      ),
    ),
    extensions: const [AvenzaStatusColors.light],
  );
}

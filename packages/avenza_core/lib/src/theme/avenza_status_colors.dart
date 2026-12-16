import 'package:avenza_core/src/theme/avenza_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Status colours that Material's `ColorScheme` has no slot for.
///
/// Always pair a status colour with text or an icon: colour alone must never
/// carry meaning.
@immutable
class AvenzaStatusColors extends ThemeExtension<AvenzaStatusColors> {
  /// Creates status colours.
  const new({
    required this.success,
    required this.onSuccess,
    required this.warning,
    required this.onWarning,
  });

  /// Light theme values from the blueprint tokens.
  static const light = AvenzaStatusColors(
    success: AvenzaColors.success,
    onSuccess: AvenzaColors.white,
    warning: AvenzaColors.warning,
    onWarning: AvenzaColors.white,
  );

  /// Completed, paid and available.
  final Color success;

  /// Content on [success].
  final Color onSuccess;

  /// Pending, low stock and caution.
  final Color warning;

  /// Content on [warning].
  final Color onWarning;

  /// Returns the status colours of the nearest theme.
  static AvenzaStatusColors of(BuildContext context) =>
      Theme.of(context).extension<AvenzaStatusColors>() ?? light;

  @override
  AvenzaStatusColors copyWith({
    Color? success,
    Color? onSuccess,
    Color? warning,
    Color? onWarning,
  }) {
    return AvenzaStatusColors(
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
    );
  }

  @override
  AvenzaStatusColors lerp(AvenzaStatusColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AvenzaStatusColors(
      success: mix(success, other.success),
      onSuccess: mix(onSuccess, other.onSuccess),
      warning: mix(warning, other.warning),
      onWarning: mix(onWarning, other.onWarning),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AvenzaStatusColors &&
      other.success == success &&
      other.onSuccess == onSuccess &&
      other.warning == warning &&
      other.onWarning == onWarning;

  @override
  int get hashCode => Object.hash(success, onSuccess, warning, onWarning);
}

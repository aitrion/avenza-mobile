import 'package:flutter/widgets.dart';

/// Colour tokens from the AVENZA blueprint (§9, design system).
abstract final class AvenzaColors {
  /// Primary actions, links and active controls.
  static const primary = Color(0xFF2563EB);

  /// Headings, navigation and strong text.
  static const navy = Color(0xFF14213D);

  /// Completed, paid and available states.
  static const success = Color(0xFF16803C);

  /// Pending, low stock and caution.
  static const warning = Color(0xFFB45309);

  /// Page background and panels.
  static const surface = Color(0xFFF7F9FC);

  /// Inputs, tables and dividers.
  static const border = Color(0xFFD9E1EC);

  /// Readable body content.
  static const bodyText = Color(0xFF263247);

  /// Errors and destructive actions.
  ///
  /// Interim value: the blueprint defines no error colour. Replace it when
  /// the Figma foundations define one.
  static const danger = Color(0xFFB91C1C);

  /// Cards and text on coloured backgrounds.
  static const white = Color(0xFFFFFFFF);
}

/// Spacing scale in logical pixels.
abstract final class AvenzaSpacing {
  /// 4
  static const double xs = 4;

  /// 8
  static const double sm = 8;

  /// 12
  static const double smd = 12;

  /// 16
  static const double md = 16;

  /// 24
  static const double lg = 24;

  /// 32
  static const double xl = 32;
}

/// Corner radii in logical pixels.
abstract final class AvenzaRadius {
  /// Inputs and small controls.
  static const double sm = 8;

  /// Cards and sheets.
  static const double md = 12;
}

/// Size rules.
abstract final class AvenzaSizes {
  /// Minimum touch target (Material and Android accessibility guidance).
  static const double minTouchTarget = 48;

  /// Maximum width of centred content such as state views.
  static const double maxContentWidth = 480;
}

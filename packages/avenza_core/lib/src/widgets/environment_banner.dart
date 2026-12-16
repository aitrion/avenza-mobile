import 'package:avenza_core/src/config/app_environment.dart';
import 'package:avenza_core/src/theme/avenza_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Marks non-production builds with a corner ribbon (DEV, STAGING).
/// Production builds render [child] unchanged.
class EnvironmentBanner extends StatelessWidget {
  /// Creates the banner.
  const new({required this.environment, required this.child, super.key});

  /// The build's environment.
  final AppEnvironment environment;

  /// The app.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (environment.isProduction) return child;
    return Banner(
      message: environment.name.toUpperCase(),
      location: BannerLocation.topEnd,
      color: environment == AppEnvironment.dev
          ? AvenzaColors.warning
          : AvenzaColors.navy,
      child: child,
    );
  }
}

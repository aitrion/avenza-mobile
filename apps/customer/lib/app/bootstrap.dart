import 'package:avenza_core/avenza_core.dart';
import 'package:avenza_customer/app/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Validates the build configuration and returns the root widget.
///
/// An invalid configuration yields [ConfigErrorApp] instead of the app.
Widget buildRootWidget(AppConfig Function() loadConfig) {
  final AppConfig config;
  try {
    config = loadConfig();
  } on AppConfigException catch (e) {
    return ConfigErrorApp(exception: e);
  }
  return ProviderScope(
    overrides: [appConfigProvider.overrideWithValue(config)],
    retry: noProviderRetry,
    child: const AvenzaCustomerApp(),
  );
}

void bootstrap() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(buildRootWidget(AppConfig.fromEnvironment));
}

import 'package:avenza_core/avenza_core.dart';
import 'package:avenza_customer/app/router/app_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class AvenzaCustomerApp extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(appConfigProvider);
    return MaterialApp.router(
      title: 'AVENZA',
      theme: buildAvenzaLightTheme(),
      routerConfig: ref.watch(appRouterProvider),
      debugShowCheckedModeBanner: false,
      builder: (context, child) => EnvironmentBanner(
        environment: config.environment,
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}

/// Shown instead of the app when the build configuration is invalid, for
/// example when `--dart-define-from-file` was forgotten. Never falls back to
/// a default environment.
class ConfigErrorApp extends StatelessWidget {
  const new({required this.exception, super.key});

  final AppConfigException exception;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AVENZA',
      theme: buildAvenzaLightTheme(),
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: SafeArea(
          child: ErrorView(
            title: 'App configuration is invalid',
            message:
                '${exception.problems.join('\n')}\n\n'
                'Run with --dart-define-from-file=config/dev.json',
          ),
        ),
      ),
    );
  }
}

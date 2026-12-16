import 'package:avenza_core/avenza_core.dart';
import 'package:avenza_customer/app/app.dart';
import 'package:avenza_customer/features/health/data/health_repository.dart';
import 'package:avenza_customer/features/health/domain/health_report.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

/// Runs on a simulator, emulator or device:
/// `fvm flutter test integration_test --dart-define-from-file=config/dev.json`
///
/// The health repository is faked, so the API does not need to be running.
/// Not part of CI (it needs a device).
class _FakeHealthRepository implements HealthRepository {
  @override
  Future<HealthReport> fetchReport() async => const HealthReport(
    status: HealthStatus.ok,
    version: 'integration',
    uptime: Duration(seconds: 1),
    checks: {},
  );
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the app starts and shows the API status', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appConfigProvider.overrideWithValue(AppConfig.fromEnvironment()),
          healthRepositoryProvider.overrideWithValue(_FakeHealthRepository()),
        ],
        retry: noProviderRetry,
        child: const AvenzaCustomerApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('AVENZA'), findsWidgets);
    expect(find.text('Operational'), findsOneWidget);
    expect(find.text('integration'), findsOneWidget);
  });
}

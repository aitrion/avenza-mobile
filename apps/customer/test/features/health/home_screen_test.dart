import 'package:avenza_core/avenza_core.dart';
import 'package:avenza_customer/features/health/domain/health_report.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('shows loading while the API is checked', (tester) async {
    await pumpCustomerApp(
      tester,
      healthRepository: FakeHealthRepository(never),
    );
    await tester.pump();

    expect(find.byType(LoadingView), findsOneWidget);
  });

  testWidgets('shows an operational API', (tester) async {
    await pumpCustomerApp(
      tester,
      healthRepository: FakeHealthRepository(() async => healthyReport),
    );
    await tester.pumpAndSettle();

    expect(find.text('API status'), findsOneWidget);
    expect(find.text('Operational'), findsOneWidget);
    expect(find.text('0.1.0'), findsOneWidget);
    expect(find.text('5m 3s'), findsOneWidget);
    expect(find.text('up · 4 ms'), findsOneWidget);
    expect(find.text('dev'), findsOneWidget);
    expect(find.text('http://localhost:8080'), findsOneWidget);
  });

  testWidgets('shows a degraded API', (tester) async {
    await pumpCustomerApp(
      tester,
      healthRepository: FakeHealthRepository(
        () async => const HealthReport(
          status: HealthStatus.unavailable,
          version: '0.1.0',
          uptime: Duration(hours: 2),
          checks: {
            'database': DependencyCheck(
              status: DependencyStatus.down,
              latency: Duration(seconds: 2),
            ),
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Degraded'), findsOneWidget);
    expect(find.text('down · 2000 ms'), findsOneWidget);
  });

  testWidgets('shows the offline state and retries', (tester) async {
    var fail = true;
    final repository = FakeHealthRepository(() async {
      if (fail) throw const OfflineFailure();
      return healthyReport;
    });
    await pumpCustomerApp(tester, healthRepository: repository);
    await tester.pumpAndSettle();

    expect(find.byType(OfflineView), findsOneWidget);

    fail = false;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text('Operational'), findsOneWidget);
    expect(repository.calls, 2);
  });

  testWidgets('shows API errors with a support reference', (tester) async {
    await pumpCustomerApp(
      tester,
      healthRepository: FakeHealthRepository(
        () async => throw const ApiFailure(
          statusCode: 500,
          code: 'internal_error',
          message: 'Something went wrong.',
          requestId: 'req-77',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ErrorView), findsOneWidget);
    expect(find.text('Reference: req-77'), findsOneWidget);
  });

  testWidgets('shows permission denied for 403', (tester) async {
    await pumpCustomerApp(
      tester,
      healthRepository: FakeHealthRepository(
        () async => throw const ApiFailure(
          statusCode: 403,
          code: 'forbidden',
          message: 'Not allowed.',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(PermissionDeniedView), findsOneWidget);
  });

  testWidgets('pull to refresh fetches again', (tester) async {
    final repository = FakeHealthRepository(() async => healthyReport);
    await pumpCustomerApp(tester, healthRepository: repository);
    await tester.pumpAndSettle();

    await tester.fling(find.byType(ListView), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();

    expect(repository.calls, 2);
  });

  testWidgets('hides the API origin in production', (tester) async {
    await pumpCustomerApp(
      tester,
      healthRepository: FakeHealthRepository(() async => healthyReport),
      config: AppConfig(
        environment: AppEnvironment.prod,
        apiBaseUrl: Uri.parse('https://api.example.test'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('prod'), findsOneWidget);
    expect(find.text('https://api.example.test'), findsNothing);
  });

  testWidgets('meets accessibility guidelines at 2x text', (tester) async {
    final semantics = tester.ensureSemantics();
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await pumpCustomerApp(
      tester,
      healthRepository: FakeHealthRepository(() async => healthyReport),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    semantics.dispose();
  });
}

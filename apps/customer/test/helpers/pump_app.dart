import 'dart:async';

import 'package:avenza_core/avenza_core.dart';
import 'package:avenza_core/testing.dart';
import 'package:avenza_customer/app/app.dart';
import 'package:avenza_customer/features/health/data/health_repository.dart';
import 'package:avenza_customer/features/health/domain/health_report.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// A [HealthRepository] that answers with [onFetch].
class FakeHealthRepository implements HealthRepository {
  new(this.onFetch);

  final Future<HealthReport> Function() onFetch;
  int calls = 0;

  @override
  Future<HealthReport> fetchReport() {
    calls++;
    return onFetch();
  }
}

const healthyReport = HealthReport(
  status: HealthStatus.ok,
  version: '0.1.0',
  uptime: Duration(minutes: 5, seconds: 3),
  checks: {
    'database': DependencyCheck(
      status: DependencyStatus.up,
      latency: Duration(milliseconds: 4),
    ),
  },
);

/// Pumps the whole customer app with a fake health repository.
Future<void> pumpCustomerApp(
  WidgetTester tester, {
  required HealthRepository healthRepository,
  AppConfig? config,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appConfigProvider.overrideWithValue(config ?? testAppConfig),
        healthRepositoryProvider.overrideWithValue(healthRepository),
      ],
      retry: noProviderRetry,
      child: const AvenzaCustomerApp(),
    ),
  );
}

/// A future that never completes, to hold a screen in its loading state.
Future<T> never<T>() => Completer<T>().future;

import 'package:avenza_customer/features/health/domain/health_report.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('decodes the OpenAPI example', () {
    final report = HealthReport.fromJson(const {
      'status': 'ok',
      'version': '0.1.0',
      'uptimeSeconds': 3600,
      'checks': {
        'database': {'status': 'up', 'latencyMs': 4},
      },
    });

    expect(report.isHealthy, isTrue);
    expect(report.version, '0.1.0');
    expect(report.uptime, const Duration(hours: 1));
    expect(report.checks['database']?.status, DependencyStatus.up);
    expect(report.checks['database']?.latency, const Duration(milliseconds: 4));
  });

  test('ignores unknown fields and maps unknown enum values', () {
    final report = HealthReport.fromJson(const {
      'status': 'partially_degraded',
      'version': '0.2.0',
      'uptimeSeconds': 1,
      'checks': {
        'cache': {'status': 'warming', 'latencyMs': 1, 'extra': true},
      },
      'region': 'ap-south-1',
    });

    expect(report.status, HealthStatus.unknown);
    expect(report.isHealthy, isFalse);
    expect(report.checks['cache']?.status, DependencyStatus.unknown);
  });

  test('rejects a body without required fields', () {
    expect(
      () => HealthReport.fromJson(const {'status': 'ok'}),
      throwsFormatException,
    );
    expect(
      () => DependencyCheck.fromJson(const {'status': 'up'}),
      throwsFormatException,
    );
  });
}

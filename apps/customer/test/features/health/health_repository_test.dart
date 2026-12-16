import 'package:avenza_core/avenza_core.dart';
import 'package:avenza_core/testing.dart';
import 'package:avenza_customer/features/health/data/health_repository.dart';
import 'package:avenza_customer/features/health/domain/health_report.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, Object?> _report(String status, String database) => {
  'data': {
    'status': status,
    'version': '0.1.0',
    'uptimeSeconds': 60,
    'checks': {
      'database': {'status': database, 'latencyMs': 4},
    },
  },
};

void main() {
  test('calls GET /api/v1/health and decodes a healthy report', () async {
    final adapter = FakeHttpClientAdapter(
      (_, _) => jsonResponse(200, _report('ok', 'up')),
    );

    final report = await HealthRepository(createTestApiClient(adapter))
        .fetchReport();

    expect(report.status, HealthStatus.ok);
    final request = adapter.requests.single;
    expect(request.method, 'GET');
    expect(request.uri.toString(), 'http://localhost:8080/api/v1/health');
  });

  test('decodes 503 as a degraded report without retrying', () async {
    final adapter = FakeHttpClientAdapter(
      (_, _) => jsonResponse(503, _report('unavailable', 'down')),
    );

    final report = await HealthRepository(createTestApiClient(adapter))
        .fetchReport();

    expect(report.status, HealthStatus.unavailable);
    expect(report.checks['database']?.status, DependencyStatus.down);
    expect(adapter.requests, hasLength(1));
  });

  test('surfaces the error envelope as ApiFailure', () async {
    final adapter = FakeHttpClientAdapter(
      (_, _) => jsonResponse(500, {
        'error': {
          'code': 'internal_error',
          'message': 'Something went wrong.',
          'requestId': 'req-9',
        },
      }),
    );

    await expectLater(
      HealthRepository(createTestApiClient(adapter)).fetchReport(),
      throwsA(
        isA<ApiFailure>()
            .having((f) => f.code, 'code', ApiErrorCode.internalError)
            .having((f) => f.requestId, 'requestId', 'req-9'),
      ),
    );
  });

  test('surfaces connection errors as OfflineFailure', () async {
    final adapter = FakeHttpClientAdapter(
      (options, _) => throw connectionError(options),
    );

    await expectLater(
      HealthRepository(createTestApiClient(adapter)).fetchReport(),
      throwsA(isA<OfflineFailure>()),
    );
  });
}

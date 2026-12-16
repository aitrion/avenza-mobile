import 'package:avenza_core/avenza_core.dart';
import 'package:avenza_core/src/network/dio_factory.dart';
import 'package:avenza_core/testing.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('dioProvider uses the configured origin and /api/v1', () {
    final container = ProviderContainer.test(
      overrides: [appConfigProvider.overrideWithValue(testAppConfig)],
    );

    final dio = container.read(dioProvider);

    expect(dio.options.baseUrl, 'http://localhost:8080/api/v1');
    expect(dio.options.headers['X-Client'], 'mobile');
    expect(container.read(apiClientProvider), isA<ApiClient>());
  });

  test('appConfigProvider must be overridden', () {
    final container = ProviderContainer.test();

    expect(() => container.read(appConfigProvider), throwsA(anything));
  });

  test('the default session is signed out with no token', () {
    final container = ProviderContainer.test();

    expect(container.read(sessionStatusProvider), SessionStatus.signedOut);
    expect(container.read(sessionTokenSourceProvider).accessToken, isNull);
  });

  test('noProviderRetry never retries', () {
    expect(noProviderRetry(0, Exception()), isNull);
  });

  test('createApiDio adds debug logs only when asked', () {
    Dio build({required bool logs}) => createApiDio(
      config: testAppConfig,
      session: const NoSessionTokenSource(),
      enableDebugLogs: logs,
    );

    expect(
      build(logs: true).interceptors.length,
      build(logs: false).interceptors.length + 1,
    );
  });
}

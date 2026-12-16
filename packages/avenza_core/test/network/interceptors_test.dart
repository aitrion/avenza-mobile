import 'package:avenza_core/avenza_core.dart';
import 'package:avenza_core/src/network/dio_factory.dart';
import 'package:avenza_core/src/network/interceptors/debug_log_interceptor.dart';
import 'package:avenza_core/src/network/interceptors/retry_interceptor.dart';
import 'package:avenza_core/testing.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeSession implements SessionTokenSource {
  new(this.accessToken);

  @override
  String? accessToken;

  int unauthorizedCalls = 0;

  @override
  Future<void> onUnauthorized() async => unauthorizedCalls++;
}

Dio _dio(FakeHttpClientAdapter adapter, {SessionTokenSource? session}) {
  var counter = 0;
  return createApiDio(
    config: testAppConfig,
    session: session ?? const NoSessionTokenSource(),
    adapter: adapter,
    generateRequestId: () => 'rid-${counter++}',
    retrySleep: (_) async {},
    enableDebugLogs: false,
  );
}

void main() {
  group('RetryInterceptor', () {
    test('retries a GET after a connection error and then succeeds', () async {
      final adapter = FakeHttpClientAdapter((options, call) {
        if (call < 2) throw connectionError(options);
        return jsonResponse(200, {'data': <String, Object?>{}});
      });

      final response = await _dio(adapter).get<Object?>('/x');

      expect(response.statusCode, 200);
      expect(adapter.requests, hasLength(3));
    });

    test('uses a fresh request ID for every attempt', () async {
      // Captured at send time: a retry replays the same RequestOptions.
      final sentIds = <Object?>[];
      final adapter = FakeHttpClientAdapter((options, call) {
        sentIds.add(options.headers['X-Request-ID']);
        if (call == 0) throw connectionError(options);
        return jsonResponse(200, {'data': <String, Object?>{}});
      });

      await _dio(adapter).get<Object?>('/x');

      expect(sentIds, ['rid-0', 'rid-1']);
    });

    test('retries GET on 502, 503 and 504', () async {
      for (final status in [502, 503, 504]) {
        final adapter = FakeHttpClientAdapter(
          (_, _) => textResponse(status, 'upstream'),
        );

        await expectLater(
          _dio(adapter).get<Object?>('/x'),
          throwsA(isA<DioException>()),
        );
        expect(adapter.requests, hasLength(3), reason: 'status $status');
      }
    });

    test('never retries POST', () async {
      final adapter = FakeHttpClientAdapter(
        (options, _) => throw connectionError(options),
      );

      await expectLater(
        _dio(adapter).post<Object?>('/orders', data: <String, Object?>{}),
        throwsA(isA<DioException>()),
      );
      expect(adapter.requests, hasLength(1));
    });

    test('does not retry client errors', () async {
      final adapter = FakeHttpClientAdapter(
        (_, _) => jsonResponse(404, {
          'error': {'code': 'not_found', 'message': 'Not found.'},
        }),
      );

      await expectLater(
        _dio(adapter).get<Object?>('/x'),
        throwsA(isA<DioException>()),
      );
      expect(adapter.requests, hasLength(1));
    });

    test('does not retry cancelled requests', () {
      final err = DioException(
        requestOptions: RequestOptions(path: '/x'),
        type: DioExceptionType.cancel,
      );
      expect(RetryInterceptor.shouldRetry(err), isFalse);
    });
  });

  group('AuthInterceptor', () {
    test('attaches the bearer token when there is one', () async {
      final adapter = FakeHttpClientAdapter(
        (_, _) => jsonResponse(200, {'data': <String, Object?>{}}),
      );

      await _dio(
        adapter,
        session: _FakeSession('token-abc'),
      ).get<Object?>('/x');

      expect(
        adapter.requests.single.headers['Authorization'],
        'Bearer token-abc',
      );
    });

    test('reports a 401 to the session when a bearer was sent', () async {
      final session = _FakeSession('expired');
      final adapter = FakeHttpClientAdapter(
        (_, _) => jsonResponse(401, {
          'error': {'code': 'unauthorized', 'message': 'Sign in again.'},
        }),
      );

      await expectLater(
        _dio(adapter, session: session).get<Object?>('/me'),
        throwsA(isA<DioException>()),
      );
      expect(session.unauthorizedCalls, 1);
    });

    test('does not report a 401 when no bearer was sent', () async {
      final session = _FakeSession(null);
      final adapter = FakeHttpClientAdapter(
        (_, _) => jsonResponse(401, {
          'error': {'code': 'invalid_credentials', 'message': 'Wrong.'},
        }),
      );

      await expectLater(
        _dio(adapter, session: session).get<Object?>('/x'),
        throwsA(isA<DioException>()),
      );
      expect(session.unauthorizedCalls, 0);
    });
  });

  group('DebugLogInterceptor', () {
    test(
      'logs method, path and status but no query, headers or body',
      () async {
        final lines = <String>[];
        final dio = _dio(
          FakeHttpClientAdapter(
            (_, _) => jsonResponse(200, {
              'data': {'email': 'person@example.test'},
            }),
          ),
          session: _FakeSession('secret-token'),
        )..interceptors.add(DebugLogInterceptor(log: lines.add));

        await dio.get<Object?>('/x', queryParameters: {'pinCode': '110001'});

        expect(lines, hasLength(1));
        final line = lines.single;
        expect(line, startsWith('GET /api/v1/x -> 200'));
        expect(line, contains('requestId: rid-0'));
        for (final secret in ['110001', 'secret-token', 'person@example']) {
          expect(line, isNot(contains(secret)));
        }
      },
    );
  });
}

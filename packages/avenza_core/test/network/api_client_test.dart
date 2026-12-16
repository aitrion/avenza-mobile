import 'package:avenza_core/avenza_core.dart';
import 'package:avenza_core/testing.dart';
import 'package:flutter_test/flutter_test.dart';

final _uuidV4 = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
);

class _Thing {
  const new(this.name);

  factory fromJson(JsonMap json) {
    if (json case {'name': final String name}) return _Thing(name);
    throw const FormatException('invalid thing');
  }

  final String name;
}

void main() {
  group('ApiClient.getData', () {
    test('sends the versioned URL and standard headers', () async {
      final adapter = FakeHttpClientAdapter(
        (_, _) => jsonResponse(200, {
          'data': {'name': 'a'},
        }),
      );
      final client = createTestApiClient(adapter);

      await client.getData('/things', decode: _Thing.fromJson);

      final request = adapter.requests.single;
      expect(request.uri.toString(), 'http://localhost:8080/api/v1/things');
      expect(request.headers['X-Client'], 'mobile');
      expect(request.headers['Accept'], 'application/json');
      expect(request.headers['X-Request-ID'], matches(_uuidV4));
      expect(request.headers.containsKey('Authorization'), isFalse);
    });

    test('decodes the data envelope and ignores unknown fields', () async {
      final adapter = FakeHttpClientAdapter(
        (_, _) => jsonResponse(200, {
          'data': {'name': 'Sharma Kirana', 'addedLater': true},
          'somethingNew': 1,
        }),
      );

      final thing = await createTestApiClient(adapter)
          .getData('/things/1', decode: _Thing.fromJson);

      expect(thing.name, 'Sharma Kirana');
    });

    test('maps the error envelope to ApiFailure', () async {
      final adapter = FakeHttpClientAdapter(
        (_, _) => jsonResponse(400, {
          'error': {
            'code': 'validation_failed',
            'message': 'One or more fields are invalid.',
            'details': [
              {
                'field': 'address.pinCode',
                'rule': 'len',
                'message': 'Must be exactly 6 characters.',
              },
            ],
            'requestId': 'req-123',
          },
        }),
      );

      await expectLater(
        createTestApiClient(adapter).getData('/x', decode: _Thing.fromJson),
        throwsA(
          isA<ApiFailure>()
              .having((f) => f.statusCode, 'statusCode', 400)
              .having((f) => f.code, 'code', ApiErrorCode.validationFailed)
              .having((f) => f.requestId, 'requestId', 'req-123')
              .having((f) => f.fieldErrors, 'fieldErrors', const [
                FieldError(
                  field: 'address.pinCode',
                  rule: 'len',
                  message: 'Must be exactly 6 characters.',
                ),
              ]),
        ),
      );
    });

    test('keeps unknown error codes for generic handling', () async {
      final adapter = FakeHttpClientAdapter(
        (_, _) => jsonResponse(
          409,
          {
            'error': {'code': 'brand_new_code', 'message': 'Nope.'},
          },
          headers: {'X-Request-ID': 'from-header'},
        ),
      );

      await expectLater(
        createTestApiClient(adapter).getData('/x', decode: _Thing.fromJson),
        throwsA(
          isA<ApiFailure>()
              .having((f) => f.code, 'code', 'brand_new_code')
              .having((f) => f.message, 'message', 'Nope.')
              .having((f) => f.requestId, 'requestId', 'from-header'),
        ),
      );
    });

    test('maps a non-JSON error page to UnexpectedFailure', () async {
      final adapter = FakeHttpClientAdapter(
        (_, _) => textResponse(
          404,
          '<html>Not Found</html>',
          headers: {'X-Request-ID': 'proxy-1'},
        ),
      );

      await expectLater(
        createTestApiClient(adapter).getData('/x', decode: _Thing.fromJson),
        throwsA(
          isA<UnexpectedFailure>()
              .having((f) => f.statusCode, 'statusCode', 404)
              .having((f) => f.requestId, 'requestId', 'proxy-1'),
        ),
      );
    });

    test('maps an invalid success body to UnexpectedFailure', () async {
      final adapter = FakeHttpClientAdapter(
        (_, _) => jsonResponse(200, {
          'data': {'unexpected': 1},
        }),
      );

      await expectLater(
        createTestApiClient(adapter).getData('/x', decode: _Thing.fromJson),
        throwsA(
          isA<UnexpectedFailure>().having(
            (f) => f.reason,
            'reason',
            'invalid_success_body',
          ),
        ),
      );
    });

    test('decodes an accepted non-2xx status as data', () async {
      final adapter = FakeHttpClientAdapter(
        (_, _) => jsonResponse(503, {
          'data': {'name': 'degraded'},
        }),
      );

      final thing = await createTestApiClient(adapter).getData(
        '/health',
        decode: _Thing.fromJson,
        acceptStatuses: const {503},
      );

      expect(thing.name, 'degraded');
      expect(adapter.requests, hasLength(1), reason: 'accepted, not retried');
    });

    test('an accepted status with an error envelope is a failure', () async {
      final adapter = FakeHttpClientAdapter(
        (_, _) => jsonResponse(503, {
          'error': {
            'code': 'service_unavailable',
            'message': 'Service unavailable.',
          },
        }),
      );

      await expectLater(
        createTestApiClient(adapter).getData(
          '/health',
          decode: _Thing.fromJson,
          acceptStatuses: const {503},
        ),
        throwsA(
          isA<ApiFailure>().having(
            (f) => f.code,
            'code',
            ApiErrorCode.serviceUnavailable,
          ),
        ),
      );
    });

    test('maps connection errors to OfflineFailure after retrying', () async {
      final adapter = FakeHttpClientAdapter(
        (options, _) => throw connectionError(options),
      );

      await expectLater(
        createTestApiClient(adapter).getData('/x', decode: _Thing.fromJson),
        throwsA(isA<OfflineFailure>()),
      );
      expect(adapter.requests, hasLength(3), reason: '1 attempt + 2 retries');
    });

    test('maps timeouts to TimeoutFailure', () async {
      final adapter = FakeHttpClientAdapter(
        (options, _) => throw connectionError(
          options,
          type: DioExceptionType.receiveTimeout,
        ),
      );

      await expectLater(
        createTestApiClient(adapter).getData('/x', decode: _Thing.fromJson),
        throwsA(isA<TimeoutFailure>()),
      );
    });
  });

  group('ApiClient.getPage', () {
    test('decodes items and page meta', () async {
      final adapter = FakeHttpClientAdapter(
        (_, _) => jsonResponse(200, {
          'data': [
            {'name': 'a'},
            {'name': 'b'},
          ],
          'meta': {'page': 1, 'pageSize': 2, 'totalItems': 3, 'totalPages': 2},
        }),
      );

      final page = await createTestApiClient(adapter).getPage(
        '/things',
        decode: _Thing.fromJson,
        query: const {'page': 1, 'pageSize': 2},
      );

      expect(page.items.map((t) => t.name), ['a', 'b']);
      expect(page.meta.hasNextPage, isTrue);
      expect(adapter.requests.single.uri.query, 'page=1&pageSize=2');
    });
  });
}

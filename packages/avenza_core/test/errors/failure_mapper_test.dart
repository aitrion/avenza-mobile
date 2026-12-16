import 'package:avenza_core/avenza_core.dart';
import 'package:avenza_core/src/errors/failure_mapper.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

DioException _exception(DioExceptionType type) => DioException(
  requestOptions: RequestOptions(path: '/x'),
  type: type,
);

Response<Object?> _response(int status, Object? data) => Response<Object?>(
  requestOptions: RequestOptions(path: '/x'),
  statusCode: status,
  data: data,
);

void main() {
  group('failureFromDioException', () {
    final cases = <DioExceptionType, Matcher>{
      DioExceptionType.connectionError: isA<OfflineFailure>(),
      DioExceptionType.connectionTimeout: isA<TimeoutFailure>(),
      DioExceptionType.sendTimeout: isA<TimeoutFailure>(),
      DioExceptionType.receiveTimeout: isA<TimeoutFailure>(),
      DioExceptionType.cancel: isA<CancelledFailure>(),
      DioExceptionType.badCertificate: isA<UnexpectedFailure>(),
      DioExceptionType.unknown: isA<UnexpectedFailure>(),
      DioExceptionType.transformTimeout: isA<UnexpectedFailure>(),
    };
    for (final MapEntry(key: type, value: matcher) in cases.entries) {
      test('maps ${type.name}', () {
        expect(failureFromDioException(_exception(type)), matcher);
      });
    }
  });

  group('failureFromResponse', () {
    test('ignores malformed details instead of failing', () {
      final failure = failureFromResponse(
        _response(409, {
          'error': {
            'code': 'insufficient_stock',
            'message': 'Not enough stock.',
            'details': {'available': 2},
          },
        }),
      );

      expect(
        failure,
        isA<ApiFailure>()
            .having((f) => f.code, 'code', 'insufficient_stock')
            .having((f) => f.fieldErrors, 'fieldErrors', isEmpty),
      );
    });

    test('treats an envelope without a code as unexpected', () {
      final failure = failureFromResponse(
        _response(500, {
          'error': {'message': 'no code'},
        }),
      );

      expect(failure, isA<UnexpectedFailure>());
    });

    test('flags forbidden failures', () {
      final failure = failureFromResponse(
        _response(403, {
          'error': {'code': 'forbidden', 'message': 'Not allowed.'},
        }),
      );

      expect(
        failure,
        isA<ApiFailure>().having((f) => f.isForbidden, 'f', true),
      );
    });

    test('every failure has a user-facing message', () {
      const failures = <AppFailure>[
        OfflineFailure(),
        TimeoutFailure(),
        CancelledFailure(),
        UnexpectedFailure(),
      ];
      for (final failure in failures) {
        expect(failure.message, isNotEmpty);
      }
    });
  });
}

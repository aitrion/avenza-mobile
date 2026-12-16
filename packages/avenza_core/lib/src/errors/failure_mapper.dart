import 'package:avenza_core/src/errors/app_failure.dart';
import 'package:avenza_core/src/network/api_headers.dart';
import 'package:dio/dio.dart';

/// Maps a Dio transport exception to a typed [AppFailure].
AppFailure failureFromDioException(DioException exception) {
  switch (exception.type) {
    case DioExceptionType.connectionError:
      return const OfflineFailure();
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
      return const TimeoutFailure();
    case DioExceptionType.cancel:
      return const CancelledFailure();
    case DioExceptionType.badResponse:
      return failureFromResponse(exception.response);
    case DioExceptionType.badCertificate:
      return UnexpectedFailure(
        requestId: _headerRequestId(exception.response),
        reason: 'bad_certificate',
      );
    case DioExceptionType.transformTimeout:
    case DioExceptionType.unknown:
      return UnexpectedFailure(
        statusCode: exception.response?.statusCode,
        requestId: _headerRequestId(exception.response),
        reason: exception.type.name,
      );
  }
}

/// Maps an HTTP response that is not a usable success to an [AppFailure].
///
/// Uses the standard error envelope when the body has one. Otherwise (an HTML
/// page from a proxy, an empty body, an unknown shape) it returns an
/// [UnexpectedFailure] that keeps the status code and request ID.
AppFailure failureFromResponse(Response<Object?>? response) {
  final statusCode = response?.statusCode;
  final headerRequestId = _headerRequestId(response);

  if (response?.data case {'error': final Map<String, Object?> error}) {
    if (error case {'code': final String code, 'message': final String message}
        when code.isNotEmpty) {
      final requestId = switch (error['requestId']) {
        final String id when id.isNotEmpty => id,
        _ => headerRequestId,
      };
      final fieldErrors = switch (error['details']) {
        final List<Object?> details =>
          details.map(FieldError.tryParse).nonNulls.toList(growable: false),
        _ => const <FieldError>[],
      };
      return ApiFailure(
        statusCode: statusCode ?? 0,
        code: code,
        message: message,
        requestId: requestId,
        fieldErrors: fieldErrors,
      );
    }
  }

  return UnexpectedFailure(
    statusCode: statusCode,
    requestId: headerRequestId,
    reason: 'unrecognised_response_body',
  );
}

String? _headerRequestId(Response<Object?>? response) {
  final value = response?.headers.value(ApiHeaders.requestId);
  return (value == null || value.isEmpty) ? null : value;
}

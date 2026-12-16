import 'dart:developer' as developer;

import 'package:avenza_core/src/network/api_headers.dart';
import 'package:dio/dio.dart';

/// Logs one line per request and per outcome, in debug builds only.
///
/// Logs the method, the path (never the query string), the status, the
/// duration and the request ID. Headers and bodies are never logged, because
/// they can carry tokens, OTPs and personal data.
class DebugLogInterceptor extends Interceptor {
  /// Creates the interceptor. [log] defaults to `dart:developer` logging.
  new({void Function(String line)? log}) : _log = log ?? _developerLog;

  final void Function(String line) _log;

  static const _startKey = 'avenza.startedAt';

  static void _developerLog(String line) =>
      developer.log(line, name: 'avenza.http');

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra[_startKey] = DateTime.now();
    handler.next(options);
  }

  @override
  void onResponse(
    Response<Object?> response,
    ResponseInterceptorHandler handler,
  ) {
    _log(_line(response.requestOptions, response.statusCode?.toString()));
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final outcome = err.response?.statusCode?.toString() ?? err.type.name;
    _log(_line(err.requestOptions, outcome));
    handler.next(err);
  }

  String _line(RequestOptions options, String? outcome) {
    final startedAt = options.extra[_startKey];
    final elapsed = startedAt is DateTime
        ? '${DateTime.now().difference(startedAt).inMilliseconds}ms'
        : '?ms';
    final requestId = options.headers[ApiHeaders.requestId] ?? '-';
    return '${options.method} ${options.uri.path} -> $outcome '
        '($elapsed, requestId: $requestId)';
  }
}

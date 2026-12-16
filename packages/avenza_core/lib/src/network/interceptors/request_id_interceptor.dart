import 'package:avenza_core/src/network/api_headers.dart';
import 'package:avenza_core/src/util/request_id.dart';
import 'package:dio/dio.dart';

/// Sets a fresh `X-Request-ID` on every attempt, retries included, so each
/// attempt is a separate, traceable line in the server logs.
class RequestIdInterceptor extends Interceptor {
  /// Creates the interceptor. [generate] defaults to [generateUuidV4].
  new({RequestIdGenerator? generate}) : _generate = generate ?? generateUuidV4;

  final RequestIdGenerator _generate;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers[ApiHeaders.requestId] = _generate();
    handler.next(options);
  }
}

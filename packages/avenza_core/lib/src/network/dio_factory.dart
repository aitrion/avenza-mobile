import 'package:avenza_core/src/config/app_config.dart';
import 'package:avenza_core/src/network/api_headers.dart';
import 'package:avenza_core/src/network/interceptors/auth_interceptor.dart';
import 'package:avenza_core/src/network/interceptors/debug_log_interceptor.dart';
import 'package:avenza_core/src/network/interceptors/request_id_interceptor.dart';
import 'package:avenza_core/src/network/interceptors/retry_interceptor.dart';
import 'package:avenza_core/src/session/session.dart';
import 'package:avenza_core/src/util/request_id.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Network timeouts used by the API client.
abstract final class NetworkTimeouts {
  /// Time allowed to open a connection.
  static const connect = Duration(seconds: 10);

  /// Time allowed to send the request body.
  static const send = Duration(seconds: 20);

  /// Time allowed between bytes of the response.
  static const receive = Duration(seconds: 20);
}

/// Builds the single [Dio] instance used to call the AVENZA API.
///
/// Interceptor order: request ID → auth → retry → debug log (debug builds
/// with `HTTP_LOGS=true` only). Test-only parameters: [adapter],
/// [generateRequestId], [retrySleep], [enableDebugLogs].
Dio createApiDio({
  required AppConfig config,
  required SessionTokenSource session,
  HttpClientAdapter? adapter,
  RequestIdGenerator? generateRequestId,
  Sleep? retrySleep,
  bool? enableDebugLogs,
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: '${config.apiBaseUrl}$apiBasePath',
      connectTimeout: NetworkTimeouts.connect,
      sendTimeout: NetworkTimeouts.send,
      receiveTimeout: NetworkTimeouts.receive,
      headers: {
        Headers.acceptHeader: Headers.jsonContentType,
        ApiHeaders.client: ApiHeaders.clientMobile,
      },
    ),
  );
  if (adapter != null) dio.httpClientAdapter = adapter;

  dio.interceptors.addAll([
    RequestIdInterceptor(generate: generateRequestId),
    AuthInterceptor(session),
    RetryInterceptor(dio: dio, sleep: retrySleep),
    if (enableDebugLogs ?? (kDebugMode && config.httpLogs))
      DebugLogInterceptor(),
  ]);
  return dio;
}

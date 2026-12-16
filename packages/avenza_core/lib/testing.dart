/// Test helpers for code that uses `ApiClient`. Import from tests only.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:avenza_core/src/config/app_config.dart';
import 'package:avenza_core/src/config/app_environment.dart';
import 'package:avenza_core/src/network/api_client.dart';
import 'package:avenza_core/src/network/dio_factory.dart';
import 'package:avenza_core/src/session/session.dart';
import 'package:dio/dio.dart';

export 'package:dio/dio.dart'
    show DioException, DioExceptionType, RequestOptions, ResponseBody;

/// Answers a request captured by [FakeHttpClientAdapter].
typedef FakeResponder = FutureOr<ResponseBody> Function(
  RequestOptions options,
  int callIndex,
);

/// An in-memory HTTP adapter. Records every request and answers with
/// [responder]. Throw a `DioException` from [responder] to simulate a
/// transport failure (see [connectionError]).
class FakeHttpClientAdapter implements HttpClientAdapter {
  /// Creates the adapter.
  new(this.responder);

  /// Produces the response for each request.
  final FakeResponder responder;

  /// Every request received, in order (retries included).
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return await responder(options, requests.length - 1);
  }

  @override
  void close({bool force = false}) {}
}

/// A JSON response body with [status] and optional extra [headers].
ResponseBody jsonResponse(
  int status,
  Object? json, {
  Map<String, String> headers = const {},
}) {
  return ResponseBody.fromString(
    jsonEncode(json),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
      for (final entry in headers.entries) entry.key: [entry.value],
    },
  );
}

/// A plain-text or HTML response body, as a proxy might return.
ResponseBody textResponse(
  int status,
  String text, {
  String contentType = 'text/html',
  Map<String, String> headers = const {},
}) {
  return ResponseBody.fromString(
    text,
    status,
    headers: {
      Headers.contentTypeHeader: [contentType],
      for (final entry in headers.entries) entry.key: [entry.value],
    },
  );
}

/// A transport-level failure of the given [type] for [options].
DioException connectionError(
  RequestOptions options, {
  DioExceptionType type = DioExceptionType.connectionError,
}) {
  return DioException(requestOptions: options, type: type);
}

/// A dev configuration pointing at `http://localhost:8080`.
final AppConfig testAppConfig = AppConfig(
  environment: AppEnvironment.dev,
  apiBaseUrl: Uri.parse('http://localhost:8080'),
);

/// An [ApiClient] over [adapter] with real interceptors, no retry delays and
/// no logging.
ApiClient createTestApiClient(
  HttpClientAdapter adapter, {
  AppConfig? config,
  SessionTokenSource session = const NoSessionTokenSource(),
}) {
  return ApiClient(
    createApiDio(
      config: config ?? testAppConfig,
      session: session,
      adapter: adapter,
      retrySleep: (_) async {},
      enableDebugLogs: false,
    ),
  );
}

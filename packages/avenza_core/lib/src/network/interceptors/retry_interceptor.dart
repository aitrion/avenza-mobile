import 'dart:math';

import 'package:dio/dio.dart';

/// Sleeps for a duration. Injected so tests do not wait.
typedef Sleep = Future<void> Function(Duration duration);

/// Retries transient failures of idempotent requests only.
///
/// A request is retried when all of these hold:
/// - the method is GET, HEAD or OPTIONS (never POST, PATCH, PUT or DELETE;
///   creates become retry-safe through `Idempotency-Key` in later phases);
/// - the failure is a connection error, a connection or receive timeout, or
///   HTTP 502, 503 or 504;
/// - fewer than [maxRetries] retries have been made.
///
/// Backoff is exponential with jitter: about 300 ms, then 900 ms.
class RetryInterceptor extends Interceptor {
  /// Creates the interceptor. `dio` is the client that replays requests.
  new({required this._dio, this.maxRetries = 2, Sleep? sleep, Random? random})
    : _sleep = sleep ?? Future<void>.delayed,
      _random = random ?? Random();

  final Dio _dio;
  final Sleep _sleep;
  final Random _random;

  /// Maximum number of retries after the first attempt.
  final int maxRetries;

  static const _attemptKey = 'avenza.retryAttempt';
  static const _idempotentMethods = {'GET', 'HEAD', 'OPTIONS'};
  static const _retryableStatuses = {502, 503, 504};

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final attempt = (options.extra[_attemptKey] as int?) ?? 0;
    if (attempt >= maxRetries || !shouldRetry(err)) {
      handler.next(err);
      return;
    }

    await _sleep(_backoff(attempt));
    options.extra[_attemptKey] = attempt + 1;
    try {
      handler.resolve(await _dio.fetch<Object?>(options));
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  /// Whether [err] is a transient failure of an idempotent request.
  static bool shouldRetry(DioException err) {
    final method = err.requestOptions.method.toUpperCase();
    if (!_idempotentMethods.contains(method)) return false;
    return switch (err.type) {
      DioExceptionType.connectionError ||
      DioExceptionType.connectionTimeout ||
      DioExceptionType.receiveTimeout => true,
      DioExceptionType.badResponse => _retryableStatuses.contains(
        err.response?.statusCode,
      ),
      _ => false,
    };
  }

  Duration _backoff(int attempt) {
    final baseMs = 300 * pow(3, attempt).toInt();
    return Duration(milliseconds: baseMs + _random.nextInt(100));
  }
}

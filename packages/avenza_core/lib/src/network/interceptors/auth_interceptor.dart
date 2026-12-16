import 'package:avenza_core/src/network/api_headers.dart';
import 'package:avenza_core/src/session/session.dart';
import 'package:dio/dio.dart';

/// Attaches the bearer token and reports 401 responses to the session.
///
/// This is a seam only: no refresh is attempted here yet. The auth phase will
/// implement single-flight refresh rotation behind
/// [SessionTokenSource.onUnauthorized] and replay the request.
class AuthInterceptor extends Interceptor {
  /// Creates the interceptor for a session token source.
  new(this._session);

  final SessionTokenSource _session;

  static const _sentBearerKey = 'avenza.sentBearer';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = _session.accessToken;
    final hasToken = token != null && token.isNotEmpty;
    if (hasToken) {
      options.headers[ApiHeaders.authorization] = 'Bearer $token';
    } else {
      options.headers.remove(ApiHeaders.authorization);
    }
    options.extra[_sentBearerKey] = hasToken;
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final sentBearer = err.requestOptions.extra[_sentBearerKey] == true;
    if (err.response?.statusCode == 401 && sentBearer) {
      await _session.onUnauthorized();
    }
    handler.next(err);
  }
}

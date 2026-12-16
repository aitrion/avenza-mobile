import 'package:avenza_core/src/errors/app_failure.dart';
import 'package:avenza_core/src/errors/failure_mapper.dart';
import 'package:avenza_core/src/network/api_envelope.dart';
import 'package:avenza_core/src/network/api_headers.dart';
import 'package:dio/dio.dart';

/// The only way features talk to the AVENZA API.
///
/// Decodes success envelopes and converts every failure into an
/// [AppFailure], so features never see Dio types. Paths are relative to
/// `/api/v1` and start with `/`, for example `/health`.
class ApiClient {
  /// Creates a client over a configured [Dio] (see `createApiDio`).
  new(this._dio);

  final Dio _dio;

  /// GETs [path] and decodes the `data` object of the envelope.
  ///
  /// [acceptStatuses] lists non-2xx statuses whose body is still a success
  /// envelope (for example `GET /health` returns 503 with `{"data": ...}`).
  /// If such a response carries an error envelope instead, it becomes an
  /// [ApiFailure] as usual.
  ///
  /// Throws [AppFailure].
  Future<T> getData<T>(
    String path, {
    required JsonDecoder<T> decode,
    Map<String, Object?>? query,
    Set<int> acceptStatuses = const {},
  }) {
    return _send(
      () => _dio.get<Object?>(
        path,
        queryParameters: query,
        options: Options(validateStatus: _accepting(acceptStatuses)),
      ),
      (body) => decodeDataEnvelope(body, decode),
    );
  }

  /// GETs a paginated list at [path] and decodes `data` and `meta`.
  ///
  /// Throws [AppFailure].
  Future<Paged<T>> getPage<T>(
    String path, {
    required JsonDecoder<T> decode,
    Map<String, Object?>? query,
  }) {
    return _send(
      () => _dio.get<Object?>(path, queryParameters: query),
      (body) => decodePagedEnvelope(body, decode),
    );
  }

  Future<R> _send<R>(
    Future<Response<Object?>> Function() request,
    R Function(Object? body) decodeBody,
  ) async {
    final Response<Object?> response;
    try {
      response = await request();
    } on DioException catch (e) {
      throw failureFromDioException(e);
    }

    final status = response.statusCode ?? 0;
    final isSuccess = status >= 200 && status < 300;
    // An accepted non-2xx status may still carry the error envelope.
    if (!isSuccess && _hasErrorEnvelope(response.data)) {
      throw failureFromResponse(response);
    }
    try {
      return decodeBody(response.data);
    } on FormatException {
      throw UnexpectedFailure(
        statusCode: response.statusCode,
        requestId: response.headers.value(ApiHeaders.requestId),
        reason: 'invalid_success_body',
      );
    }
  }

  static bool _hasErrorEnvelope(Object? body) =>
      body is Map<String, Object?> && body.containsKey('error');

  static ValidateStatus _accepting(Set<int> extra) =>
      (status) =>
          status != null &&
          ((status >= 200 && status < 300) || extra.contains(status));
}

/// Generic error codes from the backend's `docs/API_CONVENTIONS.md`.
///
/// These are plain strings, not an enum: the API may add codes within v1, and
/// clients must treat unknown codes as a generic error. Domain codes (for
/// example `otp_expired`) are added here when their module is integrated.
abstract final class ApiErrorCode {
  /// 400: malformed request.
  static const badRequest = 'bad_request';

  /// 400: one or more fields are invalid; see `ApiFailure.fieldErrors`.
  static const validationFailed = 'validation_failed';

  /// 401: missing, invalid or expired access token.
  static const unauthorized = 'unauthorized';

  /// 403: authenticated but not permitted.
  static const forbidden = 'forbidden';

  /// 404: not found or not visible to the caller.
  static const notFound = 'not_found';

  /// 405: method not allowed.
  static const methodNotAllowed = 'method_not_allowed';

  /// 409: conflicts with the current state.
  static const conflict = 'conflict';

  /// 413: body too large.
  static const payloadTooLarge = 'payload_too_large';

  /// 415: wrong content type.
  static const unsupportedMediaType = 'unsupported_media_type';

  /// 429: rate limited; the response carries `Retry-After`.
  static const rateLimited = 'rate_limited';

  /// 500: unexpected server error.
  static const internalError = 'internal_error';

  /// 503: a dependency is unavailable.
  static const serviceUnavailable = 'service_unavailable';
}

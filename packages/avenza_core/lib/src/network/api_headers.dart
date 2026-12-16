/// HTTP header names and fixed values used with the AVENZA API.
abstract final class ApiHeaders {
  /// Correlates a request with server logs and error bodies.
  static const requestId = 'X-Request-ID';

  /// Identifies the client type to the API (see the backend's AUTH_DESIGN).
  static const client = 'X-Client';

  /// Value of [client] sent by the Flutter apps.
  static const clientMobile = 'mobile';

  /// Bearer token header.
  static const authorization = 'Authorization';

  /// Client-generated UUID that makes create operations safe to retry.
  /// Required by `POST /orders` and `POST /shops/{shopId}/bills`.
  static const idempotencyKey = 'Idempotency-Key';
}

/// The versioned API prefix appended to `AppConfig.apiBaseUrl`.
///
/// The API is additive within v1. Moving to v2 is a deliberate code change,
/// not configuration.
const apiBasePath = '/api/v1';

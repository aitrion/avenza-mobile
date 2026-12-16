import 'package:avenza_core/src/errors/api_error_code.dart';
import 'package:flutter/foundation.dart';

/// A failure the UI can present. Repositories throw these, never raw
/// transport exceptions.
///
/// [message] is always safe to show to end users.
@immutable
sealed class AppFailure implements Exception {
  const new();

  /// A user-facing message.
  String get message;
}

/// The device could not reach the server (no network, DNS failure,
/// connection refused).
final class OfflineFailure extends AppFailure {
  /// Creates an offline failure.
  const new();

  @override
  String get message =>
      'You appear to be offline. Check your connection and try again.';
}

/// The server did not respond in time.
final class TimeoutFailure extends AppFailure {
  /// Creates a timeout failure.
  const new();

  @override
  String get message =>
      'The server is taking too long to respond. Please try again.';
}

/// The request was cancelled by the app.
final class CancelledFailure extends AppFailure {
  /// Creates a cancellation failure.
  const new();

  @override
  String get message => 'The request was cancelled.';
}

/// The API answered with the standard error envelope:
/// `{"error": {"code", "message", "details?", "requestId"}}`.
final class ApiFailure extends AppFailure {
  /// Creates a failure from a decoded error envelope.
  const new({
    required this.statusCode,
    required this.code,
    required this.message,
    this.requestId,
    this.fieldErrors = const [],
  });

  /// HTTP status code.
  final int statusCode;

  /// Stable machine-readable code. Branch on this, never on [message].
  /// Unknown codes must be treated as a generic error.
  final String code;

  @override
  final String message;

  /// Request ID to quote to support.
  final String? requestId;

  /// Field errors when [code] is `validation_failed`.
  final List<FieldError> fieldErrors;

  /// Whether the access token was missing, invalid or expired.
  bool get isUnauthorized => statusCode == 401;

  /// Whether the caller is authenticated but not permitted.
  bool get isForbidden => statusCode == 403 || code == ApiErrorCode.forbidden;

  /// Whether the resource does not exist or is not visible to the caller.
  bool get isNotFound => statusCode == 404;

  @override
  String toString() => 'ApiFailure($statusCode, $code, requestId: $requestId)';
}

/// Anything else: an unexpected response shape, a non-JSON body (for example
/// an HTML page from a proxy), a TLS problem or an unknown transport error.
final class UnexpectedFailure extends AppFailure {
  /// Creates an unexpected failure.
  ///
  /// [reason] is a short developer-facing description. It must never contain
  /// tokens, request bodies or personal data.
  const new({this.statusCode, this.requestId, this.reason});

  /// HTTP status code, when a response was received.
  final int? statusCode;

  /// Request ID from the response header, when available.
  final String? requestId;

  /// Developer-facing reason.
  final String? reason;

  @override
  String get message => 'Something went wrong. Please try again.';

  @override
  String toString() =>
      'UnexpectedFailure(status: $statusCode, reason: $reason, '
      'requestId: $requestId)';
}

/// One entry of `error.details` for `validation_failed`.
@immutable
class FieldError {
  /// Creates a field error.
  const new({required this.field, required this.rule, required this.message});

  /// Dotted field path, for example `address.pinCode`.
  final String field;

  /// The validation rule that failed, for example `required`.
  final String rule;

  /// User-facing message.
  final String message;

  /// Decodes a field error, or returns `null` if [json] is not one.
  static FieldError? tryParse(Object? json) {
    if (json case {
      'field': final String field,
      'rule': final String rule,
      'message': final String message,
    }) {
      return FieldError(field: field, rule: rule, message: message);
    }
    return null;
  }

  @override
  bool operator ==(Object other) =>
      other is FieldError &&
      other.field == field &&
      other.rule == rule &&
      other.message == message;

  @override
  int get hashCode => Object.hash(field, rule, message);
}

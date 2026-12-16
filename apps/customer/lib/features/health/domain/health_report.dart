import 'package:avenza_core/avenza_core.dart';
import 'package:flutter/foundation.dart';

/// Overall API status from `GET /api/v1/health`.
enum HealthStatus {
  ok,
  unavailable,

  /// A value this app version does not know (the API is additive).
  unknown;

  static HealthStatus parse(String value) => switch (value) {
    'ok' => ok,
    'unavailable' => unavailable,
    _ => unknown,
  };
}

/// Status of one dependency, for example the database.
enum DependencyStatus {
  up,
  down,
  unknown;

  static DependencyStatus parse(String value) => switch (value) {
    'up' => up,
    'down' => down,
    _ => unknown,
  };
}

@immutable
class DependencyCheck {
  const new({required this.status, required this.latency});

  factory fromJson(JsonMap json) {
    if (json case {
      'status': final String status,
      'latencyMs': final int latencyMs,
    }) {
      return DependencyCheck(
        status: DependencyStatus.parse(status),
        latency: Duration(milliseconds: latencyMs),
      );
    }
    throw const FormatException('Invalid dependency check.');
  }

  final DependencyStatus status;
  final Duration latency;
}

/// The API's readiness report (OpenAPI schema `HealthReport`).
@immutable
class HealthReport {
  const new({
    required this.status,
    required this.version,
    required this.uptime,
    required this.checks,
  });

  factory fromJson(JsonMap json) {
    if (json case {
      'status': final String status,
      'version': final String version,
      'uptimeSeconds': final int uptimeSeconds,
      'checks': final JsonMap checks,
    }) {
      return HealthReport(
        status: HealthStatus.parse(status),
        version: version,
        uptime: Duration(seconds: uptimeSeconds),
        checks: {
          for (final MapEntry(:key, :value) in checks.entries)
            if (value is JsonMap) key: DependencyCheck.fromJson(value),
        },
      );
    }
    throw const FormatException('Invalid health report.');
  }

  final HealthStatus status;
  final String version;
  final Duration uptime;
  final Map<String, DependencyCheck> checks;

  bool get isHealthy => status == HealthStatus.ok;
}

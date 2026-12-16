import 'package:avenza_core/src/config/app_environment.dart';
import 'package:flutter/foundation.dart';

/// Thrown when the compile-time configuration is missing or invalid.
///
/// [problems] name configuration keys only. They never contain values, so
/// they are safe to show on screen and in logs.
class AppConfigException implements Exception {
  /// Creates an exception listing every configuration problem found.
  const new(this.problems);

  /// One human-readable line per problem.
  final List<String> problems;

  @override
  String toString() => 'Invalid app configuration:\n- ${problems.join('\n- ')}';
}

/// Build-time configuration for an AVENZA app.
///
/// Values come from `--dart-define-from-file=config/<env>.json` and are
/// compiled into the binary. Anyone can extract them, so they must never
/// contain secrets.
@immutable
class AppConfig {
  /// Creates a configuration. Prefer [AppConfig.parse], which validates.
  const new({
    required this.environment,
    required this.apiBaseUrl,
    this.httpLogs = false,
  });

  /// Reads and validates the values passed with `--dart-define`.
  ///
  /// Throws [AppConfigException] when a value is missing or invalid.
  factory fromEnvironment() => AppConfig.parse(const {
    keyAppEnv: String.fromEnvironment(keyAppEnv),
    keyApiBaseUrl: String.fromEnvironment(keyApiBaseUrl),
    keyHttpLogs: String.fromEnvironment(keyHttpLogs),
  });

  /// Validates raw configuration [values] and builds an [AppConfig].
  ///
  /// Rules:
  /// - `APP_ENV` is required and must be `dev`, `staging` or `prod`.
  /// - `API_BASE_URL` is required and must be an origin only
  ///   (`scheme://host[:port]`), with no path, query or credentials.
  /// - `staging` and `prod` must use `https`.
  /// - `HTTP_LOGS` is optional: `true` or `false`.
  ///
  /// Throws [AppConfigException] listing every problem found.
  factory parse(Map<String, String> values) {
    final problems = <String>[];

    final rawEnv = values[keyAppEnv]?.trim() ?? '';
    final environment = AppEnvironment.tryParse(rawEnv);
    if (rawEnv.isEmpty) {
      problems.add('$keyAppEnv is required (dev, staging or prod).');
    } else if (environment == null) {
      problems.add('$keyAppEnv must be one of: dev, staging, prod.');
    }

    final apiBaseUrl = _parseOrigin(
      values[keyApiBaseUrl]?.trim() ?? '',
      environment,
      problems,
    );

    final rawLogs = values[keyHttpLogs]?.trim() ?? '';
    final httpLogs = rawLogs == 'true';
    if (rawLogs.isNotEmpty && rawLogs != 'true' && rawLogs != 'false') {
      problems.add('$keyHttpLogs must be true or false.');
    }

    if (problems.isNotEmpty || environment == null || apiBaseUrl == null) {
      throw AppConfigException(List.unmodifiable(problems));
    }
    return AppConfig(
      environment: environment,
      apiBaseUrl: apiBaseUrl,
      httpLogs: httpLogs,
    );
  }

  /// Key for the deployment environment.
  static const keyAppEnv = 'APP_ENV';

  /// Key for the API origin, for example `http://localhost:8080`.
  static const keyApiBaseUrl = 'API_BASE_URL';

  /// Key that enables request logging in debug builds.
  static const keyHttpLogs = 'HTTP_LOGS';

  /// The environment this binary targets.
  final AppEnvironment environment;

  /// API origin without a path, for example `http://localhost:8080`.
  /// The client appends the versioned prefix (`/api/v1`).
  final Uri apiBaseUrl;

  /// Whether to log request summaries. Honoured in debug builds only.
  final bool httpLogs;

  static Uri? _parseOrigin(
    String raw,
    AppEnvironment? environment,
    List<String> problems,
  ) {
    if (raw.isEmpty) {
      problems.add('$keyApiBaseUrl is required.');
      return null;
    }
    final uri = Uri.tryParse(raw);
    if (uri == null ||
        !(uri.isScheme('http') || uri.isScheme('https')) ||
        uri.host.isEmpty) {
      problems.add('$keyApiBaseUrl must be an absolute http(s) URL.');
      return null;
    }
    final hasPath = uri.path.isNotEmpty && uri.path != '/';
    if (hasPath || uri.hasQuery || uri.hasFragment || uri.userInfo.isNotEmpty) {
      problems.add(
        '$keyApiBaseUrl must be an origin only (scheme://host[:port]), '
        'without a path, query or credentials.',
      );
      return null;
    }
    if (environment != null &&
        environment != AppEnvironment.dev &&
        !uri.isScheme('https')) {
      problems.add('$keyApiBaseUrl must use https for ${environment.name}.');
      return null;
    }
    return uri.replace(path: '');
  }

  @override
  bool operator ==(Object other) =>
      other is AppConfig &&
      other.environment == environment &&
      other.apiBaseUrl == apiBaseUrl &&
      other.httpLogs == httpLogs;

  @override
  int get hashCode => Object.hash(environment, apiBaseUrl, httpLogs);
}

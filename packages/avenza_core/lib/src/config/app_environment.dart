/// The deployment environment an app binary was built for.
///
/// Selected at build time with `--dart-define-from-file=config/<env>.json`.
enum AppEnvironment {
  /// Local development against a developer's own API.
  dev,

  /// Shared pre-production environment.
  staging,

  /// Production. Store builds only.
  prod;

  /// Returns the environment whose [name] equals [value], or `null`.
  static AppEnvironment? tryParse(String value) {
    for (final environment in values) {
      if (environment.name == value) return environment;
    }
    return null;
  }

  /// Whether this is the production environment.
  bool get isProduction => this == prod;
}

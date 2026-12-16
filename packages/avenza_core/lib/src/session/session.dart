import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Supplies the in-memory access token and is told when the API rejects it.
///
/// This is the seam for the auth phase. That phase will provide an
/// implementation that keeps the access token in memory, stores the refresh
/// token in Keychain or Keystore, and performs single-flight refresh rotation
/// inside [onUnauthorized].
abstract interface class SessionTokenSource {
  /// The current access token, or `null` when signed out.
  String? get accessToken;

  /// Called once when a request that carried a bearer token got HTTP 401.
  Future<void> onUnauthorized();
}

/// The foundation's default: there is never a session.
class NoSessionTokenSource implements SessionTokenSource {
  /// Creates a token source with no session.
  const new();

  @override
  String? get accessToken => null;

  @override
  Future<void> onUnauthorized() async {}
}

/// Coarse session state used by route guards.
enum SessionStatus {
  /// Not yet known, for example while restoring a session at start-up.
  unknown,

  /// No signed-in user.
  signedOut,

  /// A user is signed in.
  signedIn,
}

/// The token source used by the API client. Overridden in the auth phase.
final sessionTokenSourceProvider = Provider<SessionTokenSource>(
  (ref) => const NoSessionTokenSource(),
);

/// Current session state. Always [SessionStatus.signedOut] until the auth
/// phase provides a real implementation.
final sessionStatusProvider = Provider<SessionStatus>(
  (ref) => SessionStatus.signedOut,
);

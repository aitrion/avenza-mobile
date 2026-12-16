/// A Riverpod `Retry` policy that never retries.
///
/// Riverpod 3 retries failed providers automatically. AVENZA disables that
/// in the root `ProviderScope` (`retry: noProviderRetry`): transient network
/// failures are already retried by the API client for idempotent requests,
/// and everything else needs an explicit user action.
Duration? noProviderRetry(int retryCount, Object error) => null;

# avenza_core

Shared core for the AVENZA Flutter apps. It is internal to this workspace and not published.

| Area | Exports |
|---|---|
| Config | `AppConfig`, `AppEnvironment`, `AppConfigException`, `appConfigProvider` |
| Network | `ApiClient`, `apiClientProvider`, `dioProvider`, `ApiHeaders`, `apiBasePath`, `PageMeta`, `Paged` |
| Errors | sealed `AppFailure` (`OfflineFailure`, `TimeoutFailure`, `ApiFailure`, `UnexpectedFailure`, `CancelledFailure`), `FieldError`, `ApiErrorCode` |
| Session seam | `SessionTokenSource`, `NoSessionTokenSource`, `SessionStatus`, `sessionTokenSourceProvider`, `sessionStatusProvider` |
| State | `noProviderRetry` (Riverpod retry policy) |
| Theme | `buildAvenzaLightTheme()`, `AvenzaColors`, `AvenzaSpacing`, `AvenzaRadius`, `AvenzaSizes`, `AvenzaStatusColors` |
| Widgets | `LoadingView`, `EmptyView`, `ErrorView`, `OfflineView`, `PermissionDeniedView`, `StateMessageView`, `AsyncValueView`, `EnvironmentBanner` |
| Tests only | `package:avenza_core/testing.dart`: `FakeHttpClientAdapter`, `jsonResponse`, `textResponse`, `connectionError`, `createTestApiClient`, `testAppConfig` |

See [../../docs/ARCHITECTURE.md](../../docs/ARCHITECTURE.md).

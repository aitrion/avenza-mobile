# AVENZA mobile: architecture

## Workspace

A Dart **pub workspace** with one dependency resolution (`pubspec.lock` at the root):

- `packages/avenza_core`: infrastructure shared by every AVENZA app. It contains no features and no screens beyond generic state views.
- `apps/customer`: the customer app.
- `apps/business`: the business companion app. It is added in roadmap phase 11 and reuses `avenza_core` unchanged.

Rule: `avenza_core` never imports an app, and apps never import `package:avenza_core/src/...`. They use only the `avenza_core.dart` exports, plus `testing.dart` from tests.

## Inside an app

```
lib/
  main.dart                 → bootstrap()
  app/
    bootstrap.dart          validate config → ProviderScope(overrides, retry: noProviderRetry) → app
    app.dart                MaterialApp.router, theme, environment banner, config error app
    router/                 AppRoute enum, GoRouter provider, pure guardRedirect()
  features/<feature>/
    domain/                 immutable models with explicit fromJson (no codegen)
    data/                   repositories: call ApiClient, return models, throw AppFailure
    presentation/           providers (FutureProvider / Notifier), screens, widgets
```

- **Feature-first.** Each feature owns its models, repository and screens. Cross-feature sharing goes into `avenza_core` only when a second app or feature needs it.
- **Riverpod without code generation.** Providers live next to what they provide. Tests override them with `overrideWithValue`, using `ProviderContainer.test()` in unit tests.
- **Riverpod's automatic provider retry is disabled** (`retry: noProviderRetry`). Transient network failures are retried once, in the API client, for idempotent requests only. Everything else waits for an explicit user action ("Try again" or pull to refresh).

## Networking

```
feature repository → ApiClient.getData/getPage → Dio
  interceptors: RequestId → Auth → Retry → DebugLog (debug + HTTP_LOGS only)
```

| Concern | Implementation |
|---|---|
| Base URL | `AppConfig.apiBaseUrl` (origin) + `/api/v1` |
| Default headers | `Accept: application/json`, `X-Client: mobile` |
| Request ID | A fresh UUID v4 `X-Request-ID` on every attempt; shown as "Reference: …" in error views |
| Auth | **Seam only.** `SessionTokenSource.accessToken` → `Authorization: Bearer …`; a 401 on a request that carried a bearer calls `onUnauthorized()`. Single-flight refresh rotation (refresh token in Keychain/Keystore, access token in memory) is implemented in the auth phase behind this interface. |
| Retry | GET, HEAD and OPTIONS only; connection errors, connect/receive timeouts, 502/503/504; at most 2 retries with backoff of about 300 ms and then 900 ms plus jitter. POST is never retried; creates become retry-safe through `Idempotency-Key` later. |
| Timeouts | Connect 10 s, send 20 s, receive 20 s |
| Logging | Debug builds with `HTTP_LOGS=true` only. Method, path, status, duration and request ID. Never headers, bodies or query strings. |

### Envelopes and errors

- Success `{"data": …}` is decoded by `decodeDataEnvelope`. A list `{"data": […], "meta": PageMeta}` is decoded by `decodePagedEnvelope`.
- Every failure becomes a sealed `AppFailure`:

| Failure | When | Default view |
|---|---|---|
| `OfflineFailure` | connection error | `OfflineView` |
| `TimeoutFailure` | connect, send or receive timeout | `ErrorView` |
| `ApiFailure` | standard error envelope (`code`, `message`, `requestId`, `fieldErrors`) | `PermissionDeniedView` for 403, otherwise `ErrorView` |
| `UnexpectedFailure` | non-JSON body (proxy HTML), unknown shape, bad certificate | `ErrorView` |
| `CancelledFailure` | request cancelled | `ErrorView` |

- Branch on `ApiFailure.code`, never on `message`. Codes are strings (`ApiErrorCode`), not an enum, because the API may add codes within v1 and unknown codes must stay generic.
- Models decode with Dart patterns, ignore unknown fields, and map unknown enum values to an `unknown` member.
- `acceptStatuses` handles endpoints whose non-2xx body is still `{"data": …}`. Today that is only `GET /health`, which returns 503 with a report when the database is down.

## UI foundation

- Theme: `buildAvenzaLightTheme()` built from the blueprint tokens. Primary `#2563EB`, navy `#14213D`, success `#16803C`, warning `#B45309`, surface `#F7F9FC`, border `#D9E1EC`, body text `#263247`. Danger `#B91C1C` is **interim** until Figma defines an error colour. Light theme only; platform fonts.
- Success and warning colours live in the `AvenzaStatusColors` theme extension. Status is always conveyed with text or an icon as well as colour.
- 48 dp minimum touch targets (`MaterialTapTargetSize.padded` and button minimum sizes). Text scales with the system setting and is never clamped.
- Shared states: `LoadingView`, `EmptyView`, `ErrorView`, `OfflineView`, `PermissionDeniedView`, `AsyncValueView`. Tests check the Flutter accessibility guidelines (tap targets, labels, contrast) and the layout at 2x text size.
- OS permission denial (location, notifications) uses `PermissionDeniedView` with an alternative action. PIN-code entry must always remain possible.

## Routing

- `AppRoute` enum: `home` (`/`) and `signIn` (`/sign-in`, a placeholder). Unknown locations go to `NotFoundScreen`.
- `guardRedirect()` is pure. It sends signed-out users from `requiresAuth` routes to `/sign-in?from=…`, and signed-in users away from sign-in. `sessionStatusProvider` feeds it through `refreshListenable`; it always reports `signedOut` until the auth phase.
- The guard is UX only. The backend authorises every request.

## Testing

| Level | Where | Runs in CI |
|---|---|---|
| Unit (config, mappers, interceptors, envelopes, guard, models) | `*/test` | yes |
| Widget (state views, home screen states, app routing, accessibility) | `*/test` | yes |
| Integration (app boots and shows status, with a fake API) | `apps/customer/integration_test` | no (needs a device) |

`package:avenza_core/testing.dart` provides `FakeHttpClientAdapter`, `jsonResponse`, `textResponse`, `connectionError` and `createTestApiClient`. These run the real interceptors against canned responses, with no network.

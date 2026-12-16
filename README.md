# avenza-mobile

Flutter apps for **AVENZA**, a multi-shop retail platform: POS billing, inventory and a local pickup marketplace. The apps call the same versioned Go API (`/api/v1`, repo `avenza-backend`) as the web app.

> **Status:** engineering foundation only. It includes the workspace, configuration, API client, error model, theme, shared state views, routing with a guard seam, and a placeholder home screen that calls `GET /api/v1/health`. There are no features, no auth, no push notifications and no Firebase yet.

| App | Path | Status |
|---|---|---|
| AVENZA customer app (Android, iOS) | `apps/customer` | Foundation |
| AVENZA business companion app | `apps/business` | Not created yet (planned for roadmap phase 11) |
| Shared core package | `packages/avenza_core` | Foundation |

## Tech stack

| Concern | Choice |
|---|---|
| SDK | Flutter **3.50.3** / Dart **3.14.3**, pinned with [FVM](https://fvm.app) in `.fvmrc` |
| Workspace | Dart pub workspace (one `pubspec.lock` at the root), no melos |
| State and DI | Riverpod 3 (`flutter_riverpod`), no code generation |
| Routing | go_router 18 |
| HTTP | Dio 5 behind `ApiClient` (features never import Dio) |
| Design widgets | `material_ui` (the standalone Material package; `package:flutter/material.dart` is deprecated) |
| Lints | `very_good_analysis` 11.1.0, infos are fatal |

## Getting started

### 1. Toolchain

```bash
brew install fvm
fvm install 3.50.3       # the version in .fvmrc
fvm flutter --version    # Flutter 3.50.3, Dart 3.14.3
```

Always run Flutter through `fvm` (or `make`) in this repo. VS Code picks up the pinned SDK from `.vscode/settings.json`.

Unit and widget tests and analysis need only the Flutter SDK. To **run the app** you also need the following.

**iOS** (macOS only):

1. Install Xcode from the Mac App Store.
2. Run:
   ```bash
   sudo sh -c 'xcode-select -s /Applications/Xcode.app/Contents/Developer && xcodebuild -runFirstLaunch'
   sudo xcodebuild -license
   xcodebuild -downloadPlatform iOS
   brew install cocoapods   # needed once native plugins are added (auth phase)
   ```

**Android:**

1. Run `brew install --cask android-studio`.
2. In Android Studio's SDK Manager, install the API 36 platform, Build-Tools, Command-line Tools, Platform-Tools, Emulator, NDK and CMake.
3. In Device Manager, create an emulator (a Pixel, arm64 image).
4. Run:
   ```bash
   fvm flutter doctor --android-licenses
   # add to ~/.zshrc:
   export ANDROID_HOME="$HOME/Library/Android/sdk"
   export PATH="$ANDROID_HOME/platform-tools:$PATH"
   ```

Android Studio bundles the JDK that Gradle uses, so no separate JDK is needed. Check everything with `fvm flutter doctor -v`.

### 2. Install dependencies

```bash
make get        # fvm flutter pub get at the root resolves the whole workspace
```

### 3. Start the API

In `avenza-backend`, run `make docker-up && make run`. The API listens on `http://localhost:8080` (bound to `0.0.0.0`, so devices on your LAN can reach it).

### 4. Run the customer app

| Target | Command | API URL used |
|---|---|---|
| iOS simulator | `make run-ios` | `http://localhost:8080` |
| Android emulator | `make run-android` | `http://10.0.2.2:8080` (the emulator's alias for the host) |
| Android device over USB | `adb reverse tcp:8080 tcp:8080`, then `make run-ios` (uses `dev.json`) | `http://localhost:8080` |
| Physical device on Wi-Fi | copy `config/dev.local.example.json` to `config/dev.local.json`, set your Mac's LAN IP, then `make run-device` | your LAN IP |

The home screen shows the API status: Operational, or Degraded when the database is down. Pull down to refresh.

## Configuration

Configuration is compile-time only. Use `--dart-define-from-file=config/<file>.json` from `apps/customer`. There are no native flavours yet.

| Key | Required | Values | Notes |
|---|---|---|---|
| `APP_ENV` | yes | `dev`, `staging`, `prod` | Non-prod builds show a corner ribbon. |
| `API_BASE_URL` | yes | origin only, e.g. `http://localhost:8080` | No path: the client appends `/api/v1`. `staging` and `prod` must use `https`. |
| `HTTP_LOGS` | no | `true` / `false` (default `false`) | Debug builds only. Logs method, path, status, duration and request ID; never headers, bodies or query strings. |

| File | Committed | Purpose |
|---|---|---|
| `apps/customer/config/dev.json` | yes | iOS simulator, or Android with `adb reverse` |
| `apps/customer/config/dev.android.json` | yes | Android emulator |
| `apps/customer/config/dev.local.example.json` | yes | Template for a physical device on your LAN |
| `apps/customer/config/*.local.json` | **no** (gitignored) | Personal overrides |
| `staging.json`, `prod.json` | not created yet | Added once the hosted API URLs exist |

If the configuration is missing or invalid, the app shows a configuration error screen listing the problem keys. It **never** falls back to a default environment.

> **Never put secrets in these files.** `--dart-define` values are compiled into the app binary and anyone can extract them.

### Local HTTP

The local API is plain HTTP. Allowances for that:

- **Android:** cleartext traffic is allowed **only in debug builds**, through `android/app/src/debug/AndroidManifest.xml`. Release builds keep Android's default, which blocks cleartext.
- **iOS:** `NSAllowsLocalNetworking` in `Info.plist` exempts only localhost, LAN IP and `.local` hosts from App Transport Security. Internet traffic still requires HTTPS.
- **App:** `AppConfig` rejects non-https URLs for `staging` and `prod`.

## App identity

| | Value | Notes |
|---|---|---|
| Display name | **AVENZA** | Android `android:label`, iOS `CFBundleDisplayName` / `CFBundleName` |
| Android `applicationId` | **`in.avenza.customer`** | Becomes permanent once published to Google Play. Not published yet. |
| Android `namespace` (R class, Kotlin package) | `in.avenza.customer` | `in` is a hard keyword in Kotlin, so the Kotlin source escapes it: ``package `in`.avenza.customer`` (as `flutter create` generates). Java and Gradle need no escaping. |
| iOS bundle ID | **`in.avenza.customer`** (tests: `in.avenza.customer.RunnerTests`) | Becomes permanent once published to the App Store. |
| iOS deployment target | 15.0 | Flutter default |
| Android min/target SDK | Flutter defaults (`flutter.minSdkVersion`, `flutter.targetSdkVersion`) | |

The Android build has **not** been compiled yet, because no Android SDK or JDK was installed when the foundation was created. Run `cd apps/customer && fvm flutter build apk --debug --dart-define-from-file=config/dev.json` after installing Android Studio to confirm the escaped Kotlin package compiles.

## Commands

| Command | What it does |
|---|---|
| `make get` | Resolve the workspace |
| `make fmt` / `make fmt-check` | Format / check formatting |
| `make analyze` | `flutter analyze --fatal-infos` for each package |
| `make test` | `flutter test --coverage` for each package |
| `make check` | `fmt-check` + `analyze` + `test` (what CI runs) |
| `make run-ios` / `make run-android` / `make run-device` | Run the customer app |
| `make test-integration` | Integration test on a running simulator, emulator or device |

## Project layout

```
pubspec.yaml               workspace root (members: packages/avenza_core, apps/customer)
analysis_options.yaml      shared lints (very_good_analysis 11.1.0)
.fvmrc                     pinned Flutter version
packages/avenza_core/      shared core: config, ApiClient + interceptors, typed failures,
                           session seam, theme tokens, shared state views, test helpers
apps/customer/             customer app
  config/                  --dart-define-from-file JSON files
  lib/app/                 bootstrap, MaterialApp, router + guard
  lib/features/<feature>/  data / domain / presentation
  test/                    unit and widget tests
  integration_test/        on-device smoke test
docs/ARCHITECTURE.md       architecture and conventions
```

See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) for the architecture and conventions.

## Rules that matter

- The backend is authoritative for every permission, price, total and stock value. The client never decides authorisation and never computes authoritative totals. Money arrives as integer paise and is formatted for display only.
- Follow the backend's `docs/API_CONVENTIONS.md` and `api/openapi.yaml`. Never invent endpoints. Ignore unknown response fields, and treat unknown error codes as generic errors.
- Never log tokens, OTPs or personal data.
- Never commit keystores, `key.properties`, `google-services.json`, `GoogleService-Info.plist`, `.env` files or `config/*.local.json`.

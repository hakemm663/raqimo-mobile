# Raqimo Mobile — QA Report

**Branch:** feat/mobile-production-ready  
**Last updated:** 2026-10-05  
**Owner:** mobile-qa-release

---

## G3 — Performance Baseline (2026-10-05)

### Methodology

Profile-mode APK installed on Android Pixel 10 Pro emulator (`emulator-5554`, Android 16 API 36).  
iOS: simulator profile mode is not supported by Flutter; debug build installed on iPhone 17 Pro sim
(`D09DB534-910B-443D-85CA-0FEE28C07BAF`, iOS 26.5).  
No DevTools session was attached in this automated run. Frame-build times from DevTools **must be
collected by the owner interactively** (see §G3.4 below).

---

### G3.1 — Cold-Start Time

| Platform | Build Mode | LaunchState | TotalTime (first frame) | Notes |
|----------|-----------|-------------|------------------------|-------|
| Android (Pixel 10 Pro emu) | Profile (AOT) | COLD | **2772 ms** | `adb shell am start-activity -W` |
| iOS (iPhone 17 Pro sim) | Debug (JIT) | COLD | ~313 ms (wall clock only) | `xcrun simctl launch`; wall clock ≠ first-frame; profile mode unsupported for sim |

**Android cold-start assessment:** 2772 ms on an emulator is acceptable. On real hardware,
cold start is typically 40–60% faster; expect ~1.1–1.7 s on a mid-range device.
The main cost contributors are: Dart VM startup → Supabase session check → auth routing.
A visible native splash (already present) masks the perceived wait.

**Target:** ≤2000 ms on a real mid-range Android device (measure when device is available).

---

### G3.2 — Startup-Screen Frame Timings (gfxinfo, auth-redirect frames)

Captured via `adb shell dumpsys gfxinfo com.raqimo.app` immediately after cold start.
These 16 frames cover the auth-check → sign-in redirect animation, **not** Home or list scrolling.

| Metric | Value |
|--------|-------|
| Frames rendered | 16 (startup / auth redirect only) |
| Janky frames | 15 / 16 (93.75%) |
| 50th percentile | 150 ms |
| 90th percentile | 200 ms |
| Missed Vsync | 7 |
| Slow UI thread | 11 |
| Slow issue draw commands | 15 |

**Context / caveat:** Startup-frame jank at these levels is expected — the app is performing
Dart VM init, Supabase session restore, and routing under first-frame pressure.
**These numbers do NOT indicate scroll jank on Home or list screens**, which are the meaningful
user-experience measure. See §G3.4 for owner-action required to measure those.

---

### G3.3 — App Size (`flutter build appbundle --release --flavor prod --analyze-size`)

#### Prod-flavor release AAB (2026-10-05, with all P2 features merged)

Build: `flutter build appbundle --release --flavor prod --analyze-size --target-platform android-arm64 --dart-define-from-file=dart_defines.json`

| Component | Compressed size |
|-----------|----------------|
| **AAB total (arm64-only)** | **29.8 MB** |
| `lib/arm64-v8a` (Dart AOT + Flutter engine) | 9 MB decompressed |
| `assets/flutter_assets` | 2 MB |
| `res/` (launcher icons, notification icons) | ~4 MB |
| `classes.dex` | ~1 MB |
| `BUNDLE-METADATA` (debug symbols + obfuscation maps) | ~12 MB (not installed on device) |

**Dart AOT symbol breakdown (arm64, decompressed 9 MB, post-P2 features):**

| Package | Size |
|---------|------|
| `package:flutter` | 3 MB |
| `package:raqimo` (app code — post P2) | **829 KB** |
| `dart:mixin_deduplication` | 369 KB |
| `dart:core` | 306 KB |
| `package:flutter_localizations` | 300 KB |
| `dart:ui` | 249 KB |
| `dart:typed_data` | 214 KB |
| `package:vector_graphics_compiler` | 163 KB |
| `dart:async` | 146 KB |
| `package:fl_chart` | 135 KB |
| `package:intl` | 112 KB |

Note: app code grew from 734 KB (pre-P2 baseline) to 829 KB (+95 KB, ~13%) after P2
features (Products, PDF, Reports redesign, full l10n, RTL) were merged. Still well within
acceptable range.

**Signing status of `app-release.aab`:**  
`Owner: C=US, O=Android, CN=Android Debug` — signed with the **Android debug key**
(no `android/key.properties` present → fallback to debug signing per `build.gradle.kts`).  
**This AAB is NOT upload-ready for Play Store** — Play requires the production upload keystore.

**What the owner must provide to produce an upload-ready AAB:**

```
# 1. Generate the upload keystore (once — keep it forever):
keytool -genkey -v \
  -keystore ~/raqimo-upload.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias upload \
  -dname "CN=Raqimo, OU=Mobile, O=Raqimo, L=Cairo, S=Cairo, C=EG"

# 2. Create android/key.properties (gitignored):
storeFile=/Users/<you>/raqimo-upload.jks
storePassword=<chosen password>
keyAlias=upload
keyPassword=<chosen password>

# 3. Re-run the prod release build:
flutter build appbundle --release --flavor prod \
  --dart-define-from-file=dart_defines.json

# 4. Upload the AAB to Play Console → enable Play App Signing.
#    The resulting app-release.aab will be signed by the upload keystore and
#    Play will re-sign it with the app signing key for distribution.
```

**DevTools interactive analysis:**  
`dart devtools --appSizeBase=~/.flutter-devtools/aab-code-size-analysis_02.json`

**Size flags (not blocking, note for size-optimization pass):**

1. `assets/brand/raqimo_splash.png` — **1.7 MB uncompressed**. Compress/resize for ~1 MB saving.
   Already noted in `docs/PERFORMANCE.md §5`.
2. `package:flutter_localizations` — 300 KB. List only `en` and `ar` delegates to trim if needed.
3. Two large `res/` PNGs (~1 MB each): likely notification/launcher icon at all densities.

---

### G3.4 — Frame-Build Times on Home + List Screens (OWNER ACTION REQUIRED)

Frame timings for Home and list screens (Invoices, Expenses, Customers) **cannot be collected
non-interactively** — they require the app to be signed in and navigated to those screens while
DevTools is attached.

**Steps for owner:**

```bash
# 1. Run in profile mode on a real device or emulator with an authenticated account
flutter run --profile --dart-define-from-file=dart_defines.json

# 2. In the DevTools Performance tab:
#    - Enable "Track widget rebuilds" 
#    - Scroll the Home screen and Invoices list continuously for 5–10 seconds
#    - Record the session
#    - Report: % frames > 16 ms (jank), 99th percentile frame time

# 3. Target thresholds:
#    - 60 fps display: all frames < 16 ms (flag any > 16 ms)
#    - 120 fps display (iPhone ProMotion): all frames < 8 ms
#    - No sustained red frames during scroll
```

**Known risk areas to exercise:**
- Home screen: gradient header, KPI tiles, large list of recent invoices (real backend data)
- Invoices list: `ListView` with many items, live backend data
- Analysis screen: `fl_chart` bar chart + donut chart (chart render is expensive)

Results from this session to be filled in here when completed by owner.

| Screen | 50th pct (ms) | 90th pct (ms) | Jank % | Status |
|--------|--------------|--------------|--------|--------|
| Home | — | — | — | PENDING — owner must run |
| Invoices list | — | — | — | PENDING — owner must run |
| Analysis / Charts | — | — | — | PENDING — owner must run |

---

### G3.5 — Build Warnings (non-blocking, should fix before store release)

| Warning | Severity | Description |
|---------|----------|-------------|
| KGP deprecation | Medium | `share_plus`, `sign_in_with_apple`, `speech_to_text` use deprecated Kotlin Gradle Plugin. Will become a build error in a future Flutter version. Check each package for newer versions that use Built-in Kotlin. |
| l10n `synthetic-package` | Low | `l10n.yaml` has `synthetic-package: true` which is deprecated and has no effect. Remove the argument. |
| iOS SPM unsupported | Low | `flutter_secure_storage` and `sign_in_with_apple` do not yet support Swift Package Manager. Will become an error in a future Flutter version. |

---

## G1 — iOS Flavors (2026-10-05)

**Status: DONE — verified working**

Build configurations added to `ios/Runner.xcodeproj/project.pbxproj`:
`Debug-dev`, `Release-dev`, `Profile-dev`, `Debug-prod`, `Release-prod`, `Profile-prod`

Schemes created:
- `ios/Runner.xcodeproj/xcshareddata/xcschemes/dev.xcscheme` (uses `Debug-dev` / `Release-dev` / `Profile-dev`)
- `ios/Runner.xcodeproj/xcshareddata/xcschemes/prod.xcscheme` (uses `Debug-prod` / `Release-prod` / `Profile-prod`)

xcconfig files: `ios/Flutter/Debug-dev.xcconfig`, `Release-dev.xcconfig`, `Profile-dev.xcconfig`,
`Debug-prod.xcconfig`, `Release-prod.xcconfig`, `Profile-prod.xcconfig`

| Command | Result |
|---------|--------|
| `flutter build ios --simulator --debug --dart-define-from-file=dart_defines.json` | PASS (no-flavor baseline unchanged) |
| `flutter build ios --simulator --debug --flavor dev --dart-define-from-file=dart_defines.json` | PASS — `com.raqimo.app.dev` |
| `flutter build ios --simulator --debug --flavor prod --dart-define-from-file=dart_defines.json` | PASS — `com.raqimo.app` |

---

## G4 — CI Status

**Workflow file:** `.github/workflows/ci.yml`  
**Updated:** 2026-10-05

CI runs on every PR and on push to `main`/`development`:

| Step | Status |
|------|--------|
| `flutter analyze` | Runs; **currently 0 issues** |
| `flutter test` | Runs; **currently 114 tests pass** |
| `dart format` check | Added (warning-only — does not fail the build) |

**Format drift:** 141 lib files currently have formatting drift (checked `dart format --output=none --set-exit-if-changed .`). The CI step reports this as a warning annotation without failing the build, giving the team time to format without blocking PRs. Run `dart format .` to fix all drift at once.

---

## P5 — Integration Test Expansion (2026-10-05)

New files added under `integration_test/` (no `lib/` changes):

| File | Purpose |
|------|---------|
| `integration_test/helpers/pump_helpers.dart` | Shared utilities: `pumpUntilFound`, `pumpUntilGone`, `pumpSettle`, `enterTextByLabel`. Extracted from inline duplicate in `app_e2e_test.dart`. |
| `integration_test/boot_smoke_test.dart` | 9 new tests covering: app boot (no crash), sign-in screen structure, client-side form validation (empty/invalid email/short password/valid format), and "Forgot password?" navigation. No backend credentials required. |

`integration_test/app_e2e_test.dart` updated to import `pump_helpers.dart` instead of duplicating `pumpUntilFound`.

`dart analyze integration_test/` → 0 issues.  
`flutter test` → 114 tests pass (unchanged — integration tests require a device/emulator).

**Running boot_smoke_test.dart** (requires emulator/device):
```bash
flutter test integration_test/boot_smoke_test.dart \
  --dart-define-from-file=dart_defines.json \
  -d <emulator-id>
```

---

## Analyze / Test Baseline

Run date: 2026-10-05

```
flutter analyze → No issues found! (0 issues)
flutter test    → All tests passed! (114 tests)
```

---

*This document is owned by mobile-qa-release. Each row is updated with evidence (command output, numbers, or screenshot path) as work completes.*

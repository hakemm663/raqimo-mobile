# Store Readiness — Raqimo Mobile

**Branch:** feat/mobile-production-ready  
**Flutter:** 3.47.0 (stable) · Dart 3.13.0  
**Xcode:** 26.5 (Build 17F42) · iOS deployment target: 15.0  
**Android:** compileSdk/targetSdk = 36 (Flutter 3.47 default) · minSdk = 24  
**Last updated:** 2026-10-04

---

## §1 · Google Play: Target API Level

**Requirement (current):** New apps and updates must target Android 15 (API 35) or higher.  
**Deadline:** August 31, 2025 (extension available to November 1, 2025).  
**Next milestone:** August 31, 2026 → API 36 required for new submissions.  
**Source:** [developer.android.com/google/play/requirements/target-sdk](https://developer.android.com/google/play/requirements/target-sdk) (retrieved 2026-10-04)  
**Also:** [support.google.com/googleplay/android-developer/answer/11926878](https://support.google.com/googleplay/android-developer/answer/11926878) (retrieved 2026-10-04)

**Project status:** `flutter.targetSdkVersion` resolves to **36** (Android 16) via Flutter 3.47.0 `FlutterExtension.kt`. This exceeds both the current (35) and the 2026 (36) requirement.  
**Score: PASS** — no action needed.

---

## §2 · Android 15+ 16 KB Page-Size Requirement

**Requirement:** From November 1, 2025, all new apps and updates targeting Android 15+ must support 16 KB memory pages.  
**Source:** [median.co/blog/how-to-prepare-android-apps-google-play-16-kb-page-size-requirement](https://median.co/blog/how-to-prepare-android-apps-google-play-16-kb-page-size-requirement) (retrieved 2026-10-04)  
**Source:** [9to5google.com — android memory page size](https://9to5google.com/2025/05/08/android-memory-page-size/) (retrieved 2026-10-04)

**Project status:**  
- The app has **no custom NDK / C++ code** in `android/app/build.gradle.kts` — no `ndkVersion` override or `externalNativeBuild` block.  
- Flutter 3.x engine ships 16KB-aligned `.so` libraries since Flutter 3.22 (May 2024). Flutter 3.47.0 ships an engine dated 2026-08-11 — fully 16KB-aligned by default.  
- Third-party packages in `pubspec.yaml`: `speech_to_text` bundles native code. **Action required:** verify `speech_to_text` >= 7.x ships 16KB-aligned libraries (package is at 7.4.0 — check its changelog).  
**Score: LIKELY PASS / NEEDS VERIFICATION** — run `readelf -d build/app/intermediates/stripped_native_libs/**/*.so | grep LOAD` to confirm 16KB alignment on all `.so` files before release.

---

## §3 · App Store: Required Xcode / iOS SDK

**Requirement (effective April 24, 2025):** Apps uploaded to App Store Connect must be built with **Xcode 16** or later using the **iOS 18 SDK**.  
**Next requirement (effective April 28, 2026):** Must be built with **Xcode 26** or later using the **iOS 26 SDK**.  
**Source:** [developer.apple.com/news/upcoming-requirements](https://developer.apple.com/news/upcoming-requirements) (retrieved 2026-10-04)  
**Source:** [expo.dev/blog/apple-sdk-minimum-requirements](https://expo.dev/blog/apple-sdk-minimum-requirements) (retrieved 2026-10-04)

**Project status:**  
- Installed Xcode: **26.5** (Build 17F42) → satisfies both the April 2025 and April 2026 requirements.  
- iOS deployment target: **15.0** — minimum supported device runs iOS 15. This is allowed; the SDK requirement is about what Xcode version you build with, not the minimum deployment target.  
**Score: PASS** — Xcode 26 satisfies the iOS 26 SDK requirement ahead of the April 2026 deadline.

---

## §4 · Apple Guideline 4.8 — Sign in with Apple

**Requirement:** If an app offers **any** third-party or social login (Google, Facebook, Twitter, etc.) as a primary authentication method, it **must also offer Sign in with Apple** as an equivalent option.  
**Source:** [developer.apple.com/forums — App Review 4.8.0 Design: Login Services](https://developer.apple.com/forums/thread/765145) (retrieved 2026-10-04)  
**Source:** [vp0.com/blogs/apple-sign-in-required-rejection-fix-swiftui](https://vp0.com/blogs/apple-sign-in-required-rejection-fix-swiftui) (retrieved 2026-10-04)

**Project status:**  
- The app offers **Google Sign-In** via Supabase OAuth (`lib/features/auth/data/datasources/auth_remote_data_source.dart` L85–89; `lib/features/auth/domain/usecases/sign_in_with_google.dart`).  
- The sign-in page (`lib/features/auth/presentation/pages/sign_in_page.dart`) shows a `GoogleSignInButton` widget.  
- **No Sign in with Apple button or use case exists** anywhere in the codebase.  
**Score: 0 — BLOCKER** — App will be rejected by Apple on first review. Sign in with Apple must be added before any App Store submission. This requires:
  1. Add `sign_in_with_apple` package (or handle via Supabase `OAuthProvider.apple`).
  2. Enable "Sign in with Apple" capability in Xcode (`Runner.xcodeproj`).
  3. Add `AppleSignInButton` widget to `sign_in_page.dart`.
  4. Add `SignInWithApple` use case + DI registration.

---

## §5 · Google Play: Closed Testing Rule (New Personal Developer Accounts)

**Requirement:** New personal developer accounts created after November 13, 2023 must run a **closed test with a minimum of 12 testers** who have been opted in for at least **14 continuous days** before production access is granted. If active tester count drops below 12 at any point, the 14-day clock resets.  
**Source:** [support.google.com/googleplay/android-developer/answer/14151465](https://support.google.com/googleplay/android-developer/answer/14151465) (retrieved 2026-10-04)  
**Source:** [levelup.gitconnected.com — the 12 tester tax](https://levelup.gitconnected.com/the-12-tester-tax-google-plays-closed-testing-rule-is-quietly-killing-solo-devs-2cea83c2e338) (retrieved 2026-10-04)

**Project status:** Account type (personal vs. organisation) not confirmed by QA. Must verify with lead.  
- If personal account: recruit 12+ testers **before** targeting production. Start the closed track in Play Console immediately — the 14-day timer only starts when testers opt in and install.  
- Organisation accounts are exempt.  
**Score: UNVERIFIED** — lead must confirm account type and open closed track.

---

## §6 · Store Readiness Scoring Table

| # | Area | Requirement | Status | Score | Blocker? |
|---|------|-------------|--------|-------|----------|
| 1 | Android target API | API 35 min (Aug 2025); API 36 (Aug 2026) | targetSdk=36 via Flutter 3.47.0 | **PASS** | No |
| 2 | Android 16 KB page size | Nov 1, 2025 deadline; all .so aligned | No custom NDK; Flutter engine 16KB-aligned; speech_to_text needs verification | **LIKELY PASS** | Soft |
| 3 | Xcode / iOS SDK | Xcode 16+iOS 18 (Apr 2025); Xcode 26+iOS 26 (Apr 2026) | Xcode 26.5 installed | **PASS** | No |
| 4 | Sign in with Apple (guideline 4.8) | Required when Google Sign-In offered | Google Sign-In present; Apple Sign-In absent | **0 — BLOCKER** | **YES** |
| 5 | Google Play closed testing | 12 testers × 14 continuous days (personal accounts) | Account type unverified | **UNVERIFIED** | TBD |
| 6 | POST_NOTIFICATIONS runtime permission | Android 13+ requires runtime request | Manifest has `RECORD_AUDIO` only; no `POST_NOTIFICATIONS` | **0 — BLOCKER** | **YES** |
| 7 | PrivacyInfo.xcprivacy | Required for App Store since May 2024 | File not present in ios/Runner/ | **0 — BLOCKER** | **YES** |
| 8 | Release signing (Android) | Production keystore, not debug | `signingConfig = signingConfigs.getByName("debug")` in release build type | **0 — BLOCKER** | **YES** |
| 9 | Release signing (iOS) | Distribution provisioning profile | Not verified (requires Apple Developer account) | **UNVERIFIED** | TBD |
| 10 | App icons all densities | Both stores require full density sets | Not verified | **UNVERIFIED** | TBD |
| 11 | Splash / launch screens | Both stores require splash | LaunchScreen.storyboard present; Android splash not verified | **PARTIAL** | TBD |
| 12 | Version / build number | pubspec.yaml version drives both stores | `0.1.0+1` — pre-release; must bump before submission | **UNVERIFIED** | TBD |

---

## Blocker Summary (before any submission)

### App Store (iOS) — 3 confirmed blockers
1. **Sign in with Apple missing** (guideline 4.8) — will be rejected on first review.
2. **PrivacyInfo.xcprivacy absent** — required since May 2024; submission will be rejected.
3. **Release distribution profile / entitlements** — not yet configured; must be set up in Xcode.

### Google Play (Android) — 2 confirmed blockers
1. **POST_NOTIFICATIONS not in manifest** — Firebase Messaging push requires this permission on Android 13+.
2. **Release keystore not configured** — `build.gradle.kts` uses `signingConfigs.getByName("debug")` for release builds.

### Both stores
- **speech_to_text 16KB alignment** — needs readelf verification.
- **Closed-testing track** — open immediately if personal account; 14-day timer has not started.

---

*This document is owned by mobile-qa-release. Update each row with evidence (build log line, command output, or screenshot reference) as work completes. Unverified cells remain at score 0.*

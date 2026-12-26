# Raqimo mobile — release checklist (Google Play + App Store)

Bundle / application id: `com.raqimo.app` (Android and iOS). Version comes from
`pubspec.yaml` (`version: <name>+<build>`); bump the build number for every
store upload.

## 1. Build-time configuration (never committed)

Create `dart_defines.prod.json` from `dart_defines.prod.example.json` (gitignored — keep it in your password manager / CI
secrets) and pass it to every release build:

```json
{
  "SUPABASE_URL": "https://<project>.supabase.co",
  "SUPABASE_PUBLISHABLE_KEY": "sb_publishable_…",
  "BACKEND_URL": "https://api.raqmio.com/api/v1",
  "GOOGLE_SERVER_CLIENT_ID": "…apps.googleusercontent.com",
  "GOOGLE_IOS_CLIENT_ID": "…apps.googleusercontent.com"
}
```

Only public, RLS-scoped values belong here. No service-role key, no Groq,
Paymob or Firebase server keys — those live on the backend only.

Firebase (push): download from the Firebase console (project
`hasebha-b398b`) and drop in — both are gitignored:

- `android/app/google-services.json`
- `ios/Runner/GoogleService-Info.plist`

Without them the app runs normally; only push is off (the in-app inbox still
works).

## 2. Android flavors (`dev` / `prod`)

Two product flavors are configured in `android/app/build.gradle.kts`.

| Flavor | Application ID | App name | Use for |
|--------|---------------|----------|---------|
| `dev`  | `com.raqimo.app.dev` | Raqimo Dev | Daily development / QA install alongside prod |
| `prod` | `com.raqimo.app`     | Raqimo     | Store / release builds |

Create `dart_defines.local.json` from `dart_defines.local.example.json` for the
dev flavor (gitignored).

**Run (hot-reload):**
```bash
# dev
flutter run --flavor dev  --dart-define-from-file=dart_defines.local.json

# prod (release-like, no hot reload)
flutter run --flavor prod --dart-define-from-file=dart_defines.prod.json
```

**Build APK:**
```bash
flutter build apk --debug   --flavor dev  --dart-define-from-file=dart_defines.local.json
flutter build apk --release --flavor prod --dart-define-from-file=dart_defines.prod.json
```

**Build App Bundle (Play Store):**
```bash
flutter build appbundle --release --flavor prod --dart-define-from-file=dart_defines.prod.json
```

**Default (no flavor) — still works for quick local debug:**
```bash
flutter build apk --debug --dart-define-from-file=dart_defines.prod.json
```

---

## 3. Android (Play Console)

1. Create the upload keystore once and keep it safe (losing it means you
   can't update the app):
   ```
   keytool -genkey -v -keystore ~/raqimo-upload.jks -keyalg RSA -keysize 2048 \
     -validity 10000 -alias upload
   ```
2. `android/key.properties` (gitignored):
   ```
   storeFile=/absolute/path/raqimo-upload.jks
   storePassword=…
   keyAlias=upload
   keyPassword=…
   ```
   Without this file a release build is signed with the debug key, which
   Play rejects — that is the guard.
3. Build: `flutter build appbundle --release --flavor prod --dart-define-from-file=dart_defines.prod.json`
4. Upload `build/app/outputs/bundle/release/app-prod-release.aab`. Enable Play App
   Signing.
5. Data safety form: account (email, name), business & financial records
   the user enters, photos only when the user attaches a receipt/logo,
   microphone only for voice input, push token. Data is encrypted in transit,
   the user can delete their account in-app (Profile → Account → Delete).

Permissions declared: `INTERNET`, `RECORD_AUDIO` (voice input in Raqimo AI),
`POST_NOTIFICATIONS` (Android 13+ alerts). The camera is opened through the
system picker, so no `CAMERA` permission is needed.

## 3. iOS flavors (`dev` / `prod`)

Two flavors are configured via Xcode schemes and build configurations.

| Flavor | Bundle ID | Use for |
|--------|-----------|---------|
| `dev`  | `com.raqimo.app.dev` | Daily development / QA; runs alongside prod |
| `prod` | `com.raqimo.app`     | App Store / TestFlight builds |

Schemes: `dev.xcscheme` and `prod.xcscheme` in `ios/Runner.xcodeproj/xcshareddata/xcschemes/`.
Build configurations: `Debug-dev`, `Release-dev`, `Profile-dev`, `Debug-prod`, `Release-prod`,
`Profile-prod` in `ios/Runner.xcodeproj/project.pbxproj`.
xcconfig files: `ios/Flutter/Debug-dev.xcconfig`, `Release-dev.xcconfig`, etc.

**Run (hot-reload):**
```bash
# dev
flutter run --flavor dev  --dart-define-from-file=dart_defines.local.json

# prod
flutter run --flavor prod --dart-define-from-file=dart_defines.prod.json
```

**Build for simulator (test locally):**
```bash
flutter build ios --simulator --debug --flavor dev  --dart-define-from-file=dart_defines.local.json
flutter build ios --simulator --debug --flavor prod --dart-define-from-file=dart_defines.prod.json
```

**Build IPA (App Store):**
```bash
flutter build ipa --release --flavor prod --dart-define-from-file=dart_defines.prod.json
```

### App Store Connect

1. Xcode → Runner → Signing & Capabilities: select the team, keep automatic
   signing, add **Push Notifications** and **Background Modes → Remote
   notifications** (Info.plist already declares `remote-notification`).
2. Create App IDs for `com.raqimo.app` and `com.raqimo.app.dev` in the Apple
   Developer portal.
3. Upload the APNs auth key (.p8) to Firebase → Project settings → Cloud
   Messaging, so FCM can deliver to iOS.
4. Build: `flutter build ipa --release --flavor prod --dart-define-from-file=dart_defines.prod.json`
   then upload with Transporter or Xcode Organizer.
5. Privacy nutrition labels: same data as the Play data-safety form; no
   tracking. `ITSAppUsesNonExemptEncryption` is `false` (HTTPS only).
6. Review notes: give Apple a demo account with sample data, and mention
   account deletion is in Profile → Account.

Usage descriptions present: camera (receipt photos), photo library (logo /
receipt), microphone + speech recognition (talk to Raqimo AI).

## 4. Fastlane + Firebase App Distribution (G2)

Fastlane files live under `android/fastlane/` and `ios/fastlane/`. A shared
`Gemfile` and `fastlane/Pluginfile` at the repo root declare the dependencies.

### One-time setup

```bash
# Install Fastlane (skip if already installed)
brew install fastlane

# Install the Firebase App Distribution plugin (run from repo root)
fastlane add_plugin firebase_app_distribution

# Get a Firebase CI token (used in CI secrets, not committed)
firebase login:ci
```

Firebase App Distribution is in Firebase project **`hasebha-b398b`**.
Obtain the Android and iOS App IDs from Firebase console →
Project settings → General → Your apps → App ID.

### Required secrets (CI environment variables — never committed)

| Variable | Description |
|----------|-------------|
| `FIREBASE_TOKEN` | Output of `firebase login:ci` (or use service-account approach) |
| `GOOGLE_APPLICATION_CREDENTIALS` | Path to Firebase service-account JSON (preferred for CI) |
| `FIREBASE_ANDROID_APP_ID` | Android App ID, format `1:XXXXXXXXX:android:XXXXXXXX` |
| `FIREBASE_IOS_APP_ID` | iOS App ID, format `1:XXXXXXXXX:ios:XXXXXXXX` |
| `FIREBASE_TESTER_GROUPS` | Comma-separated tester group aliases, e.g. `qa-team` |
| `DART_DEFINES_FILE` | Path to dart_defines.prod.json (defaults to repo root) |

For iOS distribution: `MATCH_GIT_URL` + `MATCH_PASSWORD` are also needed once
code-signing profiles are set up with `fastlane match`.

### Running the lanes

```bash
# Android: prod AAB → Firebase App Distribution "testers" group (12 email invites)
cd android
fastlane android distribute

# Android: prod AAB → Firebase App Distribution (generic, uses FIREBASE_TESTER_GROUPS env)
cd android
fastlane android beta

# Android: dev debug APK → Firebase App Distribution (fast iteration)
cd android
fastlane android beta_dev

# iOS: prod IPA → Firebase App Distribution (requires signing setup first)
cd ios
fastlane ios beta

# iOS: TestFlight upload (stub — uncomment in ios/fastlane/Fastfile when ready)
cd ios
fastlane ios upload_tf
```

### Android — 12-tester invite via Firebase App Distribution

This is the owner's step-by-step for adding 12 testers and distributing:

**Step 1 — Create the "testers" group in Firebase Console (one-time)**
1. Open [Firebase Console](https://console.firebase.google.com) → Project `hasebha-b398b`.
2. Navigate to **App Distribution** → **Testers and Groups** tab.
3. Click **Add group** → set alias `testers` (this must match the `groups:` field in the Fastfile).
4. Click **Add testers**, then paste the 12 tester email addresses (comma-separated or one per line).
5. Save. Firebase sends invite emails automatically — testers must accept before you can distribute.

**Step 2 — Get a Firebase CI token (one-time)**
```bash
firebase login:ci
# Copy the output token — store it as FIREBASE_TOKEN
```
Alternatively, download a Firebase service-account JSON (Firebase Console → Project settings →
Service accounts → Generate new private key) and set `GOOGLE_APPLICATION_CREDENTIALS` to its path.

**Step 3 — Set your Android App ID**
From Firebase Console → Project settings → General → Your apps: copy the Android App ID.
Format: `1:328141579622:android:3bb7fe234b72d6c3c5d4a7` (already in `google-services.json`).

**Step 4 — Distribute**
```bash
export FIREBASE_TOKEN="<token from step 2>"
export FIREBASE_ANDROID_APP_ID="1:328141579622:android:3bb7fe234b72d6c3c5d4a7"
# dart_defines.prod.json must be present at the repo root (gitignored — copy from your password manager)

cd android
fastlane android distribute
```

The lane:
1. Builds `app-prod-release.aab` (signed with the debug key unless `android/key.properties` is present).
2. Uploads the AAB to Firebase App Distribution with `groups: "testers"`.
3. Firebase sends install-link emails to all members of the "testers" group.

**Note:** An AAB signed with the debug key will install via Firebase App Distribution for testing
but cannot be uploaded to the Play Store. Add `android/key.properties` (see §3 above) for a
production-signed build.

### iOS signing — owner action required

Full iOS distribution requires the Apple Developer account:
1. Log in at [developer.apple.com](https://developer.apple.com).
2. Create App IDs for `com.raqimo.app` and `com.raqimo.app.dev`.
3. Set up `fastlane match` with a private git repo for certificates (recommended),
   or configure manual profiles in Xcode → Signing & Capabilities.
4. Add `MATCH_GIT_URL` and `MATCH_PASSWORD` to CI secrets.
5. Uncomment the `sync_code_signing` line in `ios/fastlane/Fastfile`.

Until signing is configured, the iOS `beta` lane will fail at the `build_app`
step. The lane skeleton is in place; signing is the only missing piece.

---

## 5. Before every release

- `flutter analyze` → no issues
- `flutter test` → all green
- Smoke test on a real device against production: sign in, create invoice →
  share link on WhatsApp → open the link in a browser → the invoice timeline
  shows "Opened", the inbox shows a notification; record a payment → status
  becomes Paid on web too; record an expense with a receipt photo; ask Raqimo
  AI "How much am I waiting to collect?" and compare with Home.

# Raqimo mobile — release checklist (Google Play + App Store)

Bundle / application id: `com.raqimo.app` (Android and iOS). Version comes from
`pubspec.yaml` (`version: <name>+<build>`); the workflows set the build
number themselves.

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
5. Data safety form: account (email, name, phone), business & financial records
   the user enters, customer messages, photos only when the user attaches a
   receipt/logo, contacts only when one is picked as a customer, microphone only
   for voice input, precise location only at clock-in and during an active
   delivery, push token, usage data of Firebase Analytics. Data is encrypted in transit,
   the user can delete their account in-app (Profile → Account → Delete).

Permissions declared: `INTERNET`, `RECORD_AUDIO` (voice input in Raqimo AI),
`POST_NOTIFICATIONS` (Android 13+ alerts), `READ_CONTACTS` (pick a customer),
`ACCESS_FINE_LOCATION` and `ACCESS_COARSE_LOCATION` (clock-in, active delivery). `CAMERA` comes with
`mobile_scanner` (cashier barcodes).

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

## 4. Testers: Firebase App Distribution

A merge to `development` runs `.github/workflows/distribute.yml`:

1. every check of `ci.yml`;
2. a signed prod APK with build number `100 + run number`, so phones see an update;
3. a check that it is not signed with the debug key;
4. upload to the Firebase group `my-testers`, which e-mails each tester.

Try the same path from a branch, before merging:

```bash
gh workflow run distribute.yml --ref <branch>
gh run watch
```

Anyone can check that an APK came from this repository:
`gh attestation verify app-prod-release.apk --repo hakemm663/raqimo-mobile`.

**On the phone:** open the e-mail, sign in with the invited Google account, install.
Android updates an app in place only when both builds have the same signature. A copy
from `flutter run` (debug key) or from Google Play (Google's key) has to be removed once.

**Testers:** Firebase Console, project `hasebha-b398b`, App Distribution, group `my-testers`.

**GitHub secrets** (names only, read by `tool/ci/restore_release_config.sh`):
`ANDROID_KEYSTORE_BASE64`, `ANDROID_KEY_PROPERTIES`, `GOOGLE_SERVICES_JSON`,
`FIREBASE_OPTIONS_DART`, `DART_DEFINES_JSON`, `FIREBASE_SERVICE_ACCOUNT`.

**From this Mac:** `cd android && bundle exec fastlane android distribute`, with
`FIREBASE_ANDROID_APP_ID` and `GOOGLE_APPLICATION_CREDENTIALS` set.

## 5. Production

After the testers' build is approved: PR `development` -> `main`. The merge runs
`release.yml`: a signed AAB, the upload to Google Play, and a GitHub Release
`v<version>` with the AAB, mapping and symbols kept as an artifact.

The checks of the pull request are not repeated when `main` holds exactly the files that passed
there (`tool/ci/already_checked.sh`). In any other case, every check of `ci.yml` runs first.

Before the PR:

1. Raise the version name in `pubspec.yaml`. The build number is `100 + run number`.
2. Write what is new in `android/fastlane/metadata/android/{en-US,ar}/changelogs/default.txt`
   (500 characters at most).

**The track** is the repository variable `PLAY_TRACK`: `alpha` is the closed test, `production`
is everyone. Without the variable the AAB is built but not uploaded.
`gh variable set PLAY_TRACK --body alpha`

Google opens production only after a closed test with 12 testers for 14 days. Until then an
upload to `production` is refused (30 Dec 2026: "Precondition check failed").

Play Console -> App content -> **Foreground service permissions** has to be declared (`dataSync`:
a post's photo or video goes on uploading when the person leaves the app). Until then Google refuses
every upload from 2.2 on, also to the closed test.

**Who uploads:** the service account of the secret `FIREBASE_SERVICE_ACCOUNT`. Set up once:

1. Google Cloud, project `hasebha-b398b`: enable the Google Play Android Developer API.
2. Play Console -> Users and permissions -> Invite new users: the account's e-mail, for this
   app only, with "View app information" and "Release apps to testing tracks". Add "Release to
   production" on the day production opens.

"Managed publishing" is on in Play Console: what Google approved goes live only after
Publishing overview -> Publish.

The store page (`android/fastlane/metadata/android`) is sent after the bundle, by the job
`store-page`. The service account needs "Manage store presence" for it. See `docs/store/listing.md`.

### Events on the intro

The intro is the film of the website (`assets/intro/`). The package `splash_events` draws an event
over it: `christmas`, `new_year`, `ramadan`, `eid_al_fitr`, `eid_al_adha` or `easter`. The app reads
which one from `splash_events.json` on the branch `splash-live`, so a change needs no release. That
branch is a small project of its own and is never merged:

```bash
git worktree add ../raqimo-splash splash-live   # once
cd ../raqimo-splash && flutter pub get
dart run splash_events event ramadan --from 2027-02-08 --until 2027-03-09 --live
dart run splash_events end --live
```

Phones with 2.2.1 or newer show it on their next start. Android 7.0 does not trust GitHub's
certificate and keeps the plain intro.

## 6. Google sign-in

Google answers the app only when it knows the certificate that signed it. Each one needs an
Android OAuth client (package `com.raqimo.app` and the SHA-1) in the Google Cloud project
behind Firebase (`hasebha-b398b`). There are three:

| Certificate | Signs | Where to read the SHA-1 |
|---|---|---|
| Debug | `flutter run` | `cd android && ./gradlew signingReport` |
| Upload | testers' builds | the same command |
| Play app signing | installs from Google Play | Play Console -> App integrity |

Adding a fingerprint in Firebase normally creates the client. If the app says the build is
not registered for Google sign-in, look under Google Cloud -> Credentials for one with that
SHA-1 and create it by hand if it is missing. No new build is needed; it works after 5 minutes to a
few hours. The one for the upload certificate is called `Android upload key (testers)`.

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

#!/usr/bin/env bash
# Writes the gitignored release files from GitHub Secrets. Never prints values.
set -euo pipefail
cd "$(dirname "$0")/../.."
umask 077

for name in ANDROID_KEYSTORE_BASE64 ANDROID_KEY_PROPERTIES GOOGLE_SERVICES_JSON \
  FIREBASE_OPTIONS_DART DART_DEFINES_JSON FIREBASE_SERVICE_ACCOUNT; do
  [ -n "${!name:-}" ] || { echo "::error::GitHub secret $name is missing"; exit 1; }
done

backend=$(jq -r '.BACKEND_URL // empty' <<<"$DART_DEFINES_JSON")
[ "$backend" = 'https://api.raqmio.com/api/v1' ] || {
  echo '::error::BACKEND_URL in DART_DEFINES_JSON is not the live API'; exit 1; }

base64 --decode <<<"$ANDROID_KEYSTORE_BASE64" > android/app/upload-keystore.jks
printf '%s\n' "$ANDROID_KEY_PROPERTIES" > android/key.properties
printf '%s' "$GOOGLE_SERVICES_JSON" > android/app/google-services.json
printf '%s' "$FIREBASE_OPTIONS_DART" > lib/firebase_options.dart
printf '%s' "$DART_DEFINES_JSON" > dart_defines.prod.json
printf '%s' "$FIREBASE_SERVICE_ACCOUNT" > firebase-service-account.json

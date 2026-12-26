#!/usr/bin/env bash
# CI only: deletes what restore_release_config.sh wrote.
set -euo pipefail
[ "${CI:-}" = true ] || { echo 'Refusing to delete signing files outside CI'; exit 1; }
cd "$(dirname "$0")/../.."
rm -f android/app/upload-keystore.jks android/key.properties \
  android/app/google-services.json dart_defines.prod.json firebase-service-account.json

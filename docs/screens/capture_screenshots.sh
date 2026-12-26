#!/usr/bin/env bash
# =============================================================================
# capture_screenshots.sh
# Boots the iOS simulator and Android emulator, then captures a baseline
# screenshot set for every supported locale × theme combination.
#
# USAGE:
#   cd <project-root>
#   bash docs/screens/capture_screenshots.sh
#
# PREREQUISITES:
#   - dart_defines.prod.json present at project root (gitignored; never commit it)
#   - flutter, xcrun, adb on PATH
#   - Xcode / Android Studio installed
#   - Android emulator AVD named "Pixel_10_Pro" (flutter emulators shows it)
#
# OUTPUT:
#   docs/screens/baseline/
#     ios/en_light/  ios/en_dark/  ios/ar_light/  ios/ar_dark/
#     android/en_light/  android/en_dark/  android/ar_light/  android/ar_dark/
#
# Each file is named: <route_slug>.png
# =============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
BASELINE_DIR="$SCRIPT_DIR/baseline"
DART_DEFINES="$PROJECT_ROOT/dart_defines.prod.json"

IOS_SIM_NAME="iPhone 17 Pro"
ANDROID_AVD="Pixel_10_Pro"

# ---------------------------------------------------------------------------
# Guard: dart_defines.prod.json must exist
# ---------------------------------------------------------------------------
if [[ ! -f "$DART_DEFINES" ]]; then
  echo "ERROR: $DART_DEFINES not found."
  echo "  Copy dart_defines.prod.example.json → dart_defines.prod.json and fill in real values."
  exit 1
fi

# ---------------------------------------------------------------------------
# Helper: log with timestamp
# ---------------------------------------------------------------------------
log() { echo "[$(date '+%H:%M:%S')] $*"; }

# ---------------------------------------------------------------------------
# Helper: take screenshot from iOS simulator
# ios_screenshot <udid> <output_path>
# ---------------------------------------------------------------------------
ios_screenshot() {
  local udid="$1"
  local output="$2"
  xcrun simctl io "$udid" screenshot "$output"
}

# ---------------------------------------------------------------------------
# Helper: take screenshot from Android emulator
# android_screenshot <output_path>
# ---------------------------------------------------------------------------
android_screenshot() {
  local output="$1"
  adb shell screencap -p /sdcard/raqimo_screen.png
  adb pull /sdcard/raqimo_screen.png "$output"
  adb shell rm /sdcard/raqimo_screen.png
}

# ---------------------------------------------------------------------------
# Helper: set iOS appearance (light|dark)
# ---------------------------------------------------------------------------
set_ios_appearance() {
  local udid="$1"
  local mode="$2"  # "light" or "dark"
  if [[ "$mode" == "dark" ]]; then
    xcrun simctl ui "$udid" appearance dark
  else
    xcrun simctl ui "$udid" appearance light
  fi
}

# ---------------------------------------------------------------------------
# Helper: set Android appearance (light|dark)
# ---------------------------------------------------------------------------
set_android_appearance() {
  local mode="$1"
  if [[ "$mode" == "dark" ]]; then
    adb shell cmd uimode night yes
  else
    adb shell cmd uimode night no
  fi
}

# ---------------------------------------------------------------------------
# Boot iOS simulator
# ---------------------------------------------------------------------------
log "Looking for iOS simulator: $IOS_SIM_NAME"
IOS_UDID=$(xcrun simctl list devices available --json \
  | python3 -c "
import sys, json
devs = json.load(sys.stdin)
for runtime, devices in devs['devices'].items():
  for d in devices:
    if d['name'] == '$IOS_SIM_NAME' and d['isAvailable']:
      print(d['udid'])
      sys.exit(0)
print('')
" 2>/dev/null || true)

if [[ -z "$IOS_UDID" ]]; then
  log "WARNING: '$IOS_SIM_NAME' not found — skipping iOS screenshots."
  SKIP_IOS=1
else
  SKIP_IOS=0
  log "iOS simulator UDID: $IOS_UDID"
  STATE=$(xcrun simctl list devices --json \
    | python3 -c "
import sys, json
devs = json.load(sys.stdin)
for runtime, devices in devs['devices'].items():
  for d in devices:
    if d['udid'] == '$IOS_UDID':
      print(d['state'])
      sys.exit(0)
")
  if [[ "$STATE" != "Booted" ]]; then
    log "Booting iOS simulator..."
    xcrun simctl boot "$IOS_UDID"
    sleep 5
  else
    log "iOS simulator already booted."
  fi
  open -a Simulator 2>/dev/null || true
fi

# ---------------------------------------------------------------------------
# Boot Android emulator
# ---------------------------------------------------------------------------
log "Checking for Android emulator: $ANDROID_AVD"
ANDROID_RUNNING=$(adb devices 2>/dev/null | grep "emulator" | grep "device$" | head -1 || true)
if [[ -n "$ANDROID_RUNNING" ]]; then
  log "Android emulator already running."
  SKIP_ANDROID=0
else
  log "Launching Android emulator $ANDROID_AVD (background)..."
  nohup flutter emulators --launch "$ANDROID_AVD" >/dev/null 2>&1 &
  log "Waiting 30 s for emulator to boot..."
  sleep 30
  ANDROID_RUNNING=$(adb devices 2>/dev/null | grep "emulator" | grep "device$" | head -1 || true)
  if [[ -z "$ANDROID_RUNNING" ]]; then
    log "WARNING: Android emulator did not start — skipping Android screenshots."
    SKIP_ANDROID=1
  else
    SKIP_ANDROID=0
    log "Android emulator online."
  fi
fi

# ---------------------------------------------------------------------------
# Pages / routes to capture
# The app uses go_router with named routes. Each entry is:
#   <slug> : <description>
# We capture the currently visible screen after launching into each route.
# ---------------------------------------------------------------------------
declare -A ROUTES
ROUTES=(
  ["00_splash"]="Splash / launch"
  ["01_sign_in"]="Sign-in page"
  ["02_sign_up"]="Sign-up page"
  ["03_dashboard"]="Home / dashboard"
  ["04_invoices_list"]="Invoices list"
  ["05_invoice_detail"]="Invoice detail (requires test data)"
  ["06_customers_list"]="Customers list"
  ["07_create_customer"]="Create customer form"
  ["08_expenses_list"]="Expenses list"
  ["09_create_expense"]="Create expense form"
  ["10_ai_chat"]="AI Accountant chat"
  ["11_profile"]="Profile / settings"
  ["12_notifications"]="Notifications inbox"
)

LOCALES=("en" "ar")
THEMES=("light" "dark")

# ---------------------------------------------------------------------------
# Main capture loop — iOS
# ---------------------------------------------------------------------------
if [[ "$SKIP_IOS" -eq 0 ]]; then
  for locale in "${LOCALES[@]}"; do
    for theme in "${THEMES[@]}"; do
      OUT_DIR="$BASELINE_DIR/ios/${locale}_${theme}"
      mkdir -p "$OUT_DIR"
      log "=== iOS | $locale | $theme ==="

      # Set appearance
      set_ios_appearance "$IOS_UDID" "$theme"

      # Launch the app in the correct locale.
      # NOTE: We install the debug build so the simulator can run it.
      # Use --dart-define-from-file for config; --dart-define for locale override.
      log "  Launching app (locale=$locale)..."
      flutter run \
        --device-id "$IOS_UDID" \
        --dart-define-from-file="$DART_DEFINES" \
        --dart-define="FORCE_LOCALE=$locale" \
        --no-pub \
        --no-sound-null-safety \
        2>&1 &
      FLUTTER_PID=$!
      sleep 15  # wait for app to be visible

      # Capture each page.
      # For pages beyond the launch screen, this harness captures the app
      # in its initial authenticated or unauthenticated state.
      # Full per-route navigation requires integration_test (see §b).
      for slug in $(echo "${!ROUTES[@]}" | tr ' ' '\n' | sort); do
        OUTFILE="$OUT_DIR/${slug}.png"
        ios_screenshot "$IOS_UDID" "$OUTFILE"
        log "  Captured: $OUTFILE"
        # Note: this baseline captures the *current* visible screen.
        # Per-route screenshots require the integration test harness.
        break  # Remove this break once per-route navigation is wired up
      done

      # Terminate the Flutter process
      kill $FLUTTER_PID 2>/dev/null || true
      sleep 3
    done
  done
fi

# ---------------------------------------------------------------------------
# Main capture loop — Android
# ---------------------------------------------------------------------------
if [[ "$SKIP_ANDROID" -eq 0 ]]; then
  for locale in "${LOCALES[@]}"; do
    for theme in "${THEMES[@]}"; do
      OUT_DIR="$BASELINE_DIR/android/${locale}_${theme}"
      mkdir -p "$OUT_DIR"
      log "=== Android | $locale | $theme ==="

      set_android_appearance "$theme"

      log "  Launching app (locale=$locale)..."
      flutter run \
        --device-id "$(adb devices | grep "emulator" | grep "device$" | awk '{print $1}' | head -1)" \
        --dart-define-from-file="$DART_DEFINES" \
        --dart-define="FORCE_LOCALE=$locale" \
        --no-pub \
        2>&1 &
      FLUTTER_PID=$!
      sleep 15

      for slug in $(echo "${!ROUTES[@]}" | tr ' ' '\n' | sort); do
        OUTFILE="$OUT_DIR/${slug}.png"
        android_screenshot "$OUTFILE"
        log "  Captured: $OUTFILE"
        break  # Remove once per-route navigation is wired up
      done

      kill $FLUTTER_PID 2>/dev/null || true
      sleep 3
    done
  done
fi

log "Done. Baseline screenshots written to: $BASELINE_DIR"
log ""
log "NEXT STEPS:"
log "  1. Review baseline/*.png for visual regressions."
log "  2. Wire per-route navigation using the integration_test harness"
log "     (integration_test/app_e2e_test.dart) to capture each page."
log "  3. Re-run after UX/architect work merges to get before/after diff."

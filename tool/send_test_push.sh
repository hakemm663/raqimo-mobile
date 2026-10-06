#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# send_test_push.sh — fire a test push at the currently booted iOS simulator
#
# Requirements:
#   - Xcode Command Line Tools (xcrun simctl)
#   - The Raqimo app installed on the booted simulator
#   - The simulator must be iOS 16+ (APNs sim push requires iOS 16+)
#
# Usage:
#   chmod +x tool/send_test_push.sh
#   ./tool/send_test_push.sh
#
# To send to a specific simulator (not the booted one) pass its UDID:
#   ./tool/send_test_push.sh <simulator-udid>
#
# The notification taps through to /invoice/test-invoice-001 via go_router
# (PushService.routeForPayload reads 'invoice_id' from the data payload).
# ---------------------------------------------------------------------------

set -euo pipefail

BUNDLE_ID="com.raqimo.app"
PAYLOAD="$(dirname "$0")/raqimo_test_push.apns"
DEVICE="${1:-booted}"

if ! command -v xcrun &>/dev/null; then
  echo "Error: xcrun not found. Install Xcode Command Line Tools." >&2
  exit 1
fi

if [ ! -f "$PAYLOAD" ]; then
  echo "Error: payload file not found at $PAYLOAD" >&2
  exit 1
fi

echo "Sending test push to simulator ($DEVICE) for bundle: $BUNDLE_ID"
xcrun simctl push "$DEVICE" "$BUNDLE_ID" "$PAYLOAD"
echo "Done. Check the simulator notification tray — tap it to test deep-link routing to /invoice/test-invoice-001."

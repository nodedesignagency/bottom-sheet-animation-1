#!/usr/bin/env bash
# Build Otto and open it in the iOS Simulator, without opening Xcode.
#
#   ./scripts/run.sh                     # the booted iPhone simulator, or the newest one
#   ./scripts/run.sh "iPhone 17 Pro"     # a simulator by name
#   OTTO_DEMO=always ./scripts/run.sh    # plays by itself, for recording: once or always
#   OTTO_STATE=always ./scripts/run.sh   # held still: sheet, once, always, turning, paidOnce, paidAlways, trip, tripPaid
#
# Needs Xcode 26 or later.
set -euo pipefail
cd "$(dirname "$0")/.."
NAME="${1:-}"
DERIVED=".build/xcode"
APP="$DERIVED/Build/Products/Debug-iphonesimulator/Otto.app"
UUID='[0-9A-F]{8}-([0-9A-F]{4}-){3}[0-9A-F]{12}'
if [ -n "$NAME" ]; then
  UDID=$(xcrun simctl list devices available | grep -F "    $NAME (" | grep -Eo "$UUID" | head -1 || true)
  [ -n "$UDID" ] || { echo "No simulator called \"$NAME\". Available:"; xcrun simctl list devices available | grep -E '^ +iPhone'; exit 1; }
else
  UDID=$(xcrun simctl list devices booted | grep -E '^ +iPhone' | grep -Eo "$UUID" | head -1 || true)
  [ -n "$UDID" ] || UDID=$(xcrun simctl list devices available | grep -E '^ +iPhone' | grep -Eo "$UUID" | tail -1 || true)
  [ -n "$UDID" ] || { echo "No iPhone simulator found. Add one in Xcode > Settings > Components."; exit 1; }
fi
echo "Building Otto…"
mkdir -p "$DERIVED"
LOG="$DERIVED/build.log"
if ! xcodebuild -project Otto.xcodeproj -scheme Otto -configuration Debug -destination "id=$UDID" \
  -derivedDataPath "$DERIVED" -quiet build >"$LOG" 2>&1; then
  grep -E "error:" "$LOG" | sort -u || tail -40 "$LOG"
  echo "Build failed. Full log: $LOG"
  exit 1
fi
xcrun simctl boot "$UDID" 2>/dev/null || true
open -a Simulator --args -CurrentDeviceUDID "$UDID"
xcrun simctl bootstatus "$UDID" >/dev/null
xcrun simctl install "$UDID" "$APP"
xcrun simctl launch --terminate-running-process "$UDID" app.otto.keysheet ${OTTO_DEMO:+-OttoDemo "$OTTO_DEMO"} ${OTTO_STATE:+-OttoState "$OTTO_STATE"} >/dev/null
echo "Running."

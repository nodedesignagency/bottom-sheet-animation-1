#!/usr/bin/env bash
# Build Otto, then photograph every held state and record both demos, into shots/. Runs on GitHub's Macs.
set -euo pipefail
cd "$(dirname "$0")/.."
OUT="${1:-shots}"; mkdir -p "$OUT"
ID=app.otto.keysheet
UDID=$(xcrun simctl list devices available | grep -E '^ +iPhone 17 Pro \(' | grep -Eo '[0-9A-F]{8}-([0-9A-F]{4}-){3}[0-9A-F]{12}' | tail -1)
xcodebuild -project Otto.xcodeproj -scheme Otto -configuration Release -destination "id=$UDID" -derivedDataPath .build/xcode -quiet build
xcrun simctl boot "$UDID" || true
xcrun simctl bootstatus "$UDID" >/dev/null
xcrun simctl status_bar "$UDID" override --time 9:41 --batteryState charged --batteryLevel 100 --wifiBars 3 --cellularBars 4
xcrun simctl install "$UDID" .build/xcode/Build/Products/Release-iphonesimulator/Otto.app
xcrun simctl launch "$UDID" $ID -OttoState trip >/dev/null; sleep 12
for s in trip sheet once always turning paidOnce paidAlways tripPaid; do
  xcrun simctl launch --terminate-running-process "$UDID" $ID -OttoState $s >/dev/null
  sleep 5
  xcrun simctl io "$UDID" screenshot "$OUT/$s.png"
done
for g in always once; do
  xcrun simctl terminate "$UDID" $ID || true
  xcrun simctl io "$UDID" recordVideo --codec h264 --force "$OUT/demo-$g.mp4" & REC=$!
  sleep 3
  xcrun simctl launch "$UDID" $ID -OttoDemo $g >/dev/null
  sleep 14
  kill -INT $REC; wait $REC || true
done

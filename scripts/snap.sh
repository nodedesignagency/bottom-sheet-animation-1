#!/usr/bin/env bash
# Build Otto, then photograph every held state and record both demos, into shots/. Runs on GitHub's Macs.
#   ./scripts/snap.sh shots          # both; stills or demos as a second word for one
set -euo pipefail
# Its own process group for the recorder, or it never hears the interrupt that ends the video.
set -m
cd "$(dirname "$0")/.."
OUT="${1:-shots}"; PART="${2:-all}"; mkdir -p "$OUT"
ID=app.otto.keysheet
UDID=$(xcrun simctl list devices available | grep -E '^ +iPhone 1[67] Pro \(' | grep -Eo '[0-9A-F]{8}-([0-9A-F]{4}-){3}[0-9A-F]{12}' | tail -1)
# A black screen: is the app gone, or stuck, and where.
why() {
  echo "$1 is black"
  local pid; pid=$(pgrep -x Otto || true)
  if [ -n "$pid" ]; then sample "$pid" 1 -file "$OUT/$1.sample.txt" >/dev/null || true; else echo "$1: the app is gone"; fi
  cp ~/Library/Logs/DiagnosticReports/Otto*.ips "$OUT/" 2>/dev/null || true
}
echo "$(date +%T) build"
xcodebuild -project Otto.xcodeproj -scheme Otto -configuration Release -destination "id=$UDID" -derivedDataPath .build/xcode -quiet build
echo "$(date +%T) boot"
xcrun simctl boot "$UDID" || true
xcrun simctl bootstatus "$UDID" >/dev/null
xcrun simctl status_bar "$UDID" override --time 9:41 --batteryState charged --batteryLevel 100 --wifiBars 3 --cellularBars 4
xcrun simctl install "$UDID" .build/xcode/Build/Products/Release-iphonesimulator/Otto.app
echo "$(date +%T) shoot"
# The first launch after a boot is slow; let it go by.
xcrun simctl launch "$UDID" $ID -OttoState trip >/dev/null; sleep 6
if [ "$PART" != demos ]; then
  for s in always trip sheet once turning paidAlways paidOnce tripPaid; do
    xcrun simctl launch --terminate-running-process "$UDID" $ID -OttoState $s >/dev/null
    sleep 2.5
    xcrun simctl io "$UDID" screenshot "$OUT/$s.png"
    if [ "$(stat -f %z "$OUT/$s.png")" -lt 120000 ]; then why "$s"; fi
  done
fi
if [ "$PART" != stills ]; then
  for g in always once; do
    xcrun simctl terminate "$UDID" $ID || true
    xcrun simctl io "$UDID" recordVideo --codec h264 --force "$OUT/demo-$g.mp4" & REC=$!
    sleep 2
    xcrun simctl launch "$UDID" $ID -OttoDemo $g >/dev/null
    sleep 4
    xcrun simctl io "$UDID" screenshot "$OUT/demo-$g-start.png"
    if [ "$(stat -f %z "$OUT/demo-$g-start.png")" -lt 120000 ]; then why "demo-$g"; fi
    sleep 9
    kill -INT $REC
    for _ in 1 2 3 4 5 6 7 8 9 10; do kill -0 $REC 2>/dev/null || break; sleep 1; done
    kill -9 $REC 2>/dev/null || true
  done
fi

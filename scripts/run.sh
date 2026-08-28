#!/usr/bin/env bash
# Regenerate, build, install, and launch FIONA on the simulator.
set -euo pipefail

DEVICE="${FIONA_DEVICE:-iPhone 17 Pro}"
cd "$(dirname "$0")/.."

command -v xcodegen >/dev/null || { echo "xcodegen missing: brew install xcodegen"; exit 1; }

echo "==> Generating project"
xcodegen generate

echo "==> Building"
xcodebuild -project FIONA.xcodeproj -scheme FIONA -sdk iphonesimulator \
  -destination "platform=iOS Simulator,name=$DEVICE" \
  -derivedDataPath build build -quiet

echo "==> Booting $DEVICE"
UDID=$(xcrun simctl list devices available | grep -m1 "$DEVICE (" | sed -E 's/.*\(([0-9A-F-]{36})\).*/\1/')
[ -n "$UDID" ] || { echo "Simulator '$DEVICE' not found"; exit 1; }
xcrun simctl boot "$UDID" 2>/dev/null || true
xcrun simctl bootstatus "$UDID" -b >/dev/null

echo "==> Installing and launching"
xcrun simctl install "$UDID" build/Build/Products/Debug-iphonesimulator/FIONA.app
xcrun simctl terminate "$UDID" com.fiona.app 2>/dev/null || true
xcrun simctl launch "$UDID" com.fiona.app "$@"
open -a Simulator

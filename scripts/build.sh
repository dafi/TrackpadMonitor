#!/bin/bash
# Build the Release version, install it in /Applications and launch it
set -euo pipefail

NAME=TrackpadMonitor
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DEST="/Applications/$NAME.app"
BUILD_DIR="$(mktemp -d)"
trap 'rm -rf "$BUILD_DIR"' EXIT

xcodebuild -project "$ROOT/$NAME.xcodeproj" -scheme "$NAME" \
    -configuration Release -derivedDataPath "$BUILD_DIR" build

# Quit the running copy, if any, before replacing it
pkill -x "$NAME" || true
sleep 1

rm -rf "$DEST"
ditto "$BUILD_DIR/Build/Products/Release/$NAME.app" "$DEST"
open "$DEST"
echo "Installed in $DEST"

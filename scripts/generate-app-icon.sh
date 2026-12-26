#!/bin/bash
# Generate every macOS app-icon PNG from the canonical SVG source.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SOURCE="$ROOT/Design/AppIcon.svg"
DEST="$ROOT/TrackpadMonitor/Assets.xcassets/AppIcon.appiconset"

command -v rsvg-convert >/dev/null 2>&1 || {
    echo "Error: rsvg-convert is required. Install librsvg with: brew install librsvg" >&2
    exit 1
}

render() {
    local size="$1"
    local filename="$2"
    rsvg-convert -w "$size" -h "$size" "$SOURCE" -o "$DEST/$filename"
}

render 16  AppIcon-16.png
render 32  AppIcon-16@2x.png
render 32  AppIcon-32.png
render 64  AppIcon-32@2x.png
render 128 AppIcon-128.png
render 256 AppIcon-128@2x.png
render 256 AppIcon-256.png
render 512 AppIcon-256@2x.png
render 512 AppIcon-512.png
render 1024 AppIcon-512@2x.png

echo "Generated macOS app-icon PNGs from $SOURCE"

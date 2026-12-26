#!/bin/bash
# Create the local xcconfig files from the templates
# Safe to run multiple times, existing .local files are never overwritten
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"

copy_if_missing() {
    if [ -e "$2" ]; then
        echo "Skipped (already exists): $2"
    else
        cp "$1" "$2"
        echo "Created: $2"
    fi
}

copy_if_missing "$ROOT/Signing-Template.xcconfig" "$ROOT/Signing.local.xcconfig"
copy_if_missing "$ROOT/Versions-Template.xcconfig" "$ROOT/Versions.local.xcconfig"

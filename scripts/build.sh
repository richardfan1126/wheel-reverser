#!/bin/bash
# Builds and signs "build/Wheel Reverser.app".
set -euo pipefail
cd "$(dirname "$0")/.."

identity="Wheel Reverser Local Signing"
app="build/Wheel Reverser.app"

if ! security find-identity -p codesigning | grep -qF "\"$identity\""; then
    echo "No signing certificate found. Run scripts/create-signing-cert.sh first." >&2
    exit 1
fi

rm -rf "$app"
mkdir -p "$app/Contents/MacOS"
cp Resources/Info.plist "$app/Contents/Info.plist"
swiftc -O -swift-version 6 -target "$(uname -m)-apple-macos13.0" \
    Sources/*.swift -o "$app/Contents/MacOS/WheelReverser"
codesign --force --sign "$identity" "$app"
codesign --verify --strict "$app"
echo "Built $app"

#!/bin/bash
# Compiles and runs the reversal tests. No events are posted.
set -euo pipefail
cd "$(dirname "$0")/.."

mkdir -p build
swiftc -swift-version 6 -target "$(uname -m)-apple-macos13.0" \
    Sources/ScrollReversal.swift Tests/main.swift -o build/reversal-tests
build/reversal-tests

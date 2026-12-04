#!/usr/bin/env bash
set -euo pipefail

# Verify that the current host can run Apple's iOS Simulator tooling.
os_name="$(uname -s)"
if [[ "$os_name" != "Darwin" ]]; then
  echo "ERROR: iOS Simulator requires macOS (Darwin); current OS is '$os_name'." >&2
  exit 1
fi

if ! command -v xcodebuild >/dev/null 2>&1; then
  echo "ERROR: 'xcodebuild' not found. Install Xcode and select it with 'sudo xcode-select -s /Applications/Xcode.app/Contents/Developer'." >&2
  exit 1
fi

if ! command -v xcrun >/dev/null 2>&1 || ! xcrun simctl help >/dev/null 2>&1; then
  echo "ERROR: 'xcrun simctl' is unavailable. Open Xcode once to finish installing components." >&2
  exit 1
fi

if ! command -v python3 >/dev/null 2>&1; then
  echo "ERROR: 'python3' is required to parse simctl device lists." >&2
  exit 1
fi

echo "OS: $os_name"
xcodebuild -version

iphone_count="$(
  xcrun simctl list devices available -j | python3 -c '
import json, sys
data = json.load(sys.stdin)
count = sum(
    1
    for devices in data.get("devices", {}).values()
    for d in devices
    if d.get("isAvailable") and "iPhone" in d.get("name", "")
)
print(count)
'
)"

if [[ "$iphone_count" -eq 0 ]]; then
  echo "ERROR: No available iPhone simulator devices found. Download an iOS Simulator runtime in Xcode -> Settings -> Platforms." >&2
  exit 1
fi

echo "Available iPhone simulators: $iphone_count"

#!/usr/bin/env bash
set -euo pipefail

# Boot a requested iPhone simulator (or the newest available iPhone) and print its UDID.
# Usage: boot_iphone.sh [device-name]

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  echo "Usage: $(basename "$0") [device-name]"
  echo "Selects an available iPhone simulator, boots it, waits for boot completion, and prints its UDID."
  exit 0
fi

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "ERROR: iOS Simulator requires macOS (Darwin)." >&2
  exit 1
fi

requested_name="${1:-}"

udid="$(
  xcrun simctl list devices available -j | python3 -c '
import json, re, sys

requested = sys.argv[1] if len(sys.argv) > 1 else ""
data = json.load(sys.stdin)

def runtime_version(runtime_id: str) -> tuple[int, ...]:
    # Example: com.apple.CoreSimulator.SimRuntime.iOS-18-2 -> (18, 2)
    m = re.search(r"iOS-(\d+(?:-\d+)*)$", runtime_id)
    if not m:
        return (0,)
    return tuple(int(part) for part in m.group(1).split("-"))

candidates = []
for runtime_id, devices in data.get("devices", {}).items():
    if "iOS-" not in runtime_id:
        continue
    ver = runtime_version(runtime_id)
    for d in devices:
        if not d.get("isAvailable", False):
            continue
        name = d.get("name", "")
        if "iPhone" not in name:
            continue
        if requested and name.lower() != requested.lower():
            continue
        candidates.append((
            1 if d.get("state") == "Booted" else 0,
            ver,
            name,
            d["udid"],
        ))

if not candidates:
    if requested:
        sys.stderr.write(f"ERROR: No available iPhone simulator named {requested!r}.\n")
    else:
        sys.stderr.write("ERROR: No available iPhone simulators found.\n")
    sys.exit(1)

candidates.sort(reverse=True)
print(candidates[0][3])
' "$requested_name"
)"

state="$(
  xcrun simctl list devices -j | python3 -c '
import json, sys
target = sys.argv[1]
data = json.load(sys.stdin)
for devices in data.get("devices", {}).values():
    for d in devices:
        if d.get("udid") == target:
            print(d.get("state", ""))
            sys.exit(0)
' "$udid"
)"

if [[ "$state" != "Booted" ]]; then
  xcrun simctl boot "$udid"
fi

xcrun simctl bootstatus "$udid" -b
open -a Simulator >/dev/null 2>&1 || true

echo "$udid"

#!/usr/bin/env bash
# Connect adb and stream the waydroid screen into a scrcpy window.
# Usage: ./scripts/firefox.sh   (opens scrcpy; Firefox is launched by ./scripts/launch-firefox.sh)
set -euo pipefail

ADB="${ADB:-$HOME/Android/Sdk/platform-tools/adb}"
CONTAINER_IP="${CONTAINER_IP:-192.168.240.112}"

if [[ ! -x "$ADB" ]]; then
  echo "adb not found at $ADB (set ADB=/path/to/adb)" >&2
  exit 1
fi

"$ADB" connect "$CONTAINER_IP:5555" || true
sleep 1
exec scrcpy --serial "$CONTAINER_IP:5555" --no-audio \
  --window-title "Waydroid Firefox (Jira)" --max-size 1600
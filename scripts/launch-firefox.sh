#!/usr/bin/env bash
# Install + launch Firefox for Android (Fenix) inside waydroid.
# Usage: ./scripts/launch-firefox.sh [--url URL]
set -euo pipefail

ADB="${ADB:-$HOME/Android/Sdk/platform-tools/adb}"
CONTAINER_IP="${CONTAINER_IP:-192.168.240.112}"
PKG="org.mozilla.firefox/.HomeActivity"
URL=""
[[ "${1:-}" == "--url" ]] && URL="${2:-}"

"$ADB" connect "$CONTAINER_IP:5555" >/dev/null || true

if ! "$ADB" shell pm list packages 2>/dev/null | grep -q org.mozilla.firefox; then
  echo "Firefox not installed in container."
  APK="${APK:-/tmp/firefox-x86_64.apk}"
  if [[ ! -f "$APK" ]]; then
    echo "Downloading Firefox 133 x86_64 APK..."
    curl -L -o "$APK" \
      "https://ftp.mozilla.org/pub/firefox/releases/133.0/candidate/apk/firefox-133.0.multi-android.apk"
  fi
  "$ADB" install -r -g "$APK"
fi

if [[ -n "$URL" ]]; then
  "$ADB" shell am start -a android.intent.action.VIEW -d "$URL" -n "$PKG"
else
  "$ADB" shell monkey -p org.mozilla.firefox -c android.intent.category.LAUNCHER 1 >/dev/null
fi
echo "Firefox launched${URL:+: $URL}"
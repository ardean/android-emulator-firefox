#!/usr/bin/env bash
# Install + launch Firefox for Android in the AVD emulator.
# Usage: ./scripts/launch-firefox.sh [--url URL]
set -euo pipefail

ADB="${ADB:-$HOME/Android/Sdk/platform-tools/adb}"
SERIAL="${SERIAL:-emulator-5554}"
PKG="org.mozilla.firefox"
URL=""
[[ "${1:-}" == "--url" ]] && URL="${2:-}"

"$ADB" -s "$SERIAL" wait-for-device

if ! "$ADB" -s "$SERIAL" shell pm list packages 2>/dev/null | grep -q "$PKG"; then
  echo "Firefox not installed."
  APK="${APK:-$HOME/.cache/android-emulator-firefox/firefox-133.apk}"
  if [[ ! -f "$APK" ]]; then
    echo "Downloading Firefox 133 universal APK (x86_64)..."
    mkdir -p "$(dirname "$APK")"
    curl -L -o "$APK" \
      "https://d.apkpure.com/b/APK/org.mozilla.firefox?versionCode=2016060959&nc=arm64-v8a%2Carmeabi%2Carmeabi-v7a%2Cx86_64&sv=21"
  fi
  "$ADB" -s "$SERIAL" install -r -g "$APK"
fi

if [[ -n "$URL" ]]; then
  "$ADB" -s "$SERIAL" shell am start -a android.intent.action.VIEW -d "$URL"
else
  "$ADB" -s "$SERIAL" shell monkey -p "$PKG" -c android.intent.category.LAUNCHER 1 >/dev/null
fi
echo "Firefox launched${URL:+: $URL}"
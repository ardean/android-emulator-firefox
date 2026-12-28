#!/usr/bin/env bash
# One-time setup: Android SDK pieces + a Pixel Table…
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SDK="${ANDROID_SDK_ROOT:-$HOME/Android/Sdk}"
AVD_NAME="${AVD_NAME:-Pixel_Tablet_Jira31}"

SDKMANAGER="$SDK/cmdline-tools/latest/bin/sdkmanager"
AVDMANAGER="$SDK/cmdline-tools/latest/bin/avdmanager"

if [[ ! -x "$SDKMANAGER" || ! -x "$AVDMANAGER" ]]; then
  echo "cmdline-tools not found under $SDK." >&2
  echo "Install Android SDK cmdline-tools first (pacman: android-tools / android-sdk, or download from developer.android.com)." >&2
  exit 1
fi

echo "==> Accepting licenses + installing SDK packages"
yes | "$SDKMANAGER" --sdk_root="$SDK" "platform-tools" "emulator" >/dev/null
# API 31 google_apis (NOT playstore): userdebug build, so `adb root` works
# and we can bake the Pixel Tablet identity into /system/build.prop.
yes | "$SDKMANAGER" --sdk_root="$SDK" "system-images;android-31;google_apis;x86_64" >/dev/null

if [[ ! -d "$HOME/.android/avd/$AVD_NAME.avd" ]]; then
  echo "==> Creating AVD $AVD_NAME (Pixel Tablet hardware profile, 3 GB RAM)"
  # Pixel Tablet = 2560x1600 @ 320dpi, tangorpro. 3 GB RAM keeps the guest
  # inside a comfortable footprint on a 32 GB host that also runs local LLMs.
  echo no | "$AVDMANAGER" create avd \
    --name "$AVD_NAME" \
    --package "system-images;android-31;google_apis;x86_64" \
    --device "pixel_tablet" \
    --tag google_apis \
    --abi x86_64 \
    --force >/dev/null
  # Pin RAM explicitly (device profile default can vary)
  sed -i 's/^hw.ramSize=.*/hw.ramSize=3072M/' "$HOME/.android/avd/$AVD_NAME.avd/config.ini"
  grep -q '^hw.ramSize' "$HOME/.android/avd/$AVD_NAME.avd/config.ini" || \
    echo 'hw.ramSize=3072M' >> "$HOME/.android/avd/$AVD_NAME.avd/config.ini"
else
  echo "==> AVD $AVD_NAME already exists, skipping creation"
fi

echo
echo "Done. Start with: ./scripts/start-emulator.sh"
echo "Then:              ./scripts/launch-firefox.sh [--url URL]"
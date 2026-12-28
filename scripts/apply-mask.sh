#!/usr/bin/env bash
# Bake the Pixel Tablet identity into the running AVD's /system/build.prop
# (scratch overlay). Idempotent — safe to re-run after wipes.
# Usage: ./scripts/apply-mask.sh   (emulator must be booted)
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MASK="$SCRIPT_DIR/../mask-append.prop"
ADB="${ADB:-$HOME/Android/Sdk/platform-tools/adb}"
SERIAL="${SERIAL:-emulator-5554}"

if [[ ! -f "$MASK" ]]; then
  echo "mask file not found: $MASK" >&2
  exit 1
fi

"$ADB" -s "$SERIAL" wait-for-device
"$ADB" -s "$SERIAL" shell 'while [ "$(getprop sys.boot_completed)" != "1" ]; do sleep 3; done'

echo "==> adb root (needs userdebug image)"
"$ADB" -s "$SERIAL" root || true
sleep 3
"$ADB" -s "$SERIAL" wait-for-device

echo "==> remount /system writable (scratch overlay)"
"$ADB" -s "$SERIAL" remount || true
sleep 2
# First remount only sets up the overlay; verify / is actually writable and
# re-run if not (observed: first invocation sometimes leaves / ro).
if ! "$ADB" -s "$SERIAL" shell 'touch /system/.wtest 2>/dev/null && rm /system/.wtest'; then
  "$ADB" -s "$SERIAL" remount || true
  sleep 2
  "$ADB" -s "$SERIAL" shell 'touch /system/.wtest && rm /system/.wtest' \
    || { echo "still read-only — reboot the emulator and re-run" >&2; exit 1; }
fi

echo "==> Applying identity props to /system/build.prop"
"$ADB" -s "$SERIAL" push "$MASK" /data/local/tmp/mask-append.prop >/dev/null
"$ADB" -s "$SERIAL" shell '
  while IFS= read -r line; do
    k="${line%%=*}"; v="${line#*=}"
    sed -i "\|^$k=|d" /system/build.prop
    echo "$line" >> /system/build.prop
  done < /data/local/tmp/mask-append.prop
  echo DONE'

echo "==> Rebooting to activate"
"$ADB" -s "$SERIAL" reboot
"$ADB" -s "$SERIAL" wait-for-device
"$ADB" -s "$SERIAL" shell 'while [ "$(getprop sys.boot_completed)" != "1" ]; do sleep 3; done'

echo "==> Verify:"
"$ADB" -s "$SERIAL" shell 'getprop ro.product.model; getprop ro.product.name; getprop ro.build.fingerprint'
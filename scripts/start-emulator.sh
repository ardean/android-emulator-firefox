#!/usr/bin/env bash
# Boot the Pixel Table…s AVD with the identity mask applied.
# Usage: ./scripts/start-emulator.sh
#
# The emulator window is the display — no scrcpy needed.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROPS="$SCRIPT_DIR/../emulator-props.prop"
AVD_NAME="${AVD_NAME:-Pixel_Tablet_Jira31}"
EMULATOR="${EMULATOR:-$HOME/Android/Sdk/emulator/emulator}"

if [[ ! -x "$EMULATOR" ]]; then
  echo "emulator not found at $EMULATOR — run ./install-emulator.sh" >&2
  exit 1
fi

# Identity props. NOTE: emulator 37.x rejects ro.* via -prop
# ("only qemu.* properties are supported") — they are baked into
# /system/build.prop by scripts/apply-mask.sh instead. We still pass them
# because harmless (ignored) and keeps the file as the single source of truth.
args=()
while IFS= read -r line; do
  case "$line" in \#*|"") continue ;; esac
  k="${line%%=*}"; v="${line#*=}"
  # Never force user-build values: ro.build.type=user makes adbd refuse
  # root, which breaks scripts/apply-mask.sh (needs the writable system).
  case "$k" in
    ro.build.type|ro.build.tags|ro.build.description) continue ;;
  esac
  args+=(-prop "$k=$v")
done < "$PROPS"

# -gpu swiftshader (NOT swiftshader_indirect): the indirect transport loses
# its GL context on hybrid-GPU hosts ("context was preempted" in the log) and
# surfaceflinger + systemui spin at 100% CPU until the UI freezes.
# -writable-system: needed for the mask bake (scratch overlay).
exec setsid "$EMULATOR" -avd "$AVD_NAME" "${args[@]}" \
  -writable-system -no-snapshot-save -no-boot-anim \
  -gpu swiftshader -no-audio -no-metrics
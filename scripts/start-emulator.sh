#!/usr/bin/env bash
# Boot the Pixel Table…s AVD with the identity mask applied.
# Usage: ./scripts/start-emulator.sh
#
# The emulator window is the display — no scrcpy needed.
set -euo pipefail

AVD_NAME="${AVD_NAME:-Pixel_Tablet_Jira31}"
EMULATOR="${EMULATOR:-$HOME/Android/Sdk/emulator/emulator}"

if [[ ! -x "$EMULATOR" ]]; then
  echo "emulator not found at $EMULATOR — run ./install-emulator.sh" >&2
  exit 1
fi

# Identity props: emulator 37.x ignores ro.* passed via -prop ("only
# qemu.* properties are supported"), so the mask lives in
# $PROPS and is baked into /system/build.prop by scripts/apply-mask.sh.
# No -prop args are passed at launch (they were always ignored).

# -gpu swiftshader (NOT swiftshader_indirect): the indirect transport loses
# its GL context on hybrid-GPU hosts ("context was preempted" in the log) and
# surfaceflinger + systemui spin at 100% CPU until the UI freezes.
# -writable-system: needed for the mask bake (scratch overlay).
exec setsid "$EMULATOR" -avd "$AVD_NAME" "${args[@]}" \
  -writable-system -no-snapshot-save -no-boot-anim \
  -gpu swiftshader -no-audio -no-metrics
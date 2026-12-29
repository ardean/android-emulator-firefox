# Emulator setup (archived)

Part of [android-firefox](../README.md).

Run Firefox for Android in an Android emulator disguised as a real Google
Pixel Tablet — for logging into services (Jira) whose Entra Conditional
Access policy blocks the desktop browser.

The AVD runs the API 31 `google_apis` x86_64 image (**userdebug**, so
`adb root` works) with a Pixel Tablet identity baked into
`/system/build.prop`. Verified working 2026-12-28: Firefox 133 logs into
Jira via Microsoft SSO.

## What this reproduces

- AVD `Pixel_Tablet_Jira31`: Pixel Tablet hardware profile (2560x1600 @
  320dpi), 3 GB RAM, `-gpu swiftshader`
- Pixel Tablet identity mask (`mask-append.prop`) baked into
  `/system/build.prop` on the scratch overlay: model/name/device =
  tangorpro, fingerprint `google/tangorpro/…:13/TP1A.240905.010/…`,
  build id + patch level 2024-09-05
- Firefox for Android 133 (universal APK, x86_64) install + launch helper

## Usage

```sh
# one-time (needs Android SDK cmdline-tools under ~/Android/Sdk)
./install-emulator.sh

# each session
./start-emulator.sh          # emulator window is the display
./apply-mask.sh              # once per fresh userdata wipe
./launch-firefox.sh --url https://id.atlassian.com/login
```

## Gotchas (learned the hard way)

- **`-gpu swiftshader`, NOT `swiftshader_indirect`.** The indirect GL
  transport loses its context on hybrid-GPU hosts (`context was preempted`
  in the emulator log) and `surfaceflinger` + `systemui` then spin at 100%
  CPU inside the guest until the whole UI freezes. Guest reboots don't fix
  it — the broken context lives in the qemu process; kill it and relaunch.
- **Emulator 37.x ignores `ro.*` passed via `-prop`** ("only `qemu.*`
  properties are supported"). The mask must be baked into
  `/system/build.prop` (see `apply-mask.sh` here), which needs
  `-writable-system` and the userdebug image.
- **Don't mask `ro.build.type`/`ro.build.tags` to user values** on the
  emulator image: `adbd` refuses root (breaks the bake), and user-build
  props can black-screen surfaceflinger via init's cgroup check.
- **If the guest hangs on boot** (adb offline, qemu pegged): delete
  `~/.android/avd/Pixel_Tablet_Jira31.avd/*.qcow2` and relaunch — stale
  scratch overlays corrupt boot. This also wipes userdata (re-run
  `apply-mask.sh` + reinstall Firefox afterwards).
- **`ro.kernel.qemu=1` / `ro.boot.qemu=1` still leak.** `ro.boot.qemu` is
  injected via bootconfig by the emulator binary itself (no flag to
  disable); `ro.kernel.qemu` can be removed by editing
  `/vendor/etc/init/hw/init.ranchu.rc` in the guest, but it costs an image
  edit per userdata wipe. Entra CA doesn't check them for browser logins.
- Remaining tells vs a real Pixel Tablet: Android 12/SDK 31 (image),
  x86_64 abilist, `userdebug`/`dev-keys`, `ro.hardware=ranchu`. Good
  enough for UA / client-hints / build-prop based Conditional Access; not
  for Play Integrity hardware attestation.

## History

Originally a Waydroid-based setup (2026-12). Waydroid was uninstalled and
the repo reworked around the stock Android emulator, which is more
stable and needs no container privileges.
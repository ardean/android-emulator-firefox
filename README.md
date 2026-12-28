# waydroid-firefox-setup

Reproduces the Waydroid + Android Firefox setup used on ARPC (CachyOS) to run
Firefox for Android in a container — for logging into services (Jira) whose
Entra Conditional Access policy blocks the desktop browser.

## What this reproduces

- Waydroid 1.6.3 + LineageOS 13 (Android 13) x86_64, MAINLINE vendor image
- binderfs workaround service (CachyOS kernel exposes binder devices that
  waydroid-container doesn't mount itself)
- AMD GPU props (`/var/lib/waydroid/waydroid_base.prop` — mesa/gbm/radeon,
  `/dev/dri/renderD129`)
- UFW fix: forwarded container TCP was blocked → `ufw default allow ROUTED`
- `suspend_action=stop` (container stops instead of freezing on idle)
- scrcpy streaming (waydroid package on CachyOS is CLI-only, no renderer)
- Firefox for Android (Fenix 133 Play APK) install + launch helper
- adb over TCP at `192.168.240.112:5555` (container IP is stable via dnsmasq)

## Usage

```sh
# one-time, as root
sudo ./install.sh

# each session, as desktop user
./scripts/waydroid-start.sh
./scripts/firefox.sh            # opens scrcpy window
./scripts/launch-firefox.sh --url https://id.atlassian.com/login
```

## Known issue

The container crashes roughly every 10–20 min of idleness with:

```
waydroid[...]: Introspect error on :1.13:/ContainerManager:
dbus.exceptions.DBusException ... NoReply
```

then "Stopping container" / "Terminating session". Recovery is:

```sh
./scripts/waydroid-start.sh     # restart session
./scripts/firefox.sh            # reconnect adb + scrcpy
```

Not root-caused; `suspend_action=stop` mitigates but doesn't eliminate it.

## Notes

- `waydroid session start` is sudo-free once `waydroid-binderfs.service`
  mounted `/dev/binderfs/*` with mode 666.
- Device shows up as generic "WayDroid x86_64 Device"; for Entra CA the
  fingerprint matters more than the model. Masking via `[properties]` in
  `/var/lib/waydroid/waydroid.cfg` (`ro.product.model`, etc.) is WIP.
- In-container UI automation via `adb shell input` and
  `adb shell uiautomator dump` works; `javascript:` URLs in the Firefox
  address bar work for DOM injection.
#!/usr/bin/env bash
# Desktop Firefox in its own profile, presenting itself as Firefox for Android
# on a Pixel Tablet. No emulator needed.
# Usage: ./desktop-firefox.sh [--url URL]
set -euo pipefail

PROFILE="${PROFILE:-$HOME/.local/share/android-firefox/desktop-profile}"
FIREFOX="${FIREFOX:-firefox}"
ANDROID_VERSION="${ANDROID_VERSION:-13}"
# Optional: expose the WebDriver BiDi remote agent so jira-working-hours can
# reuse this session (set JIRA_CDP_URL=http://127.0.0.1:28082 there).
DEBUG_PORT="${DEBUG_PORT:-}"
# Pixel Tablet viewport: 2560x1600 @ 320dpi = 1280x800 CSS px
WIDTH="${WIDTH:-1280}"
HEIGHT="${HEIGHT:-800}"
URL=""
[[ "${1:-}" == "--url" ]] && URL="${2:-}"

# Android Firefox always reports its own Gecko version, so match the real one.
VER="$("$FIREFOX" --version | grep -oE '[0-9]+' | head -1)"
UA="Mozilla/5.0 (Android $ANDROID_VERSION; Tablet; rv:$VER.0) Gecko/$VER.0 Firefox/$VER.0"

mkdir -p "$PROFILE"
cat > "$PROFILE/user.js" <<EOF
user_pref("general.useragent.override", "$UA");
user_pref("general.platform.override", "Linux armv81");
user_pref("general.oscpu.override", "Linux armv81");
user_pref("general.appversion.override", "5.0 (Android $ANDROID_VERSION)");
user_pref("dom.w3c_touch_events.enabled", 1);
user_pref("browser.shell.checkDefaultBrowser", false);
user_pref("browser.aboutwelcome.enabled", false);
user_pref("datareporting.policy.firstRunURL", "");
user_pref("browser.startup.homepage_override.mstone", "ignore");
EOF

exec "$FIREFOX" --no-remote --profile "$PROFILE" --width "$WIDTH" --height "$HEIGHT" \
  ${DEBUG_PORT:+--remote-debugging-port="$DEBUG_PORT"} ${URL:+"$URL"}

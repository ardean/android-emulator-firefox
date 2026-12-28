#!/usr/bin/env bash
# Start a waydroid session as the desktop user (no sudo needed once install.sh ran).
# Usage: ./scripts/waydroid-start.sh
set -euo pipefail

if ! systemctl is-active --quiet waydroid-container; then
  echo "waydroid-container not running — run: sudo ./install.sh" >&2
  exit 1
fi

# If already running this just prints "Session is already running."
XDG_RUNTIME_DIR="/run/user/$(id -u)" \
DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$(id -u)/bus" \
  waydroid session start

echo
echo "Session up. Next: ./scripts/firefox.sh"
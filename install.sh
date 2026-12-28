#!/usr/bin/env bash
# Reproduce the Waydroid + Android Firefox setup on CachyOS (AMD GPU).
# Usage: sudo ./install.sh
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
  echo "Run as root: sudo $0" >&2
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "==> Installing packages"
pacman -S --noconfirm --needed waydroid waydroid-image scrcpy adb

echo "==> Installing binderfs service (workaround for missing binder device nodes)"
install -m 644 "$SCRIPT_DIR/systemd/waydroid-binderfs.service" /etc/systemd/system/waydroid-binderfs.service
systemctl daemon-reload
systemctl enable waydroid-binderfs.service
systemctl start waydroid-binderfs.service

echo "==> Enabling container service"
systemctl enable waydroid-container.service
systemctl start waydroid-container.service

echo "==> Kernel + firewall"
# Waydroid NATs container traffic behind the host
sysctl -w net.ipv4.ip_forward=1
grep -q '^net.ipv4.ip_forward=1' /etc/sysctl.d/99-waydroid.conf 2>/dev/null || \
  echo 'net.ipv4.ip_forward=1' > /etc/sysctl.d/99-waydroid.conf

# UFW default-deny blocks forwarded container TCP (SYNs get BLOCKED in journal).
if command -v ufw >/dev/null && ufw status 2>/dev/null | grep -q 'Status: active'; then
  ufw default allow ROUTED
fi

echo "==> Waydroid config tweaks"
CFG=/var/lib/waydroid/waydroid.cfg
sed -i 's/^suspend_action=.*/suspend_action=stop/' "$CFG"

echo
echo "Done. As the desktop user run: ./scripts/waydroid-start.sh"
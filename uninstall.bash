#!/bin/bash
set -euo pipefail

OC_ID="oc-usb-activity-led"
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/scripts/lib.sh"

for u in oc-usb-activity-led.service usb-activity-led.service; do
    $SUDO systemctl disable --now "$u" 2>/dev/null || true
    $SUDO rm -f "$SYSTEMD_DIR/$u"
    $SUDO systemctl reset-failed "$u" 2>/dev/null || true
done
$SUDO rm -f /etc/sudoers.d/oc-usb-activity-led
$SUDO systemctl daemon-reload
echo "oc-usb-activity-led removed."

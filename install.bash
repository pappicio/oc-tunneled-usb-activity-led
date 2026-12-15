#!/bin/bash
set -euo pipefail

OC_ID="oc-usb-activity-led"
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/scripts/lib.sh"

SCRIPT="$PLUGIN_DIR/usb-activity-led.sh"
SUDOERS_FILE="/etc/sudoers.d/oc-usb-activity-led"

[ -f "$SCRIPT" ] || { echo "ERROR: missing $SCRIPT" >&2; exit 1; }
[ -f "$SCRIPT_DIR/bin/usb-activity-led-start.sh" ] || { echo "ERROR: missing startup wrapper" >&2; exit 1; }
if [ ! -d /sys/class/leds/status_led ] && [ "${OC_FORCE:-0}" != 1 ]; then
    echo "ERROR: /sys/class/leds/status_led not found: this board has no such LED (OC_FORCE=1 installs anyway)." >&2
    exit 1
fi
chmod 755 "$SCRIPT" "$SCRIPT_DIR/bin/usb-activity-led-start.sh"

TMP_SUDOERS="$(mktemp)"
printf '%s ALL=(root) NOPASSWD: /bin/bash %s\n' "$OWNER" "$SCRIPT" > "$TMP_SUDOERS"
chmod 0440 "$TMP_SUDOERS"
if ! /usr/sbin/visudo -cf "$TMP_SUDOERS" >/dev/null 2>&1; then
    rm -f "$TMP_SUDOERS"
    echo "ERROR: invalid sudoers rule." >&2
    exit 1
fi
$SUDO install -o root -g root -m 0440 "$TMP_SUDOERS" "$SUDOERS_FILE"
rm -f "$TMP_SUDOERS"

# Remove old standalone units; the plugin manager now owns this process.
for u in oc-usb-activity-led.service usb-activity-led.service; do
    $SUDO systemctl disable --now "$u" 2>/dev/null || true
    $SUDO rm -f "$SYSTEMD_DIR/$u"
    $SUDO systemctl reset-failed "$u" 2>/dev/null || true
done
$SUDO systemctl daemon-reload
echo "OK: legacy USB LED units removed; oc-plugin-manager will run the activity script."

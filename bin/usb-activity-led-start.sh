#!/bin/bash
set -euo pipefail
PLUGIN_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
exec sudo -n /bin/bash "$PLUGIN_DIR/usb-activity-led.sh"

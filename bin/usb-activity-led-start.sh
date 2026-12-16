#!/bin/sh
# oc-plugin runs startup items with sh (dash on the SBC): no bashisms here.
PLUGIN_DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
exec sudo -n /bin/bash "$PLUGIN_DIR/usb-activity-led.sh"

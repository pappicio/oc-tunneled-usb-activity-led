# OpenCreator USB Activity LED

Tunneled only (`"tunneled": true`, `"soc": false`): runs on the SBC that talks to the printer through the USB gadget.

Sets kernel kprobes on `gs_write` / `gs_read_complete` (the gser gadget) and pulses `/sys/class/leds/status_led` for every transfer, so the LED shows the tunnel traffic. Needs root (the service runs as root) and a board with a `status_led`; the installer refuses otherwise (`OC_FORCE=1` overrides).

Install creates `oc-usb-activity-led.service` and disables the legacy `usb-activity-led.service`. Uninstall removes the service.

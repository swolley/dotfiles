#!/bin/bash
# Turns focus-follows-mouse on while the only pointing device is the laptop
# trackpad, and off as soon as an external mouse (USB or Bluetooth) shows up.
#
# It writes focus.local.kdl, which config.kdl includes: niri reloads its config
# when an included file changes, so the switch is immediate. The file is
# ignored by git, like monitor.kdl.
#
# The trackpad also exposes a "Mouse" node with ID_INPUT_MOUSE=1, but on the
# i2c/serio bus: only usb and bluetooth devices count as external.

FILE="${NIRI_FOCUS_FILE:-$HOME/.config/niri/focus.local.kdl}"

external_mice() {
	count=0
	for dev in /sys/class/input/event*; do
		props=$(udevadm info -q property -p "$dev" 2>/dev/null) || continue
		case "$props" in
		*ID_INPUT_MOUSE=1*) ;;
		*) continue ;;
		esac
		case "$props" in
		*ID_INPUT_TOUCHPAD=1*) continue ;;
		*ID_BUS=usb* | *ID_BUS=bluetooth*) count=$((count + 1)) ;;
		esac
	done
	echo "$count"
}

apply() {
	if [ "$(external_mice)" -eq 0 ]; then
		want='input {
    focus-follows-mouse max-scroll-amount="0%"
}'
	else
		want='// External mouse connected: focus changes only on click.'
	fi
	# Rewrite only on change, so niri does not reload for nothing.
	[ "$(cat "$FILE" 2>/dev/null)" = "$want" ] || printf '%s\n' "$want" >"$FILE"
}

apply
# Hotplug of a mouse produces a burst of events: wait for it to settle.
udevadm monitor --udev --subsystem-match=input | while read -r _; do
	while read -r -t 1 _; do :; done
	apply
done

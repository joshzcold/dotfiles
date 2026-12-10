#!/usr/bin/env bash
# Wi-Fi state: icon only, since macOS redacts the network name for command-line tools without Location access.
. "$CONFIG_DIR/plugins/hover.sh"
source "${CONFIG_DIR}/colors.sh"

dev=$(networksetup -listallhardwareports | awk '/Wi-Fi/{getline; print $2; exit}')
[ -n "$dev" ] || exit 0

icon=$'\U000F05AA'
color="$aerospace_empty_fg_color"
label=""
if ipconfig getifaddr "$dev" >/dev/null 2>&1; then
	icon=$''
	color="$aerospace_inactive_fg_color"
	label=$(ipconfig getsummary "$dev" 2>/dev/null | awk -F ' SSID : ' '/ SSID : /{print $2; exit}')
	[ "$label" = "<redacted>" ] && label=""
fi

drawing=off
[ -n "$label" ] && drawing=on
sketchybar --set "$NAME" icon="$icon" icon.color="$color" label="$label" label.color="$color" label.drawing="$drawing"

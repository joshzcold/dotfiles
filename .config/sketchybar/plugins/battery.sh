#!/usr/bin/env bash
. "$CONFIG_DIR/plugins/hover.sh"
# Battery level; red when low, bolt when plugged in, blue while charging.

source "${CONFIG_DIR}/colors.sh"

batt="$(pmset -g batt)"
percentage=$(grep -Eo '[0-9]+%' <<<"$batt" | head -1 | tr -d %)
[ -n "$percentage" ] || exit 0

case "$percentage" in
9[0-9] | 100) icon=$'\uf240' ;;
[6-8][0-9]) icon=$'\uf241' ;;
[3-5][0-9]) icon=$'\uf242' ;;
[1-2][0-9]) icon=$'\uf243' ;;
*) icon=$'\uf244' ;;
esac

color="$aerospace_inactive_fg_color"
if grep -q 'AC Power' <<<"$batt"; then
	# Plugged in: add a bolt, and turn blue only while actually charging (not when full or held).
	icon+=$' \uf0e7'
	grep -qE '; charging;' <<<"$batt" && color="$battery_charging_color"
elif [ "$percentage" -le 20 ]; then
	color="$battery_low_color"
fi

label="${percentage}%"

sketchybar --set "$NAME" icon="$icon" label="$label" icon.color="$color" label.color="$color"

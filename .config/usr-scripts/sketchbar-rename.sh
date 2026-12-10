#!/usr/bin/env bash

if current=$(/opt/homebrew/bin/rift-cli query workspaces 2>/dev/null | jq -er '.[] | select(.is_active) | .name' | head -1); then
	:
else
	current=$(aerospace list-workspaces --focused)
fi

new=$(echo "${current}" | $HOME/.config/usr-scripts/kitty-pick -m -p rename)

if [ -n "$new" ] && [ ! "$new" = "$current" ]; then
	sketchybar --set "space.${current}" label="${new}" label.drawing=on
else
	sketchybar --set "space.${current}" label= label.drawing=off
fi

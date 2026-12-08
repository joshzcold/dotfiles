#!/usr/bin/env bash

source "${CONFIG_DIR}/colors.sh"

RIFT_CLI=/opt/homebrew/bin/rift-cli

# Refresh every workspace item from one rift query and one sketchybar call.
function rift_update_all() {
	local args=() name count active
	while read -r name count active; do
		args+=(--set "space.${name}")
		if [[ "${count}" -gt 0 ]]; then
			args+=("icon=${name} 󰧞")
		else
			args+=("icon=${name}")
		fi
		if [[ "${active}" == "true" ]]; then
			args+=(
				"icon.color=${aerospace_active_fg_color}"
				"label.color=${aerospace_active_fg_color}"
				"background.drawing=on"
				"background.color=${aerospace_active_bg_color}"
			)
		else
			args+=(
				"icon.color=${aerospace_inactive_fg_color}"
				"label.color=${aerospace_inactive_fg_color}"
				"background.drawing=off"
			)
		fi
	done < <("${RIFT_CLI}" query workspaces | jq -r '.[] | "\(.name) \(.window_count) \(.is_active)"')

	sketchybar "${args[@]}"
}

function rift_init() {
	local name index
	while read -r index name; do
		sketchybar --add item "space.${name}" left \
			--set "space.${name}" \
			"click_script=${RIFT_CLI} execute workspace switch ${index}" \
			icon.drawing=on label.drawing=off padding_left=0 padding_right=0 icon.padding_left=7 icon.padding_right=7
	done < <("${RIFT_CLI}" query workspaces | jq -r '.[] | "\(.index) \(.name)"')

	sketchybar --add event rift_changed \
		--add item rift_watcher left \
		--set rift_watcher drawing=off updates=on \
		"script=${CONFIG_DIR}/plugins/rift.sh" \
		--subscribe rift_watcher rift_changed

	rift_update_all
}

if [[ "${BASH_SOURCE[0]}" == "${0}" && "${SENDER}" == "rift_changed" ]]; then
	rift_update_all
fi

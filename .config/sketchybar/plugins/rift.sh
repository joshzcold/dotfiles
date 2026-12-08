#!/usr/bin/env bash

source "${CONFIG_DIR}/colors.sh"

RIFT_CLI=/opt/homebrew/bin/rift-cli

# Refresh every workspace item from one rift query and one sketchybar call.
function rift_update_all() {
	local args=() name count active
	while read -r name count active; do
		local fg="${aerospace_empty_fg_color}" bg=off
		[[ "${count}" -gt 0 ]] && fg="${aerospace_inactive_fg_color}"
		[[ "${active}" == "true" ]] && fg="${aerospace_active_fg_color}" bg=on
		args+=(--set "space.${name}" "icon=${name}"
			"icon.color=${fg}" "label.color=${fg}"
			"background.color=${aerospace_active_bg_color}" "background.drawing=${bg}")
	done < <("${RIFT_CLI}" query workspaces | jq -r '.[] | "\(.name) \(.window_count) \(.is_active)"')

	sketchybar "${args[@]}"
}

function rift_init() {
	local name index
	while read -r index name; do
		sketchybar --add item "space.${name}" left \
			--set "space.${name}" \
			"click_script=${RIFT_CLI} execute workspace switch ${index}" \
			icon.drawing=on label.drawing=off padding_left=0 padding_right=0 icon.padding_left=8 icon.padding_right=8 \
			icon.font="Hack Nerd Font:Bold:12.0" label.font="Hack Nerd Font:Regular:12.0" \
			label.padding_left=0 label.padding_right=8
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

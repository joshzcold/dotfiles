#!/usr/bin/env bash

source "${CONFIG_DIR}/colors.sh"

# Refresh every workspace item with one aerospace query and one sketchybar call.
function aerospace_update_all() {
	local focused=${1:-$(aerospace list-workspaces --focused)}
	local occupied
	occupied=" $(aerospace list-windows --all --format '%{workspace}' | sort -u | tr '\n' ' ') "

	local args=() workspace
	for workspace in $(aerospace list-workspaces --all); do
		args+=(--set "space.${workspace}")
		if [[ "${occupied}" == *" ${workspace} "* ]]; then
			args+=("icon=${workspace} 󰧞")
		else
			args+=("icon=${workspace}")
		fi
		if [[ "${workspace}" = "${focused}" ]]; then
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
	done

	sketchybar "${args[@]}"
}

function aerospace_init() {
	local workspace
	for workspace in $(aerospace list-workspaces --all); do
		sketchybar --add item "space.${workspace}" left \
			--set "space.${workspace}" \
			"click_script=aerospace workspace ${workspace}" \
			icon.drawing=on label.drawing=off padding_left=0 padding_right=0 icon.padding_left=7 icon.padding_right=7
	done

	# One hidden watcher handles the event, instead of one script per workspace item.
	sketchybar --add event aerospace_workspace_change \
		--add item aerospace_watcher left \
		--set aerospace_watcher drawing=off updates=on \
		"script=${CONFIG_DIR}/plugins/aerospace.sh" \
		--subscribe aerospace_watcher aerospace_workspace_change

	aerospace_update_all
}

if [[ "${BASH_SOURCE[0]}" == "${0}" && "${SENDER}" == "aerospace_workspace_change" ]]; then
	aerospace_update_all "${FOCUSED_WORKSPACE}"
fi

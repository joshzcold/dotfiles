#!/usr/bin/env bash

source "${CONFIG_DIR}/colors.sh"

# Refresh every workspace item with one aerospace query and one sketchybar call.
function aerospace_update_all() {
	local focused=${1:-$(aerospace list-workspaces --focused)}
	local occupied
	occupied=" $(aerospace list-windows --all --format '%{workspace}' | sort -u | tr '\n' ' ') "

	local args=() workspace
	for workspace in $(aerospace list-workspaces --all); do
		local fg="${aerospace_empty_fg_color}" bg=off
		[[ "${occupied}" == *" ${workspace} "* ]] && fg="${aerospace_inactive_fg_color}"
		[[ "${workspace}" = "${focused}" ]] && fg="${aerospace_active_fg_color}" bg=on
		args+=(--set "space.${workspace}" "icon=${workspace}"
			"icon.color=${fg}" "label.color=${fg}"
			"background.color=${aerospace_active_bg_color}" "background.drawing=${bg}")
	done

	sketchybar "${args[@]}"
}

function aerospace_init() {
	local workspace
	for workspace in $(aerospace list-workspaces --all); do
		sketchybar --add item "space.${workspace}" left \
			--set "space.${workspace}" \
			"click_script=aerospace workspace ${workspace}" \
			icon.drawing=on label.drawing=off padding_left=0 padding_right=0 icon.padding_left=8 icon.padding_right=8 \
			icon.font="Hack Nerd Font:Bold:12.0" label.font="Hack Nerd Font:Regular:12.0" \
			label.padding_left=0 label.padding_right=8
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

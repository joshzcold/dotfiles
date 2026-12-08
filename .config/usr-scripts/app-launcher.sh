#!/usr/bin/env bash
# dmenu-style application picker: choose an app by name and open it.
set -u

app=$(
	find /Applications /Applications/Utilities /System/Applications /System/Applications/Utilities \
		"$HOME/Applications" -maxdepth 1 -name '*.app' 2>/dev/null |
		sed -E 's#.*/##; s#\.app$##' | sort -fu |
		choose -p "Open app" -c 005577 -b 005577
) || exit 0

[ -n "$app" ] && open -a "$app"

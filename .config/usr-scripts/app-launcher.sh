#!/usr/bin/env bash
# dmenu-style application picker, run with fzf inside a kitty window titled "kitty-picker".
# Reads a cached app list and refreshes it in the background, since building it takes ~0.4s.
set -u
export PATH=/opt/homebrew/bin:$PATH

cache="${XDG_CACHE_HOME:-$HOME/.cache}/app-launcher.list"

build_list() {
	find /Applications /Applications/Utilities /System/Applications /System/Applications/Utilities \
		"$HOME/Applications" -maxdepth 1 -name '*.app' 2>/dev/null |
		sed -E 's#.*/##; s#\.app$##' | sort -fu >"$cache.tmp" && mv "$cache.tmp" "$cache"
}

mkdir -p "${cache%/*}"
if [ -s "$cache" ]; then
	build_list &
else
	build_list
fi

app=$(fzf --layout=reverse --no-info --no-scrollbar --prompt='open ❯ ' \
	--color='hl:#5fafd7,hl+:#87d7ff,bg+:#005577,fg+:#eeeeee,pointer:#eeeeee,prompt:#bbbbbb' \
	<"$cache") || exit 0

[ -n "$app" ] && open -a "$app"

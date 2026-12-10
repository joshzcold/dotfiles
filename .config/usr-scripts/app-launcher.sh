#!/usr/bin/env bash
# dmenu-style application picker, run with fzf inside a kitty window titled "kitty-picker".
# Shows the highlighted app's icon in a preview pane; the app list and icons are cached and refreshed in the background.
set -u
export PATH=/opt/homebrew/bin:$PATH

cache_dir="${XDG_CACHE_HOME:-$HOME/.cache}"
list="$cache_dir/app-launcher.tsv"
export ICON_DIR="$cache_dir/app-icons"

# Write "name<TAB>path" lines, then render icons for apps that don't have one yet.
refresh() {
	find /Applications /Applications/Utilities /System/Applications /System/Applications/Utilities \
		"$HOME/Applications" -maxdepth 1 -name '*.app' ! -name '.*' 2>/dev/null |
		awk '{ n = $0; sub(/.*\//, "", n); sub(/\.app$/, "", n); print n "\t" $0 }' |
		sort -f -t $'\t' -k1,1 -u >"$list.tmp" && mv "$list.tmp" "$list"
	cut -f2 "$list" | tr '\n' '\0' |
		xargs -0 osascript -l JavaScript "$HOME/.config/usr-scripts/app-icons.js" "$ICON_DIR" >/dev/null 2>&1
}

mkdir -p "$ICON_DIR"
if [ -s "$list" ]; then
	refresh &
else
	refresh
fi

kitten=/Applications/kitty.app/Contents/MacOS/kitten
preview="f=\"\$ICON_DIR\"/{1}.png; [ -f \"\$f\" ] && $kitten icat --clear --transfer-mode=memory --unicode-placeholder --stdin=no \
--place=\"\${FZF_PREVIEW_COLUMNS}x\${FZF_PREVIEW_LINES}@0x0\" \"\$f\" | sed '\$d' | sed \$'\$s/\$/\\e[m/'"

app=$(fzf --layout=reverse --no-info --no-scrollbar --prompt='open ❯ ' \
	--delimiter=$'\t' --with-nth=1 --accept-nth=2 \
	--preview="$preview" --preview-window='right,22,border-left' \
	--color='hl:#5fafd7,hl+:#87d7ff,bg+:#005577,fg+:#eeeeee,pointer:#eeeeee,prompt:#bbbbbb' \
	<"$list") || exit 0

[ -n "$app" ] && open "$app"

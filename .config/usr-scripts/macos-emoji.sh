#!/usr/bin/env bash
# Pick an emoji by name or tag and copy it. emoji.tsv is emoji<TAB>name<TAB>tags, generated from
# emojibase-data 18.0.0 without version-18 emoji, which Apple Color Emoji on macOS 27 lacks.

export LANG=en_US.UTF-8

selection=$(
	"$HOME/.config/usr-scripts/kitty-pick" -p emoji -s 20 -- \
		--ansi --delimiter=$'\t' --accept-nth=1 --tabstop=4 --no-hscroll <"$HOME/.config/usr-scripts/emoji.tsv"
)

[[ -z "$selection" ]] && exit 1

printf "%s" "$selection" | pbcopy

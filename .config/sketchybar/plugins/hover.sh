#!/bin/sh
# Sourced by clickable items: highlight on mouse hover, then stop before the item's normal update.
# Set the colour before drawing=on, since setting background.color also turns the background on.
case "$SENDER" in
mouse.entered)
	sketchybar --set "$NAME" background.color=0xff333333 background.drawing=on
	exit 0
	;;
mouse.exited)
	sketchybar --set "$NAME" background.drawing=off
	exit 0
	;;
esac

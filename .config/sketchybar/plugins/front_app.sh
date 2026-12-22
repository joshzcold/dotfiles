#!/bin/sh

# Some events send additional information specific to the event in the $INFO
# variable. E.g. the front_app_switched event sends the name of the newly
# focused application in the $INFO variable:
# https://felixkratz.github.io/SketchyBar/config/events#events-and-scripting

if [ "$SENDER" = "front_app_switched" ]; then
  sketchybar --set "$NAME" label="$INFO"

  # Rift has no per-app hotkey exclusion, so NoMachine gets a keyless binding mode that passes Meta keys to the remote.
  case "$INFO" in
    NoMachine) /opt/homebrew/bin/rift-cli execute binding-mode passthrough ;;
    *) /opt/homebrew/bin/rift-cli execute binding-mode default ;;
  esac
fi

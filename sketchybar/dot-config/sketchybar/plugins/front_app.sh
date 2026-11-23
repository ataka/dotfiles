#!/bin/bash

# Some events send additional information specific to the event in the $INFO
# variable. E.g. the front_app_switched event sends the name of the newly
# focused application in the $INFO variable:
# https://felixkratz.github.io/SketchyBar/config/events#events-and-scripting

source "$CONFIG_DIR/helpers/displays.sh"

args=()
if [ "$SENDER" = "front_app_switched" ]; then
  # icon_map.sh (v3) は末尾に空白を付けて返すので取り除く
  icon="$("$CONFIG_DIR/plugins/icon_map.sh" "$INFO")"
  args=(label="$INFO" icon="${icon% }")
fi

sketchybar --set front_app         $(display_args wide)    "${args[@]}" \
           --set front_app.compact $(display_args compact) "${args[@]}"

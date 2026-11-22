#!/bin/bash

# The $SELECTED variable is available for space components and indicates if
# the space invoking this script (with name: $NAME) is currently selected:
# https://felixkratz.github.io/SketchyBar/config/components#space----associate-mission-control-spaces-with-an-item

source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/helpers/displays.sh"

# 起動直後の強制更新 (SENDER=forced) では FOCUSED_WORKSPACE が渡されないので、自分で調べる
FOCUSED_WORKSPACE="${FOCUSED_WORKSPACE:-$(aerospace list-workspaces --focused)}"

if [ "$1" = "$FOCUSED_WORKSPACE" ]; then
  colors=(background.drawing=on background.color=$ACCENT_COLOR label.color=$BLACK icon.color=$BLACK)
else
  colors=(background.drawing=off label.color=$WHITE icon.color=$WHITE)
fi

# 広い画面ではすべて表示する。
# 狭い画面では、ウィンドウがなくフォーカスもしていないワークスペースを隠す。
if [ "$1" != "$FOCUSED_WORKSPACE" ] && [ "$(aerospace list-windows --workspace "$1" --count)" = 0 ]; then
  display=$(display_args wide)
else
  display=$(display_args all)
fi

sketchybar --set $NAME "${colors[@]}" \
                       $display \
                       icon=$1 \
                       label.font="sketchybar-app-font:Regular:16.0" \
                       label="$($CONFIG_DIR/plugins/workspace_icon.rb $CONFIG_DIR $1)"

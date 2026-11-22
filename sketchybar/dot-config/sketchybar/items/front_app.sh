#!/bin/bash

# 画面の広さで表示位置を切り替えるため、2 つのアイテムを用意する。
# どちらをどのディスプレイに出すかは plugins/front_app.sh が決める。
#   front_app         : 広い画面用。左側に表示する
#   front_app.compact : 狭い画面用。右側の一番左端に表示する
# 右側のアイテムは後から追加したものほど左に並ぶので、
# このファイルは右側のアイテムをすべて追加した後に source すること。
front_app=(
  background.color=$ACCENT_COLOR
  icon.color=$BLACK
  icon.font="sketchybar-app-font:Regular:16.0"
  label.color=$BLACK
)

sketchybar --add item front_app left \
           --set front_app "${front_app[@]}" \
                           script="$PLUGIN_DIR/front_app.sh" \
           --subscribe front_app front_app_switched display_change \
           --add item front_app.compact right \
           --set front_app.compact "${front_app[@]}" \
                                   drawing=off

#!/bin/bash

# 画面の広さで表示形式を切り替えるため、2 つのアイテムを用意する。
# どちらをどのディスプレイに出すかは plugins/calendar.sh が決める。
#   calendar         : 広い画面 (4K など) 用
#   calendar.compact : 狭い画面 (MacBook 内蔵など) 用
sketchybar --add item calendar right \
           --set calendar icon=􀧞  \
                          update_freq=30 \
                          script="$PLUGIN_DIR/calendar.sh" \
           --subscribe calendar display_change system_woke \
           --add item calendar.compact right \
           --set calendar.compact icon=􀧞  \
                                  drawing=off

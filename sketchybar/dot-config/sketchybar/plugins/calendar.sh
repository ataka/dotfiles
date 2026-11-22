#!/bin/bash

source "$CONFIG_DIR/helpers/displays.sh"

WIDE_FORMAT='%F %A %X'            # 2026-11-19 木曜日 11時28分05秒
COMPACT_FORMAT='%m/%d (%a) %H:%M' # 11-19 (木) 11:28

export LC_TIME=ja_JP.UTF-8
sketchybar --set calendar         $(display_args wide)    label="$(date +"$WIDE_FORMAT")" \
           --set calendar.compact $(display_args compact) label="$(date +"$COMPACT_FORMAT")"

#!/bin/bash

# 画面幅で表示を切り替える項目のための共通処理。
# プラグインから source して使う。

# 画面幅 (ポイント) がこの値以上なら広い画面として扱う
WIDE_THRESHOLD=1800

ALL_DISPLAYS=()
WIDE_DISPLAYS=()
COMPACT_DISPLAYS=()
while read -r id width; do
  ALL_DISPLAYS+=("$id")
  if (( ${width%.*} >= WIDE_THRESHOLD )); then
    WIDE_DISPLAYS+=("$id")
  else
    COMPACT_DISPLAYS+=("$id")
  fi
done < <(sketchybar --query displays | jq -r '.[] | "\(."arrangement-id") \(.frame.w)"')

# どの画面に表示するかを表す --set の引数を出力する。
# 該当するディスプレイがなければ非表示にする。
#   display_args all
#   display_args wide
#   display_args compact
# 注意: display=all や display=0 は「全ディスプレイ」にならず、どこにも表示されなくなる。
# そのため all でもディスプレイの番号を並べて指定する。
display_args() {
  local ids
  case "$1" in
    all)  ids=("${ALL_DISPLAYS[@]}") ;;
    wide) ids=("${WIDE_DISPLAYS[@]}") ;;
    *)    ids=("${COMPACT_DISPLAYS[@]}") ;;
  esac

  local IFS=,
  if (( ${#ids[@]} > 0 )); then
    echo "display=${ids[*]} drawing=on"
  else
    echo "drawing=off"
  fi
}

-- Hammerspoon の設定
--
-- Masayuki Ataka
-- start: 2026-11-29 (Sun)
-- ============================================================================

-- コマンドラインの hs から呼べるようにする (AeroSpace のコールバックで使う)
require("hs.ipc")

-- AeroSpace でモニターを移ったときのマウス・ポインターの移動
mouse = require("mouse")

-- eventtap がガベージコレクションされないように、グローバル変数に入れて保持する
-- Space Cadet のシフトキー (ギリシャ語層と記号層)
spacecadet = require("spacecadet")
spacecadet.start()

workspace = require("workspace")
workspace.start()

-- ビデオ通話のマイク・ミュート (~/project/media-control)
-- media-control を置くまでコメントアウトしておく
-- local mediaControl = os.getenv("HOME") .. "/project/media-control"
-- package.path = package.path .. ";" .. mediaControl .. "/?.lua;" .. mediaControl .. "/?/init.lua"
-- mute = require("mute")
-- mute.start()

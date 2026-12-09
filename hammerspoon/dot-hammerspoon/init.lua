-- Hammerspoon の設定
--
-- Masayuki Ataka
-- start: 2026-11-29 (Sun)
-- ============================================================================

-- eventtap がガベージコレクションされないように、グローバル変数に入れて保持する
greek = require("greek")
greek.start()

workspace = require("workspace")
workspace.start()

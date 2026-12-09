-- Pull in the wezterm API
local wezterm = require 'wezterm'
local config = wezterm.config_builder()

-- ホット・リロード
config.automatically_reload_config = true

-- 日本語入力 OK
config.use_ime = true

-- FPS (Default: 60)
config.max_fps = 120

-- 描画バックエンド: WebGpu (macOS では Metal) にして、スクロールのカクつきを減らす
config.front_end = 'WebGpu'
config.webgpu_power_preference = 'HighPerformance'

-- フォント
-- font_style を書き換えると切り替わる (ホット・リロードですぐ反映される)。
--   'tsugimonocode80' : TsugiMonoCode80 (MonoLisaCode r2 + IBM Plex Sans JP 1.25 倍を合成し、日本語を平体 80% にしたもの)
--   'monokomachi80'   : MonoKomachi80 (MonoKomachi の日本語を平体 80% にしたもの)
--   'monokomachi'     : MonoKomachi (MonoLisa r1 + BIZ UDGothic 1.25 倍を合成したフォント)
--   'monolisa'        : MonoLisa r1 + BIZ UDGothic をフォールバックで組み合わせる (以前の設定)
--   'udev'            : UDEV Gothic NFLG (Nerd Font 入り)
local font_style = 'tsugimonocode80'

local font_setups = {}

-- 合成フォント (TsugiMonoCode80、MonoKomachi / MonoKomachi80) は、日本語も含めて 1 つのフォントになっている。
-- イタリック・太字も同じファミリーにあり、イタリックでも日本語は直立になる。
-- Nerd Font のアイコンは含まないので、Symbols Nerd Font Mono をフォールバックに入れる。
local function merged_font(family)
  local function font(attrs)
    attrs.family = family
    return wezterm.font_with_fallback {
      attrs,
      'Symbols Nerd Font Mono',
      'Noto Color Emoji',
    }
  end
  return function()
    config.font = font { weight = 'Regular' }
    -- 太字は WezTerm の既定で SemiBold になる。
    -- 太字のイタリックだけ、'monolisa' と同じく Bold Italic にする。
    config.font_rules = {
      { italic = true, intensity = 'Bold', font = font { weight = 'Bold', style = 'Italic' } },
    }
  end
end

font_setups.tsugimonocode80 = merged_font('TsugiMonoCode80')
font_setups.monokomachi80 = merged_font('MonoKomachi80')
font_setups.monokomachi = merged_font('MonoKomachi')

-- MonoLisa r1 + BIZ UDGothic (Emacs の my-font-style 'monolisa と同じ組み合わせ)
-- MonoLisa r1 と BIZ UDGothic には Nerd Font のアイコンがないので、
-- Symbols Nerd Font Mono をフォールバックに入れる
font_setups.monolisa = function()
  config.font = wezterm.font_with_fallback {
    { family = 'MonoLisa r1', weight = 'Regular' },
    -- 1.25: Emacs の face-font-rescale-alist と同じ値 (字形の幅 12px x 1.25 ≒ 2 マス 16px)
    { family = 'BIZ UDGothic', scale = 1.25 },
    'Symbols Nerd Font Mono',
    'Noto Color Emoji',
  }

  -- BIZ UDGothic にはイタリック体がないので、そのままだと WezTerm が斜体を合成する。
  -- 合成した斜体の日本語は 1/4 の大きさで表示されることがある
  -- (https://github.com/wezterm/wezterm/issues/8232)。
  -- イタリックのときは、英数字だけ MonoLisa r1 Italic にして、日本語は直立のままにする。
  local function italic_font(weight)
    return wezterm.font_with_fallback {
      { family = 'MonoLisa r1', weight = weight, style = 'Italic' },
      { family = 'BIZ UDGothic', weight = weight, style = 'Normal', scale = 1.25 },
      'Symbols Nerd Font Mono',
      'Noto Color Emoji',
    }
  end

  config.font_rules = {
    { italic = true, intensity = 'Normal', font = italic_font('Regular') },
    { italic = true, intensity = 'Half',   font = italic_font('Regular') },
    { italic = true, intensity = 'Bold',   font = italic_font('Bold') },
  }
end

-- UDEV Gothic NFLG (Nerd Font 入り)
font_setups.udev = function()
  config.font = wezterm.font_with_fallback {
    {
      family = 'UDEV Gothic NFLG',
      weight = 'Regular',
      stretch = "Normal",
      style = "Normal",
    },
    'Noto Color Emoji',
  }
end

font_setups[font_style]()

config.font_size = 12.0

-- テーマ
config.color_scheme = 'Catppuccin Frappe'

-- 背景の透過
local opacity_active = 1.0
local opacity_inactive = 0.90
config.window_background_opacity = opacity_inactive
config.macos_window_background_blur = 5

wezterm.on('window-focus-changed', function(window, _)
  local overrides = window:get_config_overrides() or {}
  if window:is_focused() then
    overrides.window_background_opacity = opacity_active
  else
    overrides.window_background_opacity = opacity_inactive
  end
  window:set_config_overrides(overrides)
end)

-- ワークスペース
local SOLID_LEFT_CIRCLE = wezterm.nerdfonts.ple_left_half_circle_thick
local SOLID_RIGHT_CIRCLE = wezterm.nerdfonts.ple_right_half_circle_thick

wezterm.on('update-status', function(window, pane)
  local background = "#ef9f76" -- catppuccin.frappe.peach
  local foreground = "#232634" -- catppuccin.frappe.crust
  local edge_background = "none"
  local edge_foreground = background

  local workspace = window:active_workspace()
  window:set_left_status(wezterm.format {
    { Background = { Color = edge_background } },
    { Foreground = { Color = edge_foreground } },
    { Text = SOLID_LEFT_CIRCLE },
    { Background = { Color = background } },
    { Foreground = { Color = foreground } },
    { Text = ' ' .. workspace .. ' ' },
    { Background = { Color = edge_background } },
    { Foreground = { Color = edge_foreground } },
    { Text = SOLID_RIGHT_CIRCLE }
  })
end)

-- タブバー
-- タイトルバーを非表示
config.window_decorations = "RESIZE"
-- タブバーの表示
config.show_tabs_in_tab_bar = true
-- タブバーを下に配置する
config.tab_bar_at_bottom = true
-- タブが一つの時でも非表示にしない
-- config.hide_tab_bar_if_only_one_tab = true
-- falseにするとタブバーの透過が効かなくなる
-- config.use_fancy_tab_bar = false

-- タブバーの透過
config.window_frame = {
  inactive_titlebar_bg = "none",
  active_titlebar_bg = "none",
}

-- タブバーを背景色に合わせる
config.window_background_gradient = {
  colors = { "#303446" }, -- catppuccin.frappe.base
}

-- タブの追加ボタンを非表示
config.show_new_tab_button_in_tab_bar = false
-- nightlyのみ使用可能
-- タブの閉じるボタンを非表示
-- config.show_close_tab_button_in_tabs = false

-- タブ同士の境界線を非表示
config.colors = {
  tab_bar = {
    inactive_tab_edge = "none",
  },
}

-- タブの形をカスタマイズ
-- タブの左側の装飾
local SOLID_LEFT_ARROW = wezterm.nerdfonts.ple_lower_right_triangle
-- タブの右側の装飾
local SOLID_RIGHT_ARROW = wezterm.nerdfonts.ple_lower_left_triangle

wezterm.on("format-tab-title", function(tab, tabs, panes, config, hover, max_width)
  local background = "#414559" -- catppuccin.frappe.surface0
  local foreground = "#c6d0f5" -- catppuccin.frappe.text
  local edge_background = "none"
  if tab.is_active then
    background = "#e5c890" -- catppuccin.frappe.yellow
    foreground = "#232634" -- catppuccin.frappe.crust
  end
  local edge_foreground = background

  local title = "   " .. tab.tab_index .. ": " .. wezterm.truncate_right(tab.active_pane.title, max_width - 1) .. "   "

  return {
    { Background = { Color = edge_background } },
    { Foreground = { Color = edge_foreground } },
    { Text = SOLID_LEFT_ARROW },
    { Background = { Color = background } },
    { Foreground = { Color = foreground } },
    { Text = title },
    { Background = { Color = edge_background } },
    { Foreground = { Color = edge_foreground } },
    { Text = SOLID_RIGHT_ARROW },
  }
end)

-- キー設定を読み込む
-- ============================================================
config.keys = require("keybinds").keys
config.key_tables = require("keybinds").key_tables

-- デフォルトのキーバインドを無効にする
config.disable_default_key_bindings = true

-- Leaderキーを設定する
config.leader = { key = "t", mods = "CTRL", timeout_milliseconds = 2000 }

-- Kitty キーボードプロトコルを有効にする
-- アプリが要求したときに Ctrl+2 などを区別して送れるようにする (herdr の prefix+ctrl+2 など)
config.enable_kitty_keyboard = true

-- Kitty グラフィックプロトコルを有効にする
config.enable_kitty_graphics = true

-- Return configuration
return config

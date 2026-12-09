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

-- タブバー
-- ============================================================
-- Starship のプロンプトのように、ワークスペースとタブを 1 本につなげて表示する。
--
--   ( workspace > 0: title > 1: title > 2: title >
--
--   ( : 左向きの半円 (U+E0B6)
--   > : 塗りつぶした右向きの三角 (U+E0B0)
--
-- 色は Catppuccin Frappe のもの (starship.toml の palettes.catppuccin_frappe と同じ値)
local palette = {
  mauve = "#ca9ee6",
  lavender = "#babbf1",
  sapphire = "#85c1dc",
  sky = "#99d1db",
  yellow = "#e5c890",
  crust = "#232634",
  base = "#303446",
}

-- セグメントの背景色
local colors = {
  workspace = palette.mauve,
  active_tab = palette.yellow,
  -- アクティブでないタブは、この順にくり返す
  inactive_tabs = { palette.lavender, palette.sapphire, palette.sky },
  -- どのセグメントも文字は crust
  foreground = palette.crust,
  -- タブバーの背景 (ウィンドウの背景と同じ)
  tab_bar = palette.base,
}

local LEFT_HALF_CIRCLE = wezterm.nerdfonts.ple_left_half_circle_thick -- U+E0B6
local RIGHT_ARROW = wezterm.nerdfonts.pl_left_hard_divider -- U+E0B0

-- タブの背景色。アクティブでないタブは、表示している番号 (0 始まりの tab_index) で決める。
-- 0 は lavender、1 は sapphire、2 は sky、3 は lavender、…
local function tab_background(tab)
  if tab.is_active then
    return colors.active_tab
  end
  return colors.inactive_tabs[tab.tab_index % #colors.inactive_tabs + 1]
end

-- タイトルバーを非表示
config.window_decorations = "RESIZE"
-- タブバーの表示
config.show_tabs_in_tab_bar = true
-- タブバーを下に配置する
config.tab_bar_at_bottom = true
-- タブが一つの時でも非表示にしない
-- config.hide_tab_bar_if_only_one_tab = true
-- retro タブバーにする。
-- fancy タブバーはタブの間に余白を入れるので、セグメントを隙間なくつなげられない
config.use_fancy_tab_bar = false

-- タブバーを背景色に合わせる
config.window_background_gradient = {
  colors = { palette.base },
}
config.colors = {
  tab_bar = {
    background = colors.tab_bar,
  },
}

-- タブの追加ボタンを非表示
config.show_new_tab_button_in_tab_bar = false

-- ワークスペース: 左端の半円と、ワークスペース名
-- 右側の区切り (三角) は、タブ 0 の背景色によって色が変わるので、タブ 0 の側で描く。
-- update-status はタブの切り替えにすぐには反応しないため、ここでは描かない。
wezterm.on('update-status', function(window, pane)
  window:set_left_status(wezterm.format {
    { Background = { Color = colors.tab_bar } },
    { Foreground = { Color = colors.workspace } },
    { Text = LEFT_HALF_CIRCLE },
    { Background = { Color = colors.workspace } },
    { Foreground = { Color = colors.foreground } },
    { Text = ' ' .. window:active_workspace() .. ' ' },
  })
end)

-- タブ: 「番号: タイトル」と、右側の区切り
-- 区切りは、自分の背景色を文字色にし、次のセグメントの背景色を背景にして描く。
-- 最後のタブの次はタブバーの背景色にする。
wezterm.on("format-tab-title", function(tab, tabs, panes, config, hover, max_width)
  local background = tab_background(tab)
  local next_tab = tabs[tab.tab_index + 2] -- tabs は 1 始まり、tab_index は 0 始まり
  local next_background = next_tab and tab_background(next_tab) or colors.tab_bar

  local cells = {}

  -- タブ 0 は、ワークスペースとの間の区切りを描く
  if tab.tab_index == 0 then
    table.insert(cells, { Background = { Color = background } })
    table.insert(cells, { Foreground = { Color = colors.workspace } })
    table.insert(cells, { Text = RIGHT_ARROW })
  end

  -- タイトルは、前後の空白と区切りを除いた幅に収める
  local prefix = ' ' .. tab.tab_index .. ': '
  local separators = tab.tab_index == 0 and 2 or 1
  local title_width = math.max(max_width - #prefix - 1 - separators, 1)
  local title = prefix .. wezterm.truncate_right(tab.active_pane.title, title_width) .. ' '

  table.insert(cells, { Background = { Color = background } })
  table.insert(cells, { Foreground = { Color = colors.foreground } })
  table.insert(cells, { Text = title })
  table.insert(cells, { Background = { Color = next_background } })
  table.insert(cells, { Foreground = { Color = background } })
  table.insert(cells, { Text = RIGHT_ARROW })

  return cells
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

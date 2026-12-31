-- Space Cadet のシフトキー (Adv360 Pro)
--
-- 仕様: https://github.com/ataka/Adv360-Pro-ZMK の greek-layer-ja.md と symbol-layer-ja.md
--
-- ZMK / Kanata の層が送る「修飾キーの組み合わせ + キー」を、ギリシャ文字や記号に置き換える。
--
--   印:    左右の Command、左右の Control、右 Shift (常に送る)
--   Front: 左 Option (ギリシャ語層)
--   Top:   右 Option (記号層)
--   Shift: 左 Shift
--
--   Front         -> ギリシャ文字の小文字
--   Front + Shift -> ギリシャ文字の大文字
--   Top           -> 記号
--   Top + Shift、Top + Front、Top + Front + Shift -> 未定・予約。キーを捨てて何も出さない
--
-- 左右を区別するので、片側だけの ⌃⌥⇧⌘ + キーは横取りしない。

local M = {}

local event = hs.eventtap.event
local types = event.types
local masks = event.rawFlagMasks
local autorepeat = event.properties.keyboardEventAutorepeat

-- 段のビット
local FRONT, TOP, SHIFT = 1, 2, 4

-- Front: Space Cadet 準拠。キー = { 小文字, 大文字 }。キーは Dvorak の文字の位置で送られてくる
local greek = {
  a = { "α", "Α" }, b = { "β", "Β" }, c = { "χ", "Χ" }, d = { "δ", "Δ" },
  e = { "ε", "Ε" }, f = { "φ", "Φ" }, g = { "γ", "Γ" }, h = { "η", "Η" },
  i = { "ι", "Ι" }, j = { "ϑ", "Θ" }, k = { "κ", "Κ" }, l = { "λ", "Λ" },
  m = { "μ", "Μ" }, n = { "ν", "Ν" }, o = { "ο", "Ο" }, p = { "π", "Π" },
  q = { "θ", "Θ" }, r = { "ρ", "Ρ" }, s = { "σ", "Σ" }, t = { "τ", "Τ" },
  u = { "υ", "Υ" }, v = { "ς", "Σ" }, w = { "ω", "Ω" }, x = { "ξ", "Ξ" },
  y = { "ψ", "Ψ" }, z = { "ζ", "Ζ" },
}

-- Top: オリジナルの Space Cadet のキートップ。キーは Qwerty の位置 (Space Cadet と同じ位置) で送られてくる。
-- ± は Space Cadet の : のキー、‹ › は { } のキーの Top。Adv360 にないので ` [ ] に置く
local symbols = {
  a = "⊥", b = "≡", c = "≠", d = "⊢", e = "∩", f = "⊣", g = "↑", h = "↓",
  i = "∞", j = "←", k = "→", l = "↔", m = "≥", n = "≤", o = "∃", p = "∂",
  q = "∧", r = "∪", s = "⊤", t = "⊂", u = "∀", v = "≃", w = "∨", x = "⌈",
  y = "⊃", z = "⌊",
  ["`"] = "±", ["["] = "‹", ["]"] = "›",
}

local greekLower, greekUpper = {}, {}
for key, pair in pairs(greek) do
  greekLower[key], greekUpper[key] = pair[1], pair[2]
end

-- 段 -> 表。ここにない段は未定・予約
local tables = {
  [FRONT] = greekLower,
  [FRONT | SHIFT] = greekUpper,
  [TOP] = symbols,
}

local marker = masks.deviceLeftCommand | masks.deviceRightCommand
  | masks.deviceLeftControl | masks.deviceRightControl
  | masks.deviceRightShift

-- ⌃⌥⇧⌘ (左右は問わない)
local allMods = masks.control | masks.alternate | masks.shift | masks.command

-- 置き換えたキー -> 出した文字 ("" は捨てたキー)。対応する keyUp とリピートも同じ扱いにするために覚えておく
local pressed = {}

-- flags の段を返す。印がそろっていない、または Front も Top もなければ nil を返す
local function planeOf(flags)
  if flags & marker ~= marker then
    return nil
  end
  local plane = 0
  if flags & masks.deviceLeftAlternate ~= 0 then plane = plane | FRONT end
  if flags & masks.deviceRightAlternate ~= 0 then plane = plane | TOP end
  if plane == 0 then
    return nil
  end
  if flags & masks.deviceLeftShift ~= 0 then plane = plane | SHIFT end
  return plane
end

-- 出す文字を返す。"" は捨てる、nil はそのまま通す
local function translate(code, flags)
  local key = hs.keycodes.map[code]
  local plane = planeOf(flags)
  if not plane then
    -- 調査用: 左右の組み合わせが違う ⌃⌥⇧⌘ だけを Console に出す
    if flags & allMods == allMods then
      print(string.format("spacecadet: no match %s flags=0x%08x", key or code, flags))
    end
    return nil
  end
  local tbl = tables[plane]
  if not tbl then
    -- 未定・予約の段は、⌃⌥⇧⌘ + キーのままアプリに届かないように捨てる
    print(string.format("spacecadet: no match %s plane=%d flags=0x%08x", key or code, plane, flags))
    return ""
  end
  return tbl[key]
end

-- 修飾キーなしで文字を出すイベント。戻り値で渡すと、このタップより後ろに流れるので、再び処理されない
local function typeLetter(letter)
  return {
    event.newKeyEvent(0, true):setUnicodeString(letter),
    event.newKeyEvent(0, false):setUnicodeString(letter),
  }
end

local function handle(e)
  local code = e:getKeyCode()

  if e:getType() == types.keyUp then
    local wasHandled = pressed[code] ~= nil
    pressed[code] = nil
    return wasHandled
  end

  -- 次のキーと重なると、ZMK は修飾キーを先に外す。リピート中は同じ文字を出し続ける
  local isRepeat = e:getProperty(autorepeat) ~= 0
  local letter
  if isRepeat and pressed[code] ~= nil then
    letter = pressed[code]
  else
    letter = translate(code, e:rawFlags())
  end
  pressed[code] = letter
  if letter == nil then
    return false
  end
  if letter == "" then
    return true
  end
  return true, typeLetter(letter)
end

function M.start()
  M.tap = hs.eventtap.new({ types.keyDown, types.keyUp }, handle)
  M.tap:start()
end

return M

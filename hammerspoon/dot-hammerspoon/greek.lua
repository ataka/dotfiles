-- ギリシャ語レイヤー (Adv360 Pro)
--
-- 仕様: https://github.com/ataka/Adv360-Pro-ZMK の greek-layer-ja.md
--
-- ZMK の greek 層が送る「修飾キーの組み合わせ + 英字」を、ギリシャ文字に置き換える。
--
--   小文字: 左右の Command、左右の Control、右 Shift、左 Option + 英字
--   大文字: さらに左 Shift を足す
--
-- 左右を区別するので、片側だけの ⌃⌥⇧⌘ + 英字は横取りしない。

local M = {}

local event = hs.eventtap.event
local types = event.types
local masks = event.rawFlagMasks
local autorepeat = event.properties.keyboardEventAutorepeat

-- Space Cadet 準拠: キー = { 小文字, 大文字 }
local letters = {
  a = { "α", "Α" }, b = { "β", "Β" }, c = { "χ", "Χ" }, d = { "δ", "Δ" },
  e = { "ε", "Ε" }, f = { "φ", "Φ" }, g = { "γ", "Γ" }, h = { "η", "Η" },
  i = { "ι", "Ι" }, j = { "ϑ", "Θ" }, k = { "κ", "Κ" }, l = { "λ", "Λ" },
  m = { "μ", "Μ" }, n = { "ν", "Ν" }, o = { "ο", "Ο" }, p = { "π", "Π" },
  q = { "θ", "Θ" }, r = { "ρ", "Ρ" }, s = { "σ", "Σ" }, t = { "τ", "Τ" },
  u = { "υ", "Υ" }, v = { "ς", "Σ" }, w = { "ω", "Ω" }, x = { "ξ", "Ξ" },
  y = { "ψ", "Ψ" }, z = { "ζ", "Ζ" },
}

-- 左 Shift は大文字にするだけなので、greek 層かどうかの判定には含めない
local greekMods = masks.deviceLeftCommand | masks.deviceRightCommand
  | masks.deviceLeftControl | masks.deviceRightControl
  | masks.deviceRightShift | masks.deviceLeftAlternate
local checkedMods = greekMods | masks.deviceRightAlternate

-- ⌃⌥⇧⌘ (左右は問わない)
local allMods = masks.control | masks.alternate | masks.shift | masks.command

-- 置き換えたキー -> 出した文字。対応する keyUp とリピートも置き換えるために覚えておく
local pressed = {}

-- flags に対応するギリシャ文字を返す。greek 層のキーでなければ nil を返す
local function greekLetter(code, flags)
  if flags & checkedMods ~= greekMods then
    -- 調査用: 左右の組み合わせが違う ⌃⌥⇧⌘ だけを Console に出す
    if flags & allMods == allMods then
      print(string.format("greek: no match %s flags=0x%08x", hs.keycodes.map[code] or code, flags))
    end
    return nil
  end
  local letter = letters[hs.keycodes.map[code]]
  if not letter then
    return nil
  end
  return flags & masks.deviceLeftShift ~= 0 and letter[2] or letter[1]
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
    local wasGreek = pressed[code] ~= nil
    pressed[code] = nil
    return wasGreek
  end

  -- 次のキーと重なると、ZMK は修飾キーを先に外す。リピート中は同じ文字を出し続ける
  local isRepeat = e:getProperty(autorepeat) ~= 0
  local letter = isRepeat and pressed[code] or greekLetter(code, e:rawFlags())
  pressed[code] = letter
  if not letter then
    return false
  end
  return true, typeLetter(letter)
end

function M.start()
  M.tap = hs.eventtap.new({ types.keyDown, types.keyUp }, handle)
  M.tap:start()
end

return M

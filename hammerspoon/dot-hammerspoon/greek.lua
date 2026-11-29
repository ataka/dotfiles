-- ギリシャ語レイヤー (Adv360 Pro)
--
-- 仕様: https://github.com/ataka/Adv360-Pro-ZMK の greek-layer-ja.md
--
-- 今は、ZMK の greek 層が送る修飾キーが左右を区別して届くかを確認するだけで、文字は変換しない。
-- キー・イベントには手を加えず、そのままアプリに渡す。
-- 結果は Hammerspoon の Console と、画面のアラートに表示する。
--
-- ふだんの打鍵を記録しないように、⌃⌥⇧⌘ がすべて押されているキーだけを表示する。

local M = {}

local event = hs.eventtap.event
local types = event.types
local masks = event.rawFlagMasks

-- 表示する順番と名前
local modifiers = {
  { "LCmd",   masks.deviceLeftCommand },
  { "RCmd",   masks.deviceRightCommand },
  { "LCtl",   masks.deviceLeftControl },
  { "RCtl",   masks.deviceRightControl },
  { "LShift", masks.deviceLeftShift },
  { "RShift", masks.deviceRightShift },
  { "LAlt",   masks.deviceLeftAlternate },
  { "RAlt",   masks.deviceRightAlternate },
}

-- ⌃⌥⇧⌘ (左右は問わない)
local allMods = masks.control | masks.alternate | masks.shift | masks.command

-- keyDown を表示したキー。対応する keyUp も表示するために覚えておく
local pressed = {}

local function modifierNames(flags)
  local names = {}
  for _, modifier in ipairs(modifiers) do
    local name, mask = modifier[1], modifier[2]
    if flags & mask ~= 0 then
      table.insert(names, name)
    end
  end
  return table.concat(names, " ")
end

local function handle(e)
  local code = e:getKeyCode()
  local flags = e:rawFlags()
  local isDown = e:getType() == types.keyDown
  local matched = flags & allMods == allMods

  if isDown and not matched then
    pressed[code] = nil
    return false
  end
  if not isDown and not pressed[code] then
    return false
  end
  pressed[code] = isDown or nil

  local line = string.format("greek: %-4s %s [%s] flags=0x%08x",
    isDown and "down" or "up", hs.keycodes.map[code] or code, modifierNames(flags), flags)
  print(line)
  if isDown then
    hs.alert.show(line)
  end
  return false
end

function M.start()
  M.tap = hs.eventtap.new({ types.keyDown, types.keyUp }, handle)
  M.tap:start()
end

return M

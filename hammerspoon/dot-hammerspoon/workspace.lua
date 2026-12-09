-- 右 Command + キーで AeroSpace のワークスペースに移動する
--
-- hs.hotkey は左右の Command を区別できないので、eventtap で右 Command だけのときを拾う。
-- 左 Command + キーは横取りしないので、アプリのショートカット (例: ⌘S で保存) はそのまま使える。

local M = {}

local event = hs.eventtap.event
local types = event.types
local masks = event.rawFlagMasks
local autorepeat = event.properties.keyboardEventAutorepeat

local aerospace = "/opt/homebrew/bin/aerospace"

-- キー -> ワークスペース
local workspaces = {
  o = "O", -- Microsoft Outlook
  s = "S", -- Slack
  t = "T", -- Microsoft Teams
  u = "U", -- Utility (Hammerspoon)
  z = "Z", -- Zoom
}
for i = 1, 9 do
  workspaces[tostring(i)] = tostring(i)
end

-- 右 Command だけが押されていることを確かめるために見る修飾キー
local checkedMods = masks.deviceLeftCommand | masks.deviceRightCommand
  | masks.deviceLeftControl | masks.deviceRightControl
  | masks.deviceLeftShift | masks.deviceRightShift
  | masks.deviceLeftAlternate | masks.deviceRightAlternate

-- 横取りした keyDown のキー。対応する keyUp も横取りするために覚えておく
local pressed = {}

local function handle(e)
  local code = e:getKeyCode()

  if e:getType() == types.keyUp then
    local wasOurs = pressed[code] ~= nil
    pressed[code] = nil
    return wasOurs
  end

  -- リピートでは何もしないが、アプリにも渡さない
  if e:getProperty(autorepeat) ~= 0 then
    return pressed[code] ~= nil
  end

  if e:rawFlags() & checkedMods ~= masks.deviceRightCommand then
    return false
  end
  local workspace = workspaces[hs.keycodes.map[code]]
  if not workspace then
    return false
  end

  pressed[code] = workspace
  hs.task.new(aerospace, nil, { "workspace", workspace }):start()
  return true
end

function M.start()
  M.tap = hs.eventtap.new({ types.keyDown, types.keyUp }, handle)
  M.tap:start()
end

return M

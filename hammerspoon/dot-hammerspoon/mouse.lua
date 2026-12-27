-- AeroSpace でフォーカスのあるモニターが変わったら、マウス・ポインターを移動先のモニターに移す
--
-- AeroSpace の move-mouse monitor-lazy-center はポインターを毎回モニターの中央に置くので、
-- ディスプレイをまたいで行き来すると元の位置が失われる。
-- ここではモニターごとにポインターの位置を覚えておき、戻ってきたときにその位置へ戻す。
-- 初めて移るモニターでは中央に置く。
--
-- aerospace.toml の on-focused-monitor-changed から hs -c "mouse.onMonitorChanged()" で呼ぶ。

local M = {}

local aerospace = "/opt/homebrew/bin/aerospace"

-- スクリーンの UUID -> ポインターの位置
local saved = {}

local function center(screen)
  local f = screen:fullFrame()
  return { x = f.x + f.w / 2, y = f.y + f.h / 2 }
end

local function move(target)
  local current = hs.mouse.getCurrentScreen()
  -- ポインターがすでに移動先にあるとき (マウスのクリックでモニターを移ったときなど) は動かさない
  if not current or current:getUUID() == target:getUUID() then
    return
  end

  saved[current:getUUID()] = hs.mouse.absolutePosition()
  hs.mouse.absolutePosition(saved[target:getUUID()] or center(target))
end

function M.onMonitorChanged()
  -- %{monitor-appkit-nsscreen-screens-id} は NSScreen.screens の 1 始まりの添字で、
  -- hs.screen.allScreens() の並びと同じ。
  -- モニター名で探すと、同じ機種のモニターが 2 台あるときに区別できない。
  -- hs.execute はメイン・スレッドを止めて eventtap のキー入力を遅らせるので、hs.task で非同期に聞く。
  M.task = hs.task.new(aerospace, function(status, stdout)
    if status ~= 0 then
      return
    end
    local target = hs.screen.allScreens()[tonumber(stdout)]
    if target then
      move(target)
    end
  end, { "list-monitors", "--focused", "--format", "%{monitor-appkit-nsscreen-screens-id}" })
  M.task:start()
end

return M

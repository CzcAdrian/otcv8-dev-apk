-- Execute the Android Lua callback with a deterministic scheduler. No server.
local function noop() end
local pad = {
  pointer = {setMarginTop=noop, setMarginLeft=noop},
  getPosition=function() return {x=10,y=10} end,
  getWidth=function() return 200 end, getHeight=function() return 150 end,
  raise=noop, show=noop, hide=noop, setOpacity=noop,
  isVisible=function() return true end
}
local overlay = {cursor={hide=noop}, keypad=pad, raise=noop, destroy=noop, hide=noop}
local button = {setChecked=noop, isChecked=function() return true end, destroy=noop}
local function add() return button end
local walkEvent, steps = nil, {}
Directions = {North=0,East=1,South=2,West=3,NorthEast=4,SouthEast=5,SouthWest=6,NorthWest=7}
g_app = {isMobile=function() return true end, getOs=function() return 'android' end}
g_ui = {displayUI=function() return overlay end, isMouseGrabbed=function() return false end}
rootWidget = {recursiveGetChildByPos=function(_, p) if p.x >= 10 and p.x < 210 then return pad end end}
g_settings = {getNumber=function(_,default) return default end}
g_game = {isOnline=function() return true end}
modules = {
  client_topmenu={addLeftButton=add, addLeftGameToggleButton=add},
  game_walking={walk=function(dir) table.insert(steps,dir) end}
}
connect, disconnect = noop, noop
function scheduleEvent(callback, delay)
  if delay == 20 then walkEvent = callback end
  return callback
end
function removeEvent(event)
  if walkEvent == event then walkEvent = nil end
end

dofile('modules/client_mobile/mobile.lua')
init()
local contact = g_ui.onAndroidPad
g_ui.onAndroidCancel()
assert(not contact(0, 300, 90) and not walkEvent)
assert(contact(0, 110, 85) and #steps == 0 and walkEvent)
for dir, point in pairs({
  North={110,15}, NorthEast={190,15}, East={190,85}, SouthEast={190,145},
  South={110,145}, SouthWest={20,145}, West={20,85}, NorthWest={20,15}
}) do
  local before = #steps
  contact(1, point[1], point[2])
  walkEvent()
  assert(#steps == before+1 and steps[#steps] == Directions[dir], dir)
end
local before = #steps
contact(2, 0, 0)
contact(2, 0, 0)
contact(1, 190, 85)
assert(not walkEvent and #steps == before)
contact(0, 190, 85)
assert(#steps == before+1 and walkEvent)
offline()
assert(not walkEvent)
terminate()
assert(not g_ui.onAndroidPad and not g_ui.onAndroidCancel)
print('Android pad callback: 8 directions, dead zone, release and logout passed')

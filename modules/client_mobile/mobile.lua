local overlay
local keypad
local touchStart = 0
local updateCursorEvent
local zoomInButton
local zoomOutButton
local keypadButton
local keypadEvent
local keypadMousePos = {x=0.5, y=0.5}
local keypadTicks = 0
local padHeld = false
local android = g_app.getOs() == 'android'

local function stopPad()
  padHeld = false
  removeEvent(keypadEvent)
  keypadEvent = nil
  keypad.pointer:setMarginTop(0)
  keypad.pointer:setMarginLeft(0)
end

-- Android keeps this contact separate from the pointer used for clicks.
local function androidPad(phase, x, y)
  if phase == 2 then
    stopPad()
    return true
  end
  local pos = {x=x, y=y}
  if phase == 0 then
    if not keypad:isVisible() or g_ui.isMouseGrabbed() or
       rootWidget:recursiveGetChildByPos(pos, false) ~= keypad then return false end
    if padHeld then return true end
    padHeld = true
    keypadTicks = 0
  end
  if padHeld then
    onKeypadTouchMove(keypad, pos)
    if phase == 0 then executeWalk() end
  end
  return true
end

function fitPad(height)
  local diameter = math.min(150, math.max(104, height - 240))
  keypad:setHeight(diameter)
  keypad:setImageRect({x=math.floor((200-diameter)/2),y=0,width=diameter,height=diameter})
  return diameter
end

function cycleOpacity()
  local opacity = g_settings.getNumber('classicPadOpacity', 75)
  opacity = opacity >= 100 and 50 or opacity + 25
  g_settings.set('classicPadOpacity', opacity)
  keypad:setOpacity(opacity / 100)
end

-- public functions
function init()
  if not g_app.isMobile() then return end
  overlay = g_ui.displayUI('mobile')
  keypad = overlay.keypad
  keypad:setOpacity(g_settings.getNumber('classicPadOpacity', 75) / 100)
  overlay:raise()
  
  zoomInButton = modules.client_topmenu.addLeftButton('zoomInButton', 'Zoom In', '/images/topbuttons/zoomin', function() g_app.scaleUp() end)
  zoomOutButton = modules.client_topmenu.addLeftButton('zoomOutButton', 'Zoom Out', '/images/topbuttons/zoomout', function() g_app.scaleDown() end)
  keypadButton = modules.client_topmenu.addLeftGameToggleButton('keypadButton', 'Keypad', '/images/topbuttons/keypad', function()
    keypadButton:setChecked(not keypadButton:isChecked())
    if not g_game.isOnline() then
      keypad:setVisible(false)
      return
    end
    if not keypadButton:isChecked() then stopPad() end
    keypad:setVisible(keypadButton:isChecked())
  end)
  keypadButton:setChecked(true)
  
  scheduleEvent(function()
    g_app.scale(5.0)
  end, 10)
  
  connect(overlay, { 
    onMousePress = onMousePress,
    onMouseRelease = onMouseRelease,
    onTouchPress = onMousePress,
    onTouchRelease = onMouseRelease,
    onMouseMove = onMouseMove 
  })
  if android then
    g_ui.onAndroidPad = androidPad
    g_ui.onAndroidCancel = function()
      removeEvent(updateCursorEvent)
      overlay.cursor:hide()
      if modules.game_actionbar then modules.game_actionbar.cancelMobileDrag() end
    end
  else
    connect(keypad, {
      onTouchPress = onKeypadTouchPress,
      onTouchRelease = onKeypadTouchRelease,
      onMouseMove = onKeypadTouchMove
    })
  end
  connect(g_game, { 
    onGameStart = online,
    onGameEnd = offline 
  })
  if g_game.isOnline() then
    online()
  end
end

function terminate()
  if not g_app.isMobile() then return end
  removeEvent(updateCursorEvent)
  removeEvent(keypadEvent)
  keypadEvent = nil
  disconnect(overlay, { 
    onMousePress = onMousePress,
    onMouseRelease = onMouseRelease,
    onTouchPress = onMousePress,
    onTouchRelease = onMouseRelease,
    onMouseMove = onMouseMove 
  })
  if android then
    g_ui.onAndroidCancel = nil
    g_ui.onAndroidPad = nil
    stopPad()
  else
    disconnect(keypad, {
      onTouchPress = onKeypadTouchPress,
      onTouchRelease = onKeypadTouchRelease,
      onMouseMove = onKeypadTouchMove
    })
  end
  disconnect(g_game, { 
    onGameStart = online,
    onGameEnd = offline 
  })
  zoomInButton:destroy()
  zoomOutButton:destroy()
  keypadButton:destroy()
  overlay:destroy()
  overlay = nil
end

function hide()
  stopPad()
  overlay:hide()
end

function show()
  overlay:show()
end

function online()
  if keypadButton:isChecked() then
    keypad:raise()
    keypad:show()
  end
end

function offline()
  stopPad()
  keypad:hide()
end

function onMouseMove(widget, pos, offset)

end

function onMousePress(widget, pos, button)
  overlay:raise()
  if button == MouseTouch then -- touch
    overlay:raise()
    overlay.cursor:show()
    overlay.cursor:setPosition({x=pos.x - 32, y = pos.y - 32})  
    touchStart = g_clock.millis()
    updateCursor()
  else
    overlay.cursor:hide()
    removeEvent(updateCursorEvent)
  end
end

function onMouseRelease(widget, pos, button)
  if button == MouseTouch then
    overlay.cursor:hide()
    removeEvent(updateCursorEvent)
  end
end

function updateCursor()
  removeEvent(updateCursorEvent)
  if not g_mouse.isPressed(MouseTouch) then return end
  local percent = 100 - math.max(0, math.min(100, (g_clock.millis() - touchStart) / 5)) -- 500 ms
  overlay.cursor:setPercent(percent)
  if percent > 0 then
    overlay.cursor:setOpacity(0.5)
    updateCursorEvent = scheduleEvent(updateCursor, 10)
  else
    overlay.cursor:setOpacity(0.8)
  end
end

function onKeypadTouchMove(widget, pos, offset)
  keypadMousePos = {x=(pos.x - widget:getPosition().x) / widget:getWidth(), 
                    y=(pos.y - widget:getPosition().y) / widget:getHeight()}
  return true
end

function onKeypadTouchPress(widget, pos, button)
  if button ~= MouseTouch then return false end
  keypadTicks = 0
  keypadMousePos = {x=(pos.x - widget:getPosition().x) / widget:getWidth(), 
                    y=(pos.y - widget:getPosition().y) / widget:getHeight()}
  executeWalk()
  return true
end

function onKeypadTouchRelease(widget, pos, button)
  if button ~= MouseTouch then return false end
  keypadMousePos = {x=(pos.x - widget:getPosition().x) / widget:getWidth(), 
                    y=(pos.y - widget:getPosition().y) / widget:getHeight()}
  executeWalk()
  removeEvent(keypadEvent)
  keypad.pointer:setMarginTop(0)
  keypad.pointer:setMarginLeft(0)
  return true
end

function executeWalk()
  removeEvent(keypadEvent)
  keypadEvent = nil
  if not modules.game_walking or not keypad:isVisible() or
     (android and not padHeld) or (not android and not g_mouse.isPressed(MouseTouch)) then
    keypad.pointer:setMarginTop(0)
    keypad.pointer:setMarginLeft(0)
    return
  end
  keypadEvent = scheduleEvent(executeWalk, 20)
  keypadMousePos.x = math.min(1, math.max(0, keypadMousePos.x))
  keypadMousePos.y = math.min(1, math.max(0, keypadMousePos.y))
  local angle = math.atan2(keypadMousePos.x - 0.5, keypadMousePos.y - 0.5)
  local radius = keypad:getHeight()/2
  local maxTop = math.abs(math.cos(angle)) * radius
  local marginTop = math.max(-maxTop, math.min(maxTop, (keypadMousePos.y - 0.5) * 2 * radius))
  local maxLeft = math.abs(math.sin(angle)) * radius
  local marginLeft = math.max(-maxLeft, math.min(maxLeft, (keypadMousePos.x - 0.5) * 2 * radius))
  keypad.pointer:setMarginTop(marginTop)
  keypad.pointer:setMarginLeft(marginLeft)
  local dir
  if keypadMousePos.y < 0.3 and keypadMousePos.x < 0.3 then
    dir = Directions.NorthWest     
  elseif keypadMousePos.y < 0.3 and keypadMousePos.x > 0.7 then
    dir = Directions.NorthEast
  elseif keypadMousePos.y > 0.7 and keypadMousePos.x < 0.3 then
    dir = Directions.SouthWest
  elseif keypadMousePos.y > 0.7 and keypadMousePos.x > 0.7 then
    dir = Directions.SouthEast
  end
  if not dir and (math.abs(keypadMousePos.y - 0.5) > 0.1 or math.abs(keypadMousePos.x - 0.5) > 0.1) then
    if math.abs(keypadMousePos.y - 0.5) > math.abs(keypadMousePos.x - 0.5) then
      if keypadMousePos.y < 0.5 then
        dir = Directions.North
      else
        dir = Directions.South
      end
    else
      if keypadMousePos.x < 0.5 then
        dir = Directions.West
      else
        dir = Directions.East
      end    
    end  
  end
  if dir then
    modules.game_walking.walk(dir, keypadTicks)
    if keypadTicks == 0 then
      keypadTicks = 100
    end
  end
end
-- Additional views of live slots. UIItem owns drag/drop and stack splitting.
local window, pending
local function paint(pane, containers)
  local bag = containers[pane.bagId]
  local count = bag and bag:getCapacity() or 0
  local pages = math.max(1, math.ceil(count / 24))
  pane.index = math.min(pages, math.max(1, pane.index))
  pane.choose:setText(bag and (bag:getName() .. ' #' .. bag:getId()) or 'Select open bag')
  pane.up:setEnabled(bag and bag:hasParent() or false)
  pane.page:setText(pane.index .. ' / ' .. pages)
  pane.back:setEnabled(pane.index > 1)
  pane.forward:setEnabled(pane.index < pages)
  for i, cell in ipairs(pane.slots:getChildren()) do
    local slot = (pane.index-1)*24+i-1
    cell:setVisible(slot < count)
    if slot < count then
      cell.position = bag:getSlotPosition(slot)
      cell:setItem(bag:getItem(slot))
      cell:setEnabled(bag:isUnlocked())
    else
      cell:setItem(nil)
    end
  end
end

local function refresh()
  pending = nil
  if not window then return end
  local bags = g_game.getContainers()
  for _, pane in ipairs({window.source, window.destination}) do
    if not bags[pane.bagId] then
      pane.index = 1
      for id in pairs(bags) do
        if id ~= pane.other.bagId then pane.bagId = id break end
      end
    end
    paint(pane, bags)
  end
end

local function queue()
  if window and not pending then pending = scheduleEvent(refresh, 20) end
end

local changes = {onOpen=queue, onClose=queue, onSizeChange=queue, onUpdateItem=queue}

function closeStorage()
  if not window then return end
  disconnect(Container, changes)
  removeEvent(pending)
  pending = nil
  window:destroy()
  window = nil
  modules.client_mobile.show()
end

function openStorage()
  if window then return end
  window = g_ui.displayUI('storage')
  modules.client_mobile.hide()
  for _, pane in ipairs({window.source, window.destination}) do
    pane.other = pane == window.source and window.destination or window.source
    pane.index = 1
    for i=1,24 do
      local cell = g_ui.createWidget('Item', pane.slots)
      cell:setMargin(0)
      cell:setSize({width=40, height=40})
    end
    pane.choose.onClick = function()
      local menu = g_ui.createWidget('PopupMenu')
      for id, bag in pairs(g_game.getContainers()) do
        menu:addOption(bag:getName() .. ' #' .. id, function()
          if not window then return end
          pane.bagId = id
          pane.index = 1
          queue()
        end)
      end
      menu:display(pane.choose:getPosition())
    end
    pane.up.onClick = function()
      local bag = g_game.getContainers()[pane.bagId]
      if bag and bag:hasParent() then g_game.openParent(bag) end
    end
    pane.back.onClick = function() pane.index = pane.index-1 queue() end
    pane.forward.onClick = function() pane.index = pane.index+1 queue() end
    pane.slots.onMouseWheel = function(_, pos, direction)
      if direction == MouseWheelUp then pane.back.onClick() else pane.forward.onClick() end
      return true
    end
  end
  connect(Container, changes)
  refresh()
end

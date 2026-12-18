local hud
local typing = false
function isTyping() return typing end
local rowCount = 0
local notices = {}
local unread = {}
local function alerts()
  return g_settings.getBoolean('classicAlerts', true)
end

local function updateBadge()
  local count = 0
  for _, n in pairs(unread) do count = count + n end
  hud.header.chat:setText(count > 0 and ('Chat ' .. math.min(99, count)) or 'Chat')
  hud.header.bell:setIconColor(alerts() and '#ffdf84' or '#888888')
  hud.header.bell:setTooltip(alerts() and 'Private alerts on' or 'Private alerts off')
end

local function removeNotice(entry)
  for i, active in ipairs(notices) do
    if active == entry then
      table.remove(notices, i)
      removeEvent(entry.timer)
      entry.button:destroy()
      return
    end
  end
end

local function clearNotices()
  while notices[1] do removeNotice(notices[1]) end
end

function read(name)
  if not hud or not name then return end
  unread[name] = nil
  updateBadge()
end

function toggleChat(name)
  if not hud then return end
  local panel = modules.game_interface.getBottomPanel()
  local open = name or panel:getHeight() <= 5
  panel:setHeight(open and math.min(134, math.floor(hud:getHeight() * 0.34)) or 0)
  if open then
    modules.game_console.focusMobileTab(name)
  end
end

function privateMessage(name, message)
  if not hud then return end
  local console = modules.game_console
  if modules.game_interface.isChatVisible() and console.getTab(name) == console.getCurrentTab() then return end
  unread[name] = (unread[name] or 0) + 1
  updateBadge()
  if not alerts() then return end
  if #notices >= 2 then removeNotice(notices[1]) end
  local entry = {button = g_ui.createWidget('ClassicKey', hud.notices)}
  table.insert(notices, entry)
  entry.button:setOpacity(0.75)
  entry.button:setText(name .. ': ' .. message:gsub('[\r\n]', ' '))
  entry.button.onClick = function()
    toggleChat(name)
    removeNotice(entry)
  end
  entry.timer = scheduleEvent(function() removeNotice(entry) end, 5000)
end

local function updateStats()
  local player = g_game.getLocalPlayer()
  if not hud or not player then return end
  local function meter(bar, value, maximum)
    bar:setPercent(maximum > 0 and 100 * value / maximum or 0)
    bar:setText(value .. ' / ' .. maximum)
  end
  meter(hud.vitals.hp, player:getHealth(), player:getMaxHealth())
  meter(hud.vitals.mp, player:getMana(), player:getMaxMana())
  local xp = player:getLevelPercent()
  hud.header.xp:setPercent(xp)
  hud.header.xp:setText('Lv. ' .. player:getLevel() .. '   ' .. xp .. '%')
  local minutes = player:getStamina()
  local cap = math.floor(player:getFreeCapacity())
  local stamina = g_game.getFeature(GamePlayerStamina) and string.format('STA %d:%02d  ', math.floor(minutes/60), minutes%60) or ''
  hud.header.info:setText(stamina .. 'Cap ' .. cap)
  hud.header.info:setColor(cap < 50 and '#ff957c' or '#cce3b0')
end

local stats = {onHealthChange=updateStats, onManaChange=updateStats, onLevelChange=updateStats,
               onFreeCapacityChange=updateStats, onStaminaChange=updateStats}

function selection(creature, targets)
  if not hud then return end
  for i, row in ipairs(hud.rows:getChildren()) do
    local target = targets[i]
    row:setVisible(target ~= nil and i <= rowCount)
    row.target = target
    if target then
      row:setText(target:getName() .. '  ' .. target:getHealthPercent() .. '%')
      row:setColor(target == g_game.getAttackingCreature() and '#ff827c' or
                   target == creature and '#ffcf63' or '#dfdfdf')
    end
  end
  local button = hud.combat.list
  local attacking = creature and creature == g_game.getAttackingCreature()
  button:setText(creature and creature:getName() or 'Battle List')
  button:setColor(attacking and '#ff827c' or '#eacd81')
end

local function menu()
  local popup = g_ui.createWidget('PopupMenu')
  popup:setGameMenu(true)
  local direct = g_settings.getBoolean('classicDirectAttack', false)
  popup:addOption(direct and 'Targets: attack' or 'Targets: select', function()
    g_settings.set('classicDirectAttack', not direct)
  end)
  popup:addOption(modules.game_actionbar.isEditing() and 'Save hotkeys' or 'Edit hotkeys', modules.game_actionbar.toggleEditing)
  popup:addOption('Profiles', function() modules.game_actionbar.profilesMenu(hud.header.menu:getPosition()) end)
  popup:addOption('Backpacks / Depot', openStorage)
  popup:addOption('Battle filters', modules.game_battle.toggle)
  popup:addOption('Classic toolbar', function()
    modules.client_topmenu.toggle()
    modules.game_interface.getRootPanel().gameTopBar:setVisible(modules.client_topmenu.getTopMenu():isVisible())
  end)
  popup:addOption('Console', function() toggleChat() end)
  popup:addOption('Joystick opacity', modules.client_mobile.cycleOpacity)
  popup:addOption('Quest Log', modules.game_questlog.toggle)
  popup:addOption('VIP', modules.game_viplist.toggle)
  popup:addOption('Options', modules.client_options.toggle)
  popup:addOption('Zoom +', function() modules.game_interface.getMapPanel():zoomIn() end)
  popup:addOption('Zoom -', function() modules.game_interface.getMapPanel():zoomOut() end)
  popup:addOption('Logout', function() modules.game_interface.tryLogout(true) end)
  popup:display(hud.header.menu:getPosition())
end

local function chatState(covered, height, restore, text)
  if not hud or height <= 0 then return end
  typing = covered > 0
  local panel = modules.game_interface.getBottomPanel()
  local offset = math.min(hud:getHeight()-52, math.floor(hud:getHeight()*covered/height))
  panel:setMarginBottom(math.max(0, offset))
  if panel:getHeight() > 0 then
    panel:setHeight(math.max(54, math.min(134, math.floor((hud:getHeight()-offset)*0.34))))
  end
  modules.game_interface.getBottomActionPanel():setVisible(covered == 0)
  modules.game_interface.getMapPanel():setMarginBottom(offset)
  if restore then modules.game_console.setTextEditText(text) end
end

-- The fixed height inventory needs 200 logical pixels. In short windows
-- keep one side view at a time without saving a forced close to MiniWindows.
local compact
local function side(key, visible)
  local bag = key == 'bag'
  local widget = bag and modules.game_inventory.inventoryWindow or modules.game_minimap.minimapWindow
  local button = bag and modules.game_inventory.inventoryButton or modules.game_minimap.minimapButton
  if not widget or not button then return end
  if visible then widget:open(true) else widget:close(true) end
  button:setOn(visible)
end

function toggleSide(key)
  local bag = key == 'bag'
  local widget = bag and modules.game_inventory.inventoryWindow or modules.game_minimap.minimapWindow
  local show = not widget:isVisible()
  if compact then
    if show then side(bag and 'map' or 'bag', false) end
    g_settings.set('classicCompactSide', show and key or 'none')
    side(key, show)
  elseif bag then
    modules.game_inventory.toggle()
  else
    modules.game_minimap.toggle()
  end
end

local function online()
  if hud then return end
  local root = modules.game_interface.getRootPanel()
  g_ui.onChatState = chatState
  hud = g_ui.loadUI('hud', root)
  modules.client_topmenu.hide()
  modules.game_stats.hide()
  root.gameTopBar:hide()
  root.gameRightPanels:setMarginTop(32)
  for i=1,3 do
    local row = g_ui.createWidget('ClassicKey', hud.rows)
    row:setHeight(28)
    row:setOpacity(0.87)
    row:hide()
    row.onClick = function()
      if row.target then modules.game_battle.chooseTarget(row.target) end
    end
  end
  hud.rows:setVisible(g_settings.getBoolean('classicBattleRows', true))
  root.gameLeftPanels:setMarginTop(92)
  root.gameBottomPanel:setHeight(0)
  root.gameLeftActions.chat.onClick = function() toggleChat() end
  local function resize()
    local width = hud:getWidth()
    rowCount = math.max(0, math.min(3, math.floor((hud:getHeight()-292)/28)))
    local available = hud:getHeight()-94-rowCount*28
    local height = hud:getHeight()
    if height > 0 then
      local pad = modules.client_mobile.fitPad(height)
      local short = height - pad - 32 < 355
      if short and not compact then
        local key = g_settings.getString('classicCompactSide', 'bag')
        if key ~= 'map' then side('map', false) end
        if key ~= 'bag' then side('bag', false) end
        if key == 'map' or key == 'bag' then side(key, true) end
      end
      compact = short
      root.gameRightPanels:setMarginBottom(pad)
    end
    local space = math.max(120, math.min(320, width - 404))
    hud.vitals.hp:setWidth(math.floor(space/2))
    hud.vitals.mp:setWidth(math.floor(space/2))
    hud.vitals:setWidth(space)
    hud.notices:setWidth(space)
    hud.header.xp:setWidth(math.max(76, width - 499))
    for _, child in ipairs(root.gameLeftActions:getChildren()) do
      child:setHeight(math.max(36, math.min(64, math.floor(available/5))))
    end
  end
  hud.onGeometryChange = resize
  resize()
  hud.header.menu.onClick = menu
  hud.header.chat.onClick = function() toggleChat() end
  hud.header.bell.onClick = function()
    g_settings.set('classicAlerts', not alerts())
    clearNotices()
    updateBadge()
  end
  hud.header.skills.onClick = modules.game_skills.toggle
  hud.header.map.onClick = function() toggleSide('map') end
  hud.header.bag.onClick = function() toggleSide('bag') end
  hud.combat.list.onClick = function()
    if rowCount == 0 then return modules.game_battle.toggle() end
    hud.rows:setVisible(not hud.rows:isVisible())
    g_settings.set('classicBattleRows', hud.rows:isVisible())
  end
  for _, key in ipairs({'previous','attack','next','stop'}) do
    hud.combat[key].onClick = function() modules.game_battle.manualTarget(key) end
  end
  connect(LocalPlayer, stats)
  updateStats()
  updateBadge()
end

local function offline()
  if not hud then return end
  closeStorage()
  chatState(0, 1, false)
  g_ui.onChatState = nil
  disconnect(LocalPlayer, stats)
  clearNotices()
  unread = {}
  modules.game_interface.getRootPanel().gameTopBar:show()
  modules.client_topmenu.show()
  hud:destroy()
  hud = nil
  compact = nil
end

function init()
  if not g_app.isMobile() then return end
  connect(g_game, {onGameStart=online, onGameEnd=offline})
  if g_game.isOnline() then online() end
end

function terminate()
  if not g_app.isMobile() then return end
  disconnect(g_game, {onGameStart=online, onGameEnd=offline})
  offline()
end

-- Named mobile action sets live beside the existing numeric OTC profile.
-- Default continues to use actionbar_v2.json.
local file, store, character
local actions = {previous=true, next=true, attack=true, stop=true, bag=true, map=true, chat=true}

local function persist()
  local content = json.encode(store)
  g_resources.writeFileContents(file, content)
end

function openMobileProfiles()
  file = modules.client_profiles.getSettingsFilePath('mobile-actions.json')
  character = g_game.getCharacterName()
  store = {active={}, profiles={}}
  if g_resources.fileExists(file) then
    local ok, decoded = pcall(json.decode, g_resources.readFileContents(file))
    if not ok or type(decoded) ~= 'table' or type(decoded.active) ~= 'table' or type(decoded.profiles) ~= 'table' then
      store = nil
      displayErrorBox('Profiles', 'Invalid local profile file. Using Default.')
      return
    end
    store = decoded
  end
  local key = store.active[character]
  return key and store.profiles[key]
end

function saveMobileProfile(slots)
  if not store then return false end
  local key = store.active[character]
  if not key or not store.profiles[key] then return false end
  store.profiles[key] = slots
  persist()
  return true
end

local function validName(name)
  return type(name) == 'string' and #name <= 32 and name:find('%S') and
         not name:find('[%c/\\]') and name:lower() ~= 'default'
end

local function slotId(id)
  if type(id) ~= 'string' then return false end
  local n = id:match('^[1-3]%.([1-9]%d?)$')
  return n and tonumber(n) <= 50
end

-- Only allow game identifiers. Never serialize user messages, file paths,
-- spell parameters, local keys, character names or other client settings.
function exportMobile(slots)
  local out, skipped = {}, 0
  for id, slot in pairs(slots) do
    if slotId(id) and type(slot) == 'table' then
      local spell = slot.spellData
      if actions[slot.mobileAction] then
        out[id] = {action=slot.mobileAction}
      elseif slot.type == 3 and type(slot.itemId) == 'number' and type(slot.action) == 'number' then
        out[id] = {item=slot.itemId, use=slot.action}
      elseif slot.type == 2 and spell and (not spell.param or spell.param == '') then
        local known = SpellInfo.Default[spell.name]
        if known and not known.parameter then out[id] = {spell=known.id} end
      end
      if not out[id] and slot.type and slot.type ~= 0 then skipped = skipped+1 end
    end
  end
  return json.encode({version=1, slots=out}), skipped
end

local function only(record, allowed)
  assert(type(record) == 'table')
  for k in pairs(record) do assert(allowed[k]) end
end

local function decodeProfile(text)
  assert(type(text) == 'string' and #text <= 16384)
  local profile = json.decode(text)
  only(profile, {version=true, slots=true})
  assert(profile.version == 1 and type(profile.slots) == 'table')
  local out, items = {}, nil
  for id, slot in pairs(profile.slots) do
    assert(slotId(id) and type(slot) == 'table')
    if slot.action then
      only(slot, {action=true})
      assert(actions[slot.action])
      out[id] = {type=0, mobileAction=slot.action}
    elseif slot.item then
      only(slot, {item=true, use=true})
      assert(type(slot.item)=='number' and slot.item%1==0 and slot.item>100 and slot.item<=65535)
      assert(type(slot.use)=='number' and slot.use%1==0 and slot.use>=1 and slot.use<=5)
      items = items or g_things.getThingTypes(ThingCategoryItem)
      assert(slot.item < #items and g_things.getThingType(slot.item, ThingCategoryItem):getId()==slot.item)
      out[id] = {type=3, itemId=slot.item, action=slot.use}
    else
      only(slot, {spell=true})
      assert(type(slot.spell)=='number')
      for name, data in pairs(SpellInfo.Default) do
        if data.id == slot.spell and not data.parameter then
          local groups = {}
          for group in pairs(data.group) do table.insert(groups, group) end
          out[id] = {type=2, spellData={
            name=name, words=data.words, id=data.id, mana=data.mana, cd=data.exhaustion/1000,
            group=groups, source=SpelllistSettings.Default.iconFile,
            clip=Spells.getImageClip(SpellIcons[data.icon][1], 'Default')}}
          break
        end
      end
      assert(out[id])
    end
  end
  return out
end

function importMobile(text)
  local ok, slots = pcall(decodeProfile, text)
  if ok then return slots end
end

function selectMobileProfile(name)
  if not store or (name and not store.profiles[name]) then return false end
  if isEditing() then toggleEditing() end
  save()
  store.active[character] = name
  persist()
  reloadMobileSlots()
  return true
end

function createMobileProfile(name, slots)
  if not store or not validName(name) or store.profiles[name] then return false end
  store.profiles[name] = json.decode(json.encode(slots or {}))
  return selectMobileProfile(name)
end

local function askName(slots)
  modules.client_textedit.show('', {title='New profile name'}, function(name)
    if not createMobileProfile(name:trim(), slots) then
      displayErrorBox('Profiles', 'Invalid or existing name. Use 1-32 characters.')
    end
  end)
end

function profilesMenu(pos)
  if not store then return end
  local menu = g_ui.createWidget('PopupMenu')
  menu:setGameMenu(true)
  local current = store.active[character]
  menu:addOption((not current and '* ' or '') .. 'Default', function() selectMobileProfile(nil) end)
  for name in pairs(store.profiles) do
    menu:addOption((current == name and '* ' or '') .. name, function() selectMobileProfile(name) end)
  end
  menu:addSeparator()
  menu:addOption('Create', function() askName({}) end)
  menu:addOption('Duplicate', function() askName(currentMobileSlots()) end)
  if current then
    menu:addOption('Rename', function()
      modules.client_textedit.show(current, {title='Rename profile'}, function(name)
        name = name:trim()
        if not validName(name) or store.profiles[name] then return displayErrorBox('Profiles','Invalid or existing name.') end
        save()
        store.profiles[name] = store.profiles[current]
        store.profiles[current] = nil
        for player, key in pairs(store.active) do if key == current then store.active[player] = name end end
        persist()
      end)
    end)
    menu:addOption('Delete', function()
      local box
      local function cancel() box:destroy() end
      local function remove()
        cancel()
        if not store or store.active[character] ~= current then return end
        selectMobileProfile(nil)
        store.profiles[current] = nil
        for player, key in pairs(store.active) do if key == current then store.active[player] = nil end end
        persist()
      end
      box = displayGeneralBox('Profiles', 'Delete ' .. current .. ' for all characters?',
        {{text='Delete',callback=remove},{text='Cancel',callback=cancel}}, nil, cancel)
    end)
  end
  menu:addOption('Export JSON', function()
    local text, skipped = exportMobile(currentMobileSlots())
    modules.client_textedit.show(text, {title='Copy JSON', multiline=true,
      description='Bars 1-3. No text, keys or parameters. Skipped: '..skipped})
  end)
  menu:addOption('Import JSON', function()
    modules.client_textedit.show('', {title='Paste JSON', multiline=true}, function(text)
      local slots = importMobile(text)
      if not slots then return displayErrorBox('Profiles', 'Invalid version, slot or incompatible action.') end
      askName(slots)
    end)
  end)
  menu:display(pos)
end

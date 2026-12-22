-- Minimal WoW Forever (16001) API stubs: enough to load PickyLooter and open loot windows.
-- Smoke scripts set up STUB_LOOT, STUB_ITEMS, STUB_CVARS... and call LOGIN(), then OPEN_LOOT().

-- Only events that exist on Forever: registering an unknown event throws in game and stops the file
-- loading, so the stub does the same. Check an event exists before adding it here.
KNOWN_EVENTS = { ADDON_LOADED = true, PLAYER_LOGIN = true, LOOT_READY = true, LOOT_OPENED = true,
  LOOT_SLOT_CLEARED = true, LOOT_CLOSED = true, GET_ITEM_INFO_RECEIVED = true, ADDON_ACTION_BLOCKED = true,
  ADDON_ACTION_FORBIDDEN = true, PLAYER_ENTERING_WORLD = true, PLAYER_REGEN_ENABLED = true }

local frames = {}
local function stub(name)
  local o = { __name = name }
  return setmetatable(o, { __index = function(t, k)
    return function(self, ...)
      local a = { ... }
      if k == "CreateTexture" or k == "CreateFontString" then return stub(name .. "." .. k) end
      if k == "GetFontString" then
        local fs = rawget(t, "__fs") or stub(name .. ".FontString"); rawset(t, "__fs", fs); return fs
      end
      if k == "GetStringWidth" or k == "GetWidth" then return 40 end
      if k == "GetText" then return rawget(t, "__text") or "" end
      if k == "SetText" then rawset(t, "__text", a[1]); return end
      if k == "IsShown" or k == "IsVisible" then return rawget(t, "__shown") or false end
      if k == "Show" then rawset(t, "__shown", true); return end
      if k == "Hide" then rawset(t, "__shown", false); return end
      if k == "SetShown" then rawset(t, "__shown", a[1] and true or false); return end
      if k == "SetScript" then rawset(t, "__s_" .. a[1], a[2]); return end
      if k == "GetScript" then return rawget(t, "__s_" .. a[1]) end
      if k == "RegisterEvent" then
        if not KNOWN_EVENTS[a[1]] then error("Frame:RegisterEvent(): Attempt to register unknown event \"" .. tostring(a[1]) .. "\"", 2) end
        local ev = rawget(t, "__ev") or {}; ev[a[1]] = true; rawset(t, "__ev", ev); return
      end
      if k == "UnregisterEvent" then local ev = rawget(t, "__ev"); if ev then ev[a[1]] = nil end return end
      if k == "SetChecked" then rawset(t, "__checked", a[1] and true or false); return end
      if k == "GetChecked" then return rawget(t, "__checked") or false end
      if k == "Click" then local fn = rawget(t, "__s_OnClick"); if fn then fn(t, a[1] or "LeftButton") end return end
      return nil
    end
  end })
end

-- Dropdowns: STUB_DROPDOWNS[name] = frame; DROPDOWN_CHOICES(name) runs its menu and returns the buttons.
STUB_DROPDOWNS = {}
UIDropDownMenu_SetWidth = function() end
UIDropDownMenu_Initialize = function(dd, fn) rawset(dd, "__init", fn) end
UIDropDownMenu_CreateInfo = function() return {} end
local ddButtons
UIDropDownMenu_AddButton = function(info) ddButtons[#ddButtons + 1] = info end
UIDropDownMenu_SetText = function(dd, t) rawset(dd, "__text", t) end
CloseDropDownMenus = function() end
function DROPDOWN_CHOICES(name)
  ddButtons = {}
  local dd = STUB_DROPDOWNS[name]
  rawget(dd, "__init")(dd, 1)
  return ddButtons, rawget(dd, "__text")
end

function CreateFrame(kind, name, parent, template)
  local f = stub(name or kind)
  frames[#frames + 1] = f
  if name then _G[name] = f end
  if template == "UICheckButtonTemplate" then rawset(f, "Text", stub((name or kind) .. ".Text")) end
  if template == "UIDropDownMenuTemplate" then STUB_DROPDOWNS[name or kind] = f end
  return f
end

function FIRE(event, ...)
  for _, f in ipairs(frames) do
    local ev, fn = rawget(f, "__ev"), rawget(f, "__s_OnEvent")
    if ev and ev[event] and fn then
      local ok, err = xpcall(fn, debug.traceback, f, event, ...)
      if not ok then print("ERROR in " .. event .. ": " .. err) end
    end
  end
end

-- CALL runs a function and reports a crash; EXPECT checks a condition.
function CALL(label, fn, ...)
  if type(fn) ~= "function" then return print("ERROR " .. label .. ": not a function") end
  local ok, err = xpcall(fn, debug.traceback, ...)
  if not ok then print("ERROR " .. label .. ": " .. err) end
end
function EXPECT(label, cond, detail)
  print((cond and "ok    " or "FAIL  ") .. label .. ((not cond and detail) and (": " .. tostring(detail)) or ""))
end

-- C_Timer: callbacks queue up; RUN_TIMERS() drains them (including ones they add), like time passing.
local timers = {}
C_Timer = { After = function(_, fn) timers[#timers + 1] = fn end }
function RUN_TIMERS()
  local n = 0
  while #timers > 0 and n < 1000 do
    local fn = table.remove(timers, 1); n = n + 1
    local ok, err = xpcall(fn, debug.traceback)
    if not ok then print("ERROR in timer: " .. err) end
  end
end

-- Items: STUB_ITEMS[id] = { quality, price, stack (default 20) }; cached = false makes GetItemInfo return nil.
STUB_ITEMS = {
  [2589] = { quality = 1, price = 13 },  -- Linen Cloth
  [100] = { quality = 0, price = 50 },   -- cheap grey
  [101] = { quality = 0, price = 300 },  -- expensive grey
  [102] = { quality = 0, price = 30 },   -- grey that's only worth it as a stack
  [103] = { quality = 2, price = 5 },    -- green
  [104] = { quality = 0, price = 0 },    -- grey quest item
  [105] = { quality = 0, price = 500, cached = false }, -- grey not in the item cache yet
  [106] = { quality = 0, price = 50, stack = 1 },       -- cheap grey that doesn't stack
}
GetItemInfo = function(link)
  local id = tonumber(tostring(link):match("item:(%d+)") or link)
  local it = id and STUB_ITEMS[id]
  if not it or it.cached == false then return nil end
  return "item" .. id, "|Hitem:" .. id .. "|h[item]|h", it.quality, 1, 1, "", "", it.stack or 20, "", 0, it.price
end
C_Item = { GetItemInfo = GetItemInfo, RequestLoadItemDataByID = function(link) STUB_REQUESTED = link end }

-- Loot window: STUB_LOOT[slot] = { kind = "item"|"money", id, qty, quest, locked }. LootSlot takes the
-- slot (or does nothing when STUB_BLOCK_LOOT) and fires LOOT_SLOT_CLEARED; CloseLoot fires LOOT_CLOSED.
STUB_LOOT, STUB_LOOTED, STUB_CLOSED = {}, {}, false
Enum = { LootSlotType = { None = 0, Item = 1, Money = 2, Currency = 3 } }
GetNumLootItems = function() return #STUB_LOOT end
GetLootSlotType = function(i)
  local s = STUB_LOOT[i]
  if not s or s.taken then return 0 end
  return s.kind == "money" and 2 or 1
end
GetLootSlotInfo = function(i)
  local s = STUB_LOOT[i]
  if not s or s.taken then return nil end
  local it = s.id and STUB_ITEMS[s.id]
  -- The loot window shows quality even when the item cache doesn't have the price yet.
  return "icon", "name", s.qty or (s.kind == "money" and 0 or 1), nil, it and it.quality, s.locked or false,
    s.quest or false, nil, true
end
GetLootSlotLink = function(i)
  local s = STUB_LOOT[i]
  return s and s.id and not s.taken and ("|Hitem:" .. s.id .. "::|h[x]|h") or nil
end
LootSlot = function(i)
  local s = STUB_LOOT[i]
  if not s or s.taken then return end
  STUB_LOOTED[#STUB_LOOTED + 1] = s.kind == "money" and "money" or s.id
  if STUB_HOLD_CLEAR then return end -- e.g. a bind-on-pickup prompt the player hasn't answered
  s.taken = true
  FIRE("LOOT_SLOT_CLEARED", i)
end
CloseLoot = function() STUB_CLOSED = true; FIRE("LOOT_CLOSED") end

-- CVars and modifiers
STUB_CVARS = { autoLootDefault = "0" }
GetCVarBool = function(k) return STUB_CVARS[k] == "1" end
SetCVar = function(k, v) STUB_CVARS[k] = tostring(v) end
STUB_SHIFT = false
IsModifiedClick = function(k) return k == "AUTOLOOTTOGGLE" and STUB_SHIFT end

-- Bags, group, units, skinning
STUB_FREE = 10
C_Container = { GetContainerNumFreeSlots = function(bag) return bag == 0 and STUB_FREE or 0, 0 end }
NUM_BAG_SLOTS = 4
STUB_GROUP, STUB_SKINS, STUB_CORPSE = false, false, nil -- STUB_CORPSE: nil (none), "skinnable", "plain"
IsInGroup = function() return STUB_GROUP end
IsPlayerSpell = function(id) return STUB_SKINS and id == 8613 end
IsSpellKnown = IsPlayerSpell
GetSpellInfo = function() return "Skinning" end
GetNumSkillLines = function() return 0 end
GetSkillLineInfo = function() return nil end
UnitExists = function(u) return u == "target" and STUB_CORPSE ~= nil end
UnitIsDead = UnitExists
UnitIsPlayer = function() return false end
UNIT_SKINNABLE_LEATHER = "Skinnable"

-- The scan tooltip: a dead unit's lines.
local createFrame = CreateFrame
function CreateFrame(kind, name, parent, template)
  local f = createFrame(kind, name, parent, template)
  if kind == "GameTooltip" then
    local lines = {}
    rawset(f, "SetUnit", function()
      for i = #lines, 1, -1 do lines[i] = nil end
      lines[1] = "Wolf"; if STUB_CORPSE == "skinnable" then lines[2] = "Skinnable" end
      for i = 1, 3 do _G[name .. "TextLeft" .. i] = { GetText = function() return lines[i] end } end
    end)
    rawset(f, "NumLines", function() return #lines end)
  end
  return f
end

-- C_TooltipInfo: the same corpse lines, read without a frame. STUB_CORPSE "secret" gives a secret line.
STUB_TIPINFO_CALLS = 0
STUB_SECRET = setmetatable({}, { __eq = function() error("attempt to compare a secret value") end })
issecretvalue = function(v) return v == nil and false or rawequal(v, STUB_SECRET) end
C_TooltipInfo = {
  GetUnit = function()
    STUB_TIPINFO_CALLS = (STUB_TIPINFO_CALLS or 0) + 1
    local lines = { { leftText = "Wolf" } }
    if STUB_CORPSE == "skinnable" then lines[2] = { leftText = "Skinnable" } end
    if STUB_CORPSE == "secret" then lines[2] = { leftText = STUB_SECRET } end
    return { lines = lines }
  end,
}

Settings = {
  RegisterCanvasLayoutCategory = function(panel, n)
    STUB_CATEGORY = { panel = panel, name = n, GetID = function() return 42 end }
    return STUB_CATEGORY
  end,
  RegisterAddOnCategory = function() end,
  OpenToCategory = function(id) STUB_OPENED = id end,
}

SlashCmdList = {}
STUB_CHAT = {}
DEFAULT_CHAT_FRAME = { AddMessage = function(_, msg) STUB_CHAT[#STUB_CHAT + 1] = msg; print("[chat] " .. msg) end }
function CHAT_SINCE(n) return table.concat(STUB_CHAT, " / ", n + 1) end
UIParent = CreateFrame("Frame", "UIParent")
WorldFrame = CreateFrame("Frame", "WorldFrame")
GetCoinTextureString = function(c) return c .. "c" end
debugprofilestop = function() return 0 end
time = os.time
UISpecialFrames = {}
tinsert = table.insert
STUB_COMBAT = false
InCombatLockdown = function() return STUB_COMBAT end
STUB_VERSION = "test" -- a dev build
C_AddOns = { GetAddOnMetadata = function(_, key) return key == "Version" and STUB_VERSION or nil end }

-- Globals PickyLooter checks for on purpose; reading them while they're nil is fine.
local OPTIONAL = { LibStub = true, PickyLooterDB = true, InterfaceOptions_AddCategory = true,
  InterfaceOptionsFrame_OpenToCategory = true, GetAddOnMetadata = true, C_Spell = true,
  STUB_CORPSE = true, STUB_HOLD_CLEAR = true, STUB_REQUESTED = true, STUB_OPENED = true,
  SettingsPanel = true, InterfaceOptionsFrame = true, PickyLooterWhatsNew = true, PickyLooterTour = true }
setmetatable(_G, { __index = function(_, k)
  if OPTIONAL[k] then return nil end
  print("UNDEFINED global read: " .. tostring(k))
end })

function LOAD_ADDON()
  local ns = {}
  for _, f in ipairs(ADDON_FILES) do
    local skip = rawget(_G, "SKIP_FILES") and SKIP_FILES[f.name]
    local chunk, err = load(skip and "" or f.src, "@" .. f.name) -- SKIP_FILES: a file the client didn't load
    if not chunk then
      print("COMPILE ERROR " .. err)
    else
      local ok, e = xpcall(chunk, debug.traceback, ADDON_NAME, ns)
      if not ok then print("LOAD ERROR " .. f.name .. ": " .. e) end
    end
  end
  return ns
end

function LOGIN()
  local ns = LOAD_ADDON()
  FIRE("ADDON_LOADED", ADDON_NAME)
  FIRE("PLAYER_LOGIN")
  RUN_TIMERS()
  return ns
end

-- Opens a loot window: LOOT_READY then LOOT_OPENED, like the client. Timers don't run by themselves.
function OPEN_LOOT(slots, autoLootArg)
  STUB_LOOT, STUB_LOOTED, STUB_CLOSED = slots, {}, false
  FIRE("LOOT_READY", autoLootArg or false)
  FIRE("LOOT_OPENED", autoLootArg or false)
end
function END_LOOT() if not STUB_CLOSED then CloseLoot() end end
function LOOTED(id) for _, x in ipairs(STUB_LOOTED) do if x == id then return true end end return false end
function LOOTED_LIST() local t = {}; for i, x in ipairs(STUB_LOOTED) do t[i] = tostring(x) end return table.concat(t, ",") end
function SLASH(msg) CALL("/picky " .. msg, SlashCmdList.PICKYLOOTER, msg); RUN_TIMERS() end

-- Journal: what the release gate reads (step ids match TESTING.md). Every entry is stamped, and a step
-- counts as seen only when every entry for it was ok.
function JOURNAL_SEEN()
  local seen = {}
  for _, e in ipairs(PickyLooterDB and PickyLooterDB.journal or {}) do
    if e.v ~= "test" or type(e.t) ~= "number" then print("FAIL  journal " .. tostring(e.step) .. " not stamped") end
    if seen[e.step] == nil then seen[e.step] = e.ok else seen[e.step] = seen[e.step] and e.ok end
  end
  return seen
end
function EXPECT_JOURNAL(steps)
  local seen = JOURNAL_SEEN()
  for _, step in ipairs(steps) do EXPECT("journal proves " .. step, seen[step] == true) end
end

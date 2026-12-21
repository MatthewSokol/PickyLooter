-- PickyLooter: auto-loots everything except grey (Poor) stacks worth less than a minimum you set.
-- Money, currency, quest items and anything above grey are always looted; a grey stack is looted when
-- its vendor value (sell price x quantity) is at or above the minimum.
--
-- The client's own Auto Loot takes everything before an addon can choose, so PickyLooter does the
-- auto-looting itself when Blizzard's Auto Loot is off for this loot window. Holding the Auto Loot key
-- (Shift by default) makes the client loot everything, as usual. LootSlot needs no click inside a loot
-- window the player opened (SpeedyAutoLoot does the same on this client); if the client ever blocks it,
-- ADDON_ACTION_BLOCKED says so and PickyLooter stops trying.

local ADDON, ns = ...

-- LagLens defaults: LagLensReports.lua (loaded after this file) replaces them. They keep looting working
-- when that file isn't loaded, e.g. a /reload after an update that added it (TOCs are read at startup).
ns.lag = { windows = 0, passes = 0 }
function ns.LagCount() end
function ns.LagMark() end

ns.DEFAULTS = {
  enabled = true,
  minCopper = 100,        -- 1 silver
  closeWhenDone = true,   -- close the window when only cheap greys are left
  roomSlots = 0,          -- loot every grey while this many bag slots are free (0 = off)
  fullStack = false,      -- value a stackable grey as a full stack (what one bag slot holds)
  report = false,         -- one chat line per corpse with what was left
}
-- Chat logging (db.chatLog: off, basic or verbose) is saved only when the player picks one: off until then.

local GetItemInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo
local SLOT = Enum and Enum.LootSlotType or { None = 0, Item = 1, Money = 2, Currency = 3 }
local WAIT_SECONDS = 1

local db

---------------------------------------------------------------------------------------------------
-- Output, debug and the test journal

function ns.Print(msg, ...)
  if select("#", ...) > 0 then msg = msg:format(...) end
  DEFAULT_CHAT_FRAME:AddMessage("|cff33ff99PickyLooter|r: " .. msg)
end

-- Chat logging: ns.Log("basic", ...) for routine lines, ns.Log("verbose", ...) for why each slot was looted
-- or left. Feature output, warnings and command replies use ns.Print and always show. Every log line is
-- kept (the last 200) and goes to Mechanic's console, whatever the chat level.
local LEVEL = { off = 0, basic = 1, verbose = 2 }
ns.CHAT_LEVELS = { "off", "basic", "verbose" }
local Meta = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata

-- Only a clean release tag (1.2.0 or v1.2.0) is a release; describe output, hashes, @project-version@... are dev.
function ns.IsDevBuild(version)
  if version == nil then version = Meta and Meta(ADDON, "Version") or "" end
  return tostring(version):match("^v?%d+%.%d+%.%d+$") == nil
end
function ns.ChatLevel() local d = ns.DB(); return d and LEVEL[d.chatLog] and d.chatLog or "off" end
function ns.ChatLevelsOffered() return ns.IsDevBuild() or ns.ChatLevel() == "verbose" end -- show Verbose?
function ns.SetChatLevel(level) if LEVEL[level] then ns.DB().chatLog = level end end
-- /picky debug: verbose on, then back to the level saved before it (never to the default).
function ns.ToggleVerbose()
  local db = ns.DB() -- the tour's copy while it runs
  if db.chatLog == "verbose" then db.chatLog = db.chatLogBefore or "basic"
  else db.chatLogBefore, db.chatLog = ns.ChatLevel(), "verbose" end -- an unsaved level is off, not unknown
end
-- Once: an existing install on a dev build with no saved choice keeps basic; an old debug = true becomes
-- verbose. A fresh install (no saved data at ADDON_LOADED) starts at off.
function ns.MigrateChatLevel(fresh)
  if db.chatLogMigrated then return end
  if db.chatLog == nil and db.debug == true then db.chatLog = "verbose"
  elseif db.chatLog == nil and not fresh and ns.IsDevBuild() then db.chatLog = "basic" end
  db.debug, db.chatLogMigrated = nil, true
end

ns.debugBuffer = {}
function ns.Log(level, msg, ...)
  if select("#", ...) > 0 then msg = msg:format(...) end
  local buf = ns.debugBuffer
  buf[#buf + 1] = msg
  if #buf > 200 then table.remove(buf, 1) end
  if ns.OnDebug then ns.OnDebug(msg) end
  if LEVEL[ns.ChatLevel()] >= LEVEL[level] then ns.Print("|cff888888%s|r", msg) end
end
function ns.Dbg(msg, ...) return ns.Log("verbose", msg, ...) end

-- Test journal: release checklist steps proven in game, stamped with this build's version. Counts and
-- kinds only, never item, character or player names. tools/release-check.js reads it.
local GetMetadata = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
function ns.Journal(step, ok, info)
  if not (db and step) or ns.demo then return end -- the tour never writes saved data
  db.journal = db.journal or {}
  local j = db.journal
  j[#j + 1] = { t = time(), v = GetMetadata and GetMetadata(ADDON, "Version") or "?", step = step,
    ok = ok and true or false, info = info }
  while #j > 200 do table.remove(j, 1) end
end

-- Loot steps happen on every corpse: journal each kind once per session, so they don't push out the rest.
local journaled = {}
function ns.JournalOnce(step, ok, info)
  if journaled[step] == ok then return end
  journaled[step] = ok
  ns.Journal(step, ok, info)
end

function ns.Money(copper)
  if GetCoinTextureString then return GetCoinTextureString(copper) end
  return copper .. "c"
end

-- Events this client doesn't have are skipped and listed for the client.events self-test.
ns.missingEvents = {}
function ns.RegisterEvents(frame, events)
  for _, e in ipairs(events) do
    if not pcall(frame.RegisterEvent, frame, e) then ns.missingEvents[e] = true end
  end
end

-- The settings everything reads: while the tour runs (Demo.lua), its in-memory copy, so nothing is saved.
function ns.DB() return ns.demo and ns.demo.db or db end

-- The guard: while the tour runs, PickyLooter takes nothing from a loot window and closes none. Pass and
-- Finish, where every LootSlot and CloseLoot starts, ask it first. quiet: don't say so in chat.
function ns.DemoBlocks(quiet)
  if not ns.demo then return false end
  if not quiet then
    ns.Print("Not in demo mode: auto-looting is paused during the tour. Loot by hand, or end it with " ..
      "|cffffd200/picky demo off|r.")
  end
  return true
end

-- The chat report after a corpse (the tour shows the same line).
function ns.ReportLine(count, value)
  return ("Left %d cheap grey stack(s) (%s)."):format(count, ns.Money(value))
end

---------------------------------------------------------------------------------------------------
-- The rule. s: { kind = "item"|"money"|"currency"|"none", quality, quantity, price (per item; nil if
-- not cached yet), maxStack, locked, quest }. ctx: { minCopper, fullStack, lootAll = reason or nil }.
-- Returns "loot", "skip" or "wait" (price not known yet), a reason for the debug line, and for a skipped
-- grey what is actually on the corpse (price x quantity).

function ns.Decide(s, ctx)
  if s.kind == "none" then return "skip", "empty" end
  if s.locked then return "skip", "locked (roll or not yours)" end
  if s.kind ~= "item" then return "loot", s.kind end
  if s.quest then return "loot", "quest item" end
  if s.quality and s.quality > 0 then return "loot", "above grey" end
  if ctx.lootAll then return "loot", ctx.lootAll end
  if s.quality == nil or s.price == nil then return "wait", "not cached yet" end
  local quantity = s.quantity or 1
  local value = s.price * quantity
  if value >= ctx.minCopper then return "loot", "grey worth " .. value .. "c" end
  -- Full-stack value: a grey that stacks to 20 fills one bag slot with 20 of them, however few dropped.
  local stack = ctx.fullStack and s.maxStack or 1
  if stack > quantity and s.price * stack >= ctx.minCopper then
    return "loot", "grey worth " .. s.price * stack .. "c as a full stack of " .. stack
  end
  return "skip", "cheap grey (" .. value .. "c)", value
end

-- Free slots in general-purpose bags (not quivers, soul or profession bags).
function ns.FreeBagSlots()
  local C, free = C_Container, 0
  for bag = 0, NUM_BAG_SLOTS or 4 do
    local n, family = C.GetContainerNumFreeSlots(bag)
    if (family or 0) == 0 then free = free + (n or 0) end
  end
  return free
end

-- Why every grey should be looted right now, or nil. Skinner rules are added by Skinner.lua.
ns.lootAllRules = {
  function()
    if db.roomSlots > 0 and ns.FreeBagSlots() >= db.roomSlots then return "bag room" end
  end,
}
function ns.LootAllReason()
  for _, rule in ipairs(ns.lootAllRules) do
    local why = rule()
    if why then return why end
  end
end

function ns.ReadSlot(slot)
  local kind = GetLootSlotType(slot)
  local s = { kind = (kind == SLOT.Item and "item") or (kind == SLOT.Money and "money")
    or (kind == SLOT.Currency and "currency") or "none" }
  local _, _, quantity, _, quality, locked, isQuest = GetLootSlotInfo(slot)
  s.quantity, s.quality, s.locked, s.quest = quantity, quality, locked, isQuest
  if s.kind == "item" then
    local link = GetLootSlotLink(slot)
    if link then
      local _, _, q, _, _, _, _, maxStack, _, _, price = GetItemInfo(link)
      s.quality = s.quality or q
      s.price, s.maxStack = price, maxStack
      if price == nil and C_Item and C_Item.RequestLoadItemDataByID then
        pcall(C_Item.RequestLoadItemDataByID, link)
      end
    end
  end
  return s
end

-- Blizzard's Auto Loot takes everything in this window: on by default with the key not held, or off
-- with the Auto Loot key held. LOOT_READY's argument says the same when the client passes it.
function ns.BlizzardAutoLoots(autoLootArg)
  if autoLootArg then return true end
  return GetCVarBool("autoLootDefault") ~= IsModifiedClick("AUTOLOOTTOGGLE")
end

---------------------------------------------------------------------------------------------------
-- One loot window

local state = { open = false, serial = 0, pending = {}, waiting = 0, looted = 0, worthGreys = 0, left = 0,
  leftValue = 0, lockedLeft = 0 }
ns.state = state
function ns.State() return state end

local function PendingCount()
  local n = 0
  for _ in pairs(state.pending) do n = n + 1 end
  return n
end

local function Finish()
  if ns.DemoBlocks(true) then return end
  if state.done or state.passing or state.waiting > 0 or PendingCount() > 0 then return end
  state.done = true
  if state.worthGreys > 0 then ns.JournalOnce("acc-loot-worth", true, state.worthGreys .. " grey stack(s)") end
  if state.left > 0 then
    ns.JournalOnce("acc-skip-cheap", true, state.left .. " left")
    if db.report then ns.Print(ns.ReportLine(state.left, state.leftValue)) end
    if db.closeWhenDone and state.lockedLeft == 0 then
      ns.Log("basic", "Only cheap greys left: closed the loot window.")
      CloseLoot()
    end
  end
end

local function Pass(final)
  if not state.open or state.blocked then return end
  if ns.DemoBlocks(final) then return end
  local ctx = { minCopper = db.minCopper, fullStack = db.fullStack, lootAll = ns.LootAllReason() }
  if ctx.lootAll then ns.JournalOnce("acc-lootall-" .. ctx.lootAll:gsub(" ", "-"), true) end
  state.passing = true -- LootSlot can clear a slot right away; Finish waits for the whole pass
  state.waiting, state.left, state.leftValue, state.lockedLeft = 0, 0, 0, 0
  local read, took = 0, 0 -- for LagLens (LagLensReports.lua)
  for slot = GetNumLootItems(), 1, -1 do
    if not state.pending[slot] then
      read = read + 1
      local s = ns.ReadSlot(slot)
      local action, why, value = ns.Decide(s, ctx)
      if action == "wait" and final then action, why = "loot", "price never arrived: looted to be safe" end
      ns.Dbg("Slot %d (%s, q%s x%s): %s, %s", slot, s.kind, tostring(s.quality), tostring(s.quantity), action, why)
      if action == "loot" then
        state.pending[slot] = true
        state.looted = state.looted + 1
        if why:find("^grey worth") then state.worthGreys = state.worthGreys + 1 end
        if why:find("full stack") then ns.JournalOnce("acc-loot-full-stack", true) end
        took = took + 1
        LootSlot(slot)
        if state.blocked then break end -- ADDON_ACTION_BLOCKED fires inside LootSlot: stop at the first
      elseif action == "wait" then
        state.waiting = state.waiting + 1
      elseif value then
        state.left, state.leftValue = state.left + 1, state.leftValue + value
      elseif s.locked then
        state.lockedLeft = state.lockedLeft + 1
      end
    end
  end
  state.passing = false
  ns.lag.passes = ns.lag.passes + 1
  ns.LagCount("passes", 1)
  ns.LagCount("slots read", read)
  if took > 0 then ns.LagCount("slots looted", took) end
  if state.waiting > 0 then
    ns.LagCount("price waits", state.waiting)
    local serial = state.serial
    C_Timer.After(WAIT_SECONDS, function()
      if state.serial == serial and state.waiting > 0 then Pass(true) end
    end)
  end
  Finish()
end
ns.Pass = Pass

local function OnLootReady(autoLootArg)
  if state.open then return end -- LOOT_READY and LOOT_OPENED both fire; handle the first
  state.open, state.done, state.serial = true, false, state.serial + 1
  state.pending, state.looted, state.worthGreys = {}, 0, 0
  ns.lag.windows = ns.lag.windows + 1
  ns.LagCount("windows", 1)
  if not db.enabled then return ns.Dbg("Loot window: PickyLooter is off") end
  if ns.BlizzardAutoLoots(autoLootArg) then
    ns.Dbg("Loot window: Blizzard Auto Loot takes everything")
    if GetCVarBool("autoLootDefault") and not ns.warnedAutoLoot then
      ns.warnedAutoLoot = true
      ns.JournalOnce("acc-autoloot-warn", true)
      ns.Print("Blizzard's Auto Loot is on and takes everything first, so PickyLooter isn't filtering. " ..
        "To let it choose, turn Auto Loot off in the game's options (Controls). This shows once per session.")
    end
    return
  end
  ns.Dbg("Loot window: %d slot(s)", GetNumLootItems())
  Pass(false)
end

local ev = CreateFrame("Frame")
ns.RegisterEvents(ev, { "ADDON_LOADED", "PLAYER_LOGIN", "LOOT_READY", "LOOT_OPENED", "LOOT_SLOT_CLEARED",
  "LOOT_CLOSED", "GET_ITEM_INFO_RECEIVED", "ADDON_ACTION_BLOCKED", "ADDON_ACTION_FORBIDDEN" })
ev:SetScript("OnEvent", function(_, event, a1)
  if event == "ADDON_LOADED" and a1 == ADDON then
    local fresh = PickyLooterDB == nil
    PickyLooterDB = PickyLooterDB or {}
    db = PickyLooterDB
    ns.freshInstall = fresh -- WhatsNew.lua: the Welcome popup on a fresh install
    for k, v in pairs(ns.DEFAULTS) do if db[k] == nil then db[k] = v end end
    ns.MigrateChatLevel(fresh)
  elseif event == "PLAYER_LOGIN" then
    ns.Journal("smoke-login", true, next(ns.missingEvents) and "missing events" or "all events")
  elseif not db then
    return
  elseif event == "LOOT_READY" or event == "LOOT_OPENED" then
    OnLootReady(a1)
  elseif event == "LOOT_SLOT_CLEARED" then
    if state.pending[a1] then
      state.pending[a1] = nil
      Finish()
    end
  elseif event == "GET_ITEM_INFO_RECEIVED" then
    if state.open and state.waiting > 0 then Pass(false) end
  elseif event == "LOOT_CLOSED" then
    state.open, state.waiting, state.pending = false, 0, {}
  elseif (event == "ADDON_ACTION_BLOCKED" or event == "ADDON_ACTION_FORBIDDEN") and a1 == ADDON then
    if not state.blocked then ns.LagMark("looting blocked by the game") end
    state.blocked = true
    ns.Journal("acc-loot-unblocked", false, event)
    ns.Print("|cffff4040The game blocked PickyLooter's looting (%s).|r Loot by hand for now, and please report it.", event)
  end
end)

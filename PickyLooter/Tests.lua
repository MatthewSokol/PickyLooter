-- Self-tests: /picky test, Mechanic's Tests tab (Mechanic.lua registers ns.tests), and offline in
-- tools/harness.js. They never loot, close windows or change settings or saved data.
-- ns.tests follows MechanicLib's contract: getAll, getCategories, run, runAll, getResult.

local ADDON, ns = ...
local defs, byId, results = {}, {}, {}

local function Add(id, name, category, fn)
  local def = { id = id, name = name, category = category, fn = fn }
  defs[#defs + 1] = def
  byId[id] = def
end

local function Checker()
  local c = { details = {}, failed = 0 }
  function c.eq(label, got, want)
    local ok = got == want
    if not ok then c.failed = c.failed + 1 end
    c.details[#c.details + 1] = { label = label, status = ok and "pass" or "fail",
      value = ok and tostring(got) or ("got " .. tostring(got) .. ", want " .. tostring(want)) }
  end
  function c.warn(label, value) c.details[#c.details + 1] = { label = label, value = value, status = "warn" } end
  function c.result(summary)
    local passed = c.failed == 0
    return passed, passed and summary or (c.failed .. " check(s) failed"), c.details
  end
  return c
end

---------------------------------------------------------------------------------------------------
-- Rules

Add("rules.decide", "Each kind of loot gets the right decision", "Rules", function()
  local c, D = Checker(), ns.Decide
  local ctx = { minCopper = 100 }
  local function act(s, x) return (D(s, x or ctx)) end
  c.eq("money", act({ kind = "money" }), "loot")
  c.eq("currency", act({ kind = "currency" }), "loot")
  c.eq("empty slot", act({ kind = "none" }), "skip")
  c.eq("locked item", act({ kind = "item", quality = 2, locked = true }), "skip")
  c.eq("quest item, grey", act({ kind = "item", quality = 0, quest = true, price = 0 }), "loot")
  c.eq("white, worthless", act({ kind = "item", quality = 1, price = 0, quantity = 1 }), "loot")
  c.eq("green", act({ kind = "item", quality = 2, price = 5 }), "loot")
  c.eq("grey 50c x1", act({ kind = "item", quality = 0, price = 50, quantity = 1 }), "skip")
  c.eq("grey 50c x2 = the minimum", act({ kind = "item", quality = 0, price = 50, quantity = 2 }), "loot")
  c.eq("grey 99c x1", act({ kind = "item", quality = 0, price = 99, quantity = 1 }), "skip")
  c.eq("grey 2s x1", act({ kind = "item", quality = 0, price = 200, quantity = 1 }), "loot")
  c.eq("grey, no sell price", act({ kind = "item", quality = 0, price = 0, quantity = 5 }), "skip")
  c.eq("grey, price not cached", act({ kind = "item", quality = 0, quantity = 1 }), "wait")
  c.eq("quality not known", act({ kind = "item", price = 500 }), "wait")
  c.eq("minimum 0: any grey", act({ kind = "item", quality = 0, price = 0 }, { minCopper = 0 }), "loot")
  local full = { minCopper = 100, fullStack = true }
  c.eq("full stack: 10c x1, stacks to 20", act({ kind = "item", quality = 0, price = 10, quantity = 1, maxStack = 20 }, full), "loot")
  c.eq("full stack: 10c x1, stacks to 5", act({ kind = "item", quality = 0, price = 10, quantity = 1, maxStack = 5 }, full), "skip")
  c.eq("full stack: 50c, doesn't stack", act({ kind = "item", quality = 0, price = 50, quantity = 1, maxStack = 1 }, full), "skip")
  c.eq("full stack: stack size not known", act({ kind = "item", quality = 0, price = 50, quantity = 1 }, full), "skip")
  c.eq("full stack off: 10c x1, stacks to 20", act({ kind = "item", quality = 0, price = 10, quantity = 1, maxStack = 20 }), "skip")
  c.eq("loot-all reason: cheap grey", act({ kind = "item", quality = 0, price = 1 }, { minCopper = 100, lootAll = "x" }), "loot")
  c.eq("loot-all reason: still not locked", act({ kind = "item", quality = 0, locked = true }, { minCopper = 0, lootAll = "x" }), "skip")
  return c.result("Greys below the minimum stay; everything else is looted")
end)

Add("rules.chatlog", "Chat logging levels and release detection", "Rules", function()
  local c, dev = Checker(), ns.IsDevBuild
  c.eq("1.2.0 is a release", dev("1.2.0"), false)
  c.eq("v1.2.0 is a release", dev("v1.2.0"), false)
  for _, v in ipairs({ "v1.2.0-3-gabc1234", "v1.2.0-dirty", "abc1234", "candidate/v1.2.0", "dev", "", "@project-version@" }) do
    c.eq(v == "" and "empty version is dev" or (v .. " is dev"), dev(v), true)
  end
  c.eq("current level is a known one", ns.ChatLevel() == "off" or ns.ChatLevel() == "basic" or ns.ChatLevel() == "verbose", true)
  return c.result("Levels and release detection are right")
end)

Add("rules.money", "Money amounts parse and print", "Rules", function()
  local c, M = Checker(), ns.ParseMoney
  for text, want in pairs({ ["1g 2s 3c"] = 10203, ["1g50s"] = 15000, ["75s"] = 7500, ["20c"] = 20, ["150"] = 150,
      ["0"] = 0, ["2G"] = 20000, ["1s 5c"] = 105 }) do
    c.eq("'" .. text .. "'", M(text), want)
  end
  for _, bad in ipairs({ "", "abc", "1.5s", "5x", "s" }) do c.eq("'" .. bad .. "' is not money", M(bad), nil) end
  c.eq("10203 prints as", ns.MoneyText(10203), "1g 2s 3c")
  c.eq("0 prints as", ns.MoneyText(0), "0c")
  c.eq("5000 prints as", ns.MoneyText(5000), "50s")
  return c.result("Gold, silver and copper all work")
end)

-- The tour's guard: while ns.demo is set (in memory only, put back at once), nothing is looted or closed
-- and the settings everything reads are the tour's copy, never the saved ones.
Add("rules.demo", "The tour never loots or touches saved settings", "Rules", function()
  local c, was = Checker(), ns.demo
  local saved = PickyLooterDB
  c.eq("off: the guard lets looting run", was == nil and ns.DemoBlocks(true) or false, false)
  local copy = { minCopper = 1 }
  ns.demo = { db = copy }
  local blocks, reads = ns.DemoBlocks(true), ns.DB()
  ns.demo = was
  c.eq("on: the guard refuses looting", blocks, true)
  c.eq("on: settings read from the tour's copy", reads == copy and reads ~= saved, true)
  local rows = ns.DemoJudge({ minCopper = 100 })
  local looted, left = 0, 0
  for _, r in ipairs(rows) do if r.action == "loot" then looted = looted + 1 else left = left + 1 end end
  c.eq("made-up corpse at 1s: looted", looted, 5)
  c.eq("made-up corpse at 1s: left", left, 2)
  c.eq("made-up corpse, full stack: left", select(2, ns.DemoJudge({ minCopper = 100, fullStack = true })), 1)
  c.eq("made-up corpse, bag room: left", select(2, ns.DemoJudge({ minCopper = 100 }, "bag room")), 0)
  return c.result("The tour can't loot or save")
end)

-- The demo corpse holds real items (wow-mod-dev demo rules): each has an item id and an icon, the stack
-- story holds (slot 6 cheap but worth a full stack, slot 7 cheap and not stackable), and where this client
-- has the item cached its quality, stack size and sell price match. Reads item data only, never bags.
Add("rules.demoitems", "The demo corpse holds real items", "Rules", function()
  local c = Checker()
  local GII = (C_Item and C_Item.GetItemInfo) or GetItemInfo
  for i, s in ipairs(ns.DEMO_CORPSE) do
    c.eq("slot " .. i .. " has an icon", type(s.icon) == "string" and s.icon:find("^Interface\\Icons\\") ~= nil, true)
    if s.kind == "item" then
      c.eq("slot " .. i .. " is a real item id", type(s.id) == "number" and s.id > 0, true)
      local _, _, q, _, _, _, _, stack, _, _, price = GII(s.id)
      if q ~= nil then
        c.eq("slot " .. i .. " quality as the game has it", q, s.quality)
        c.eq("slot " .. i .. " stack size as the game has it", stack, s.maxStack)
        c.eq("slot " .. i .. " sell price as the game has it", price, s.price)
      end
    end
  end
  local six, seven = ns.DEMO_CORPSE[6], ns.DEMO_CORPSE[7]
  c.eq("slot 6: cheap, worth a full stack", six.price * six.quantity < 100 and six.price * six.maxStack >= 100, true)
  c.eq("slot 7: cheap, doesn't stack", seven.price < 100 and seven.maxStack == 1, true)
  return c.result("Real items, and the stack story holds")
end)

Add("rules.whatsnew", "What's new highlights are well formed", "Rules", function()
  local c, prev = Checker(), nil
  for i, e in ipairs(ns.WhatsNew) do
    c.eq("entry " .. i .. " version is X.Y.Z", tostring(e.v):match("^%d+%.%d+%.%d+$") ~= nil, true)
    if prev then c.eq(e.v .. " older than " .. prev, ns.VersionNewer(prev, e.v), true) end
    for j, line in ipairs(e) do c.eq(e.v .. " line " .. j .. " fits (90)", #line <= 90, true) end
    prev = e.v
  end
  local running = ns.RunningVersion()
  c.eq("newest not newer than this build", ns.VersionNewer(ns.WhatsNew[1].v, running), false)
  c.eq("1.2.0 newer than 1.1.9", ns.VersionNewer("1.2.0", "1.1.9"), true)
  c.eq("1.10.0 newer than 1.9.0", ns.VersionNewer("1.10.0", "1.9.0"), true)
  c.eq("same is not newer", ns.VersionNewer("1.2.0", "1.2.0"), false)
  return c.result("Highlights are in order")
end)

---------------------------------------------------------------------------------------------------
-- Client: what this game version has

Add("client.api", "Loot API this addon calls exists", "Client", function()
  local c = Checker()
  for _, name in ipairs({ "GetNumLootItems", "GetLootSlotType", "GetLootSlotInfo", "GetLootSlotLink", "LootSlot",
      "CloseLoot", "GetCVarBool", "IsModifiedClick", "IsInGroup", "UnitExists", "UnitIsDead", "UnitIsPlayer" }) do
    c.eq(name, type(_G[name]), "function")
  end
  c.eq("GetItemInfo", type((C_Item and C_Item.GetItemInfo) or GetItemInfo), "function")
  c.eq("C_Container.GetContainerNumFreeSlots", type(C_Container and C_Container.GetContainerNumFreeSlots), "function")
  c.eq("C_Timer.After", type(C_Timer and C_Timer.After), "function")
  c.eq("UIDropDownMenu_Initialize", type(UIDropDownMenu_Initialize), "function")
  if not (Enum and Enum.LootSlotType) then c.warn("Enum.LootSlotType", "missing: using 0-3") end
  local tipInfo = rawget(_G, "C_TooltipInfo")
  if not (tipInfo and tipInfo.GetUnit) then c.warn("C_TooltipInfo.GetUnit", "missing: skinnable check uses a scan tooltip") end
  if not UNIT_SKINNABLE_LEATHER then c.warn("UNIT_SKINNABLE_LEATHER", "missing: every corpse counts as skinnable") end
  if not (IsPlayerSpell or IsSpellKnown or GetSkillLineInfo) then c.warn("Skinning detection", "no API: skinSelf can't work") end
  return c.result("Everything is there")
end)

Add("client.events", "Every event registered exists on this client", "Client", function()
  local c, missing = Checker(), {}
  for e in pairs(ns.missingEvents) do missing[#missing + 1] = e end
  table.sort(missing)
  c.eq("missing events", table.concat(missing, ", "), "")
  return c.result("All events registered")
end)

Add("client.price", "Sell prices can be read", "Client", function()
  local c = Checker()
  local GII = (C_Item and C_Item.GetItemInfo) or GetItemInfo
  local price = select(11, GII(2589)) -- Linen Cloth, in every client's item cache sooner or later
  if price == nil then c.warn("Linen Cloth", "not cached yet: run the test again") else c.eq("Linen Cloth sells", price > 0, true) end
  c.eq("free bag slots", type(ns.FreeBagSlots()), "number")
  c.eq("knows Skinning reads", type(ns.KnowsSkinning()), "boolean")
  return c.result("Prices and bag space read fine")
end)

Add("client.laglens", "LagLens reports are small and plain", "Client", function()
  local c = Checker()
  local s, keys, plain, LL = ns.LagState(), 0, true, rawget(_G, "LagLens")
  for k, v in pairs(s) do
    keys = keys + 1
    local t = type(v)
    if type(k) ~= "string" or not (t == "number" or t == "boolean" or (t == "string" and #v <= 40)) then plain = false end
  end
  c.eq("state has at most 20 keys", keys <= 20, true)
  c.eq("state holds only numbers, booleans and short strings", plain, true)
  if not LL then c.warn("LagLens", "not loaded: the reports do nothing")
  else
    c.eq("LagLens.Count", type(LL.Count), "function")
    c.eq("LagLens.Provide", type(LL.Provide), "function")
  end
  return c.result(LL and "Reporting to LagLens" or "Ready for LagLens")
end)

---------------------------------------------------------------------------------------------------
-- Environment

Add("env.settings", "Saved settings are valid", "Environment", function()
  local c, db = Checker(), ns.DB()
  for key, want in pairs(ns.DEFAULTS) do c.eq(key .. " type", type(db[key]), type(want)) end
  c.eq("minimum is 0 or more", db.minCopper >= 0, true)
  c.eq("room slots is 0 or more", db.roomSlots >= 0, true)
  c.eq("settings panel registered", ns.Category() ~= nil, true)
  if GetCVarBool("autoLootDefault") then c.warn("Blizzard Auto Loot", "on: it loots everything first, so PickyLooter waits") end
  return c.result("Settings look right")
end)

---------------------------------------------------------------------------------------------------
-- Runner

local clock = debugprofilestop or function() return 0 end
local function Run(id)
  local def = byId[id]
  if not def then return nil end
  local start = clock()
  local ok, passed, message, details = pcall(def.fn)
  if not ok then passed, message, details = false, "Error: " .. tostring(passed), nil end
  local r = { passed = passed, message = message, details = details, duration = (clock() - start) / 1000 }
  results[id] = r
  return r
end

ns.tests = {
  getAll = function()
    local list = {}
    for i, d in ipairs(defs) do list[i] = { id = d.id, name = d.name, category = d.category } end
    return list
  end,
  getCategories = function() return { "Rules", "Client", "Environment" } end,
  run = Run,
  runAll = function()
    local passed = 0
    for _, d in ipairs(defs) do if Run(d.id).passed then passed = passed + 1 end end
    return passed, #defs
  end,
  getResult = function(id) return results[id] end,
}

function ns.RunTests()
  local passed, failed = 0, 0
  for _, d in ipairs(defs) do
    local r = Run(d.id)
    if r.passed then passed = passed + 1 else
      failed = failed + 1
      ns.Print("|cffff4040FAIL|r %s: %s", d.name, tostring(r.message))
      for _, row in ipairs(r.details or {}) do
        if row.status == "fail" then ns.Print("    %s: %s", row.label, tostring(row.value)) end
      end
    end
    for _, row in ipairs(r.details or {}) do
      if row.status == "warn" then ns.Print("|cffffcc00note|r %s: %s", row.label, tostring(row.value)) end
    end
  end
  ns.Print("Self-test: %d passed, %d failed.%s", passed, failed, failed == 0 and " |cff33ff99All good.|r" or "")
  ns.Journal("smoke-selftest", failed == 0, passed .. "/" .. #defs)
  return failed == 0, passed, failed
end

-- Run quietly a few seconds after every login, so the journal always has a result.
local login = CreateFrame("Frame")
login:RegisterEvent("PLAYER_LOGIN")
login:SetScript("OnEvent", function(self)
  self:UnregisterEvent("PLAYER_LOGIN")
  C_Timer.After(3, function()
    local passed, total = ns.tests.runAll()
    ns.Journal("smoke-selftest", passed == total, passed .. "/" .. total)
  end)
end)

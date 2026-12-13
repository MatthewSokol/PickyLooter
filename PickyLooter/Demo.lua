-- The demo tour (/picky demo): a made-up corpse judged by the real rule (ns.Decide) in chat, beside
-- PickyLooter's real settings window, one step per feature, with a small tour panel (Back, Next,
-- End tour). While it runs, ns.demo.db is an in-memory copy of the settings that the window and
-- /picky read and change instead of yours (ns.DB, Core.lua), and the guard (ns.DemoBlocks) stops
-- PickyLooter looting or closing any loot window. The tour explains auto-looting; it never loots.
-- Nothing of it is saved: /reload or logging out ends it. The corpse holds real Classic items (name,
-- icon, quality, stack size and sell price as the game has them) but never reads the player's own
-- items, and no demo frame shows a game tooltip for them (wow-mod-dev demo rules).
local _, ns = ...

-- The made-up corpse: what ns.ReadSlot would read from a loot window. Real Classic items (id, quality,
-- sell price per item in copper, max stack, icon: Wowhead Classic tooltip data, 2026-12-13). Slot 6 must
-- stay a cheap grey that stacks (looted only as a full stack) and slot 7 a cheap grey that doesn't.
local CORPSE = {
  { label = "Money (1s 20c)", kind = "money", icon = "Interface\\Icons\\INV_Misc_Coin_02" },
  { label = "Linen Cloth x2 (white)", kind = "item", id = 2589, quality = 1, quantity = 2, price = 13, maxStack = 20,
    icon = "Interface\\Icons\\INV_Fabric_Linen_01" },
  { label = "Prairie Wolf Heart (quest item)", kind = "item", id = 4804, quality = 1, quantity = 1, price = 0, maxStack = 1,
    quest = true, icon = "Interface\\Icons\\INV_Misc_Organ_01" },
  { label = "Worn Mail Vest", kind = "item", id = 1737, quality = 0, quantity = 1, price = 139, maxStack = 1,
    icon = "Interface\\Icons\\INV_Chest_Chain" },
  { label = "Chipped Boar Tusk x3", kind = "item", id = 771, quality = 0, quantity = 3, price = 38, maxStack = 5,
    icon = "Interface\\Icons\\INV_Misc_Bone_04" },
  { label = "Broken Tooth", kind = "item", id = 1222, quality = 0, quantity = 1, price = 14, maxStack = 10,
    icon = "Interface\\Icons\\INV_Misc_Bone_08" },
  { label = "Feeble Sword", kind = "item", id = 1413, quality = 0, quantity = 1, price = 55, maxStack = 1,
    icon = "Interface\\Icons\\INV_Sword_04" },
}
ns.DEMO_CORPSE = CORPSE
local FREE_SLOTS = 14 -- the made-up character's free bag slots

local function Say(msg) ns.Print("|cffffd200Tour:|r " .. msg) end -- always prints: the player asked

-- What the real rule does with the made-up corpse under the tour's settings. lootAll: the reason a
-- loot-all rule would give (bag room, skinner), as ns.LootAllReason does in play.
function ns.DemoJudge(db, lootAll)
  local ctx = { minCopper = db.minCopper, fullStack = db.fullStack, lootAll = lootAll }
  local rows, left, leftValue = {}, 0, 0
  for _, s in ipairs(CORPSE) do
    local action, why, value = ns.Decide(s, ctx)
    rows[#rows + 1] = { s = s, action = action, why = why }
    if action ~= "loot" and value then left, leftValue = left + 1, leftValue + value end
  end
  return rows, left, leftValue
end

local function ShowCorpse(lootAll)
  local db = ns.DB()
  local rows, left, leftValue = ns.DemoJudge(db, lootAll)
  Say("A made-up wolf corpse, minimum " .. ns.MoneyText(db.minCopper) .. ":")
  for _, r in ipairs(rows) do
    local s = r.s
    local each = s.quality == 0 and (" |cff888888(grey, " .. ns.MoneyText(s.price) .. " each)|r") or ""
    if r.action == "loot" then print("   |cff33ff99looted|r " .. s.label .. each)
    else print("   |cff888888left|r " .. s.label .. each) end
  end
  if left > 0 then
    if db.report then Say("The chat report says: " .. ns.ReportLine(left, leftValue)) end
    Say(db.closeWhenDone and "Only cheap greys left, so the loot window closes." or "The loot window stays open.")
  else
    Say("Nothing left on it.")
  end
end

-- Each step: the settings it stages in the tour's copy, its 1-3 lines (panel and chat), then what it
-- shows in chat.
local STEPS = {
  { key = "picky", title = "Only greys worth your minimum", set = { fullStack = false, roomSlots = 0 },
    show = function() ShowCorpse() end, lines = {
      "Money, quest items and anything better than grey are always looted.",
      "A grey is looted when its stack sells for at least the minimum: 3 Chipped Boar Tusks at 38c are 1s 14c.",
      "Change the minimum in the window (press Enter), then type /picky demo picky." } },
  { key = "leftover", title = "What's left on the corpse",
    set = { fullStack = false, roomSlots = 0, closeWhenDone = false },
    show = function() ns.DemoLootPlay() end, lines = {
      "A stand-in loot window (marked DEMO) plays it out: PickyLooter takes each slot worth having.",
      "With \"close the window\" off, the window stays open: only the cheap greys are left.",
      "At chat logging verbose (/picky log verbose), each slot gets a line saying why." } },
  { key = "stack", title = "Value greys by a full stack", set = { fullStack = true, roomSlots = 0 },
    show = function() ShowCorpse() end, lines = {
      "\"Value stackable greys as a full stack\" is now ticked (/picky stack on).",
      "One Broken Tooth is 14c, but a bag slot holds 10 of them (1s 40c): now it's looted.",
      "A Feeble Sword doesn't stack, so it still stays." } },
  { key = "close", title = "Cheap greys stay on the corpse", set = { report = true, closeWhenDone = true },
    show = function() ShowCorpse() end, lines = {
      "When only cheap greys are left, the loot window closes for you.",
      "The corpse keeps them; loot it again and only the cheap greys are there.",
      "\"Say in chat how many cheap greys were left\" adds the line below." } },
  { key = "room", title = "Loot everything while bags have room", set = { roomSlots = 10 },
    show = function() ShowCorpse(FREE_SLOTS >= 10 and "bag room" or nil) end, lines = {
      "\"Loot every grey while at least this many bag slots are free\" is 10 here (/picky room 10).",
      "This made-up character has " .. FREE_SLOTS .. " free slots, so every grey comes along.",
      "Below 10 free slots, the minimum applies again." } },
  { key = "skin", title = "Skinners get empty corpses", set = { roomSlots = 0, skinSelf = true },
    show = function() ShowCorpse("skinner self") end, lines = {
      "A corpse can only be skinned once it's empty.",
      "If you know Skinning (or tick the group option while a skinner is with you), every grey on a "
        .. "skinnable corpse is looted.",
      "This made-up wolf is skinnable, so it's emptied." } },
  { key = "autoloot", title = "Blizzard's Auto Loot stays off", lines = {
      "PickyLooter does the looting itself, so turn Blizzard's Auto Loot off (game options, Controls).",
      "It never changes that setting for you. The window's \"Blizzard's Auto Loot\" line shows yours.",
      "Hold Shift while looting to take everything, the usual way." } },
  { key = "start", title = "Your turn", lines = {
      "That's the tour. Turn Blizzard's Auto Loot off, then loot as usual.",
      "Set your minimum in this window or with /picky min 50s; /picky help lists the rest.",
      "Replay the tour any time: /picky demo." } },
}
ns.DEMO_STEPS = STEPS

-- The settings window the steps show: Blizzard's (newer clients) or the older Interface Options.
local function Host()
  for _, f in ipairs({ SettingsPanel, InterfaceOptionsFrame }) do
    if f and f.IsShown and f:IsShown() then return f end
  end
end

-- The tour panel (wow-mod-dev demo.md section 2): a small framed panel beside the settings window's
-- right edge, moving with it (top center when it isn't open), draggable anywhere.
local panel, step, farthest
local function BuildPanel()
  local ok, f = pcall(CreateFrame, "Frame", "PickyLooterTour", UIParent, "BasicFrameTemplateWithInset")
  if not ok then f = CreateFrame("Frame", "PickyLooterTour", UIParent) end
  f:SetWidth(300)
  f:SetFrameStrata("DIALOG")
  f:EnableMouse(true)
  f:SetMovable(true)
  f:RegisterForDrag("LeftButton")
  f:SetScript("OnDragStart", function() f.dragged = true; f:StartMoving() end)
  f:SetScript("OnDragStop", function() f:StopMovingOrSizing() end)
  if type(f.CloseButton) == "table" then f.CloseButton:SetScript("OnClick", function() ns.DemoEnd() end) end
  local title = type(f.TitleText) == "table" and f.TitleText or f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  if title ~= f.TitleText then title:SetPoint("TOP", 0, -6) end
  title:SetText("PickyLooter tour")
  f.mark = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  f.mark:SetPoint("TOPLEFT", 14, -30)
  f.mark:SetText("|cffff3333DEMO|r")
  f.count = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  f.count:SetPoint("TOPRIGHT", -14, -31)
  f.heading = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  f.heading:SetPoint("TOPLEFT", 14, -50)
  f.heading:SetWidth(272)
  f.heading:SetJustifyH("LEFT")
  f.text = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  f.text:SetPoint("TOPLEFT", f.heading, "BOTTOMLEFT", 0, -6)
  f.text:SetWidth(272)
  f.text:SetJustifyH("LEFT")
  f.text:SetSpacing(3)
  local function Button(text, x, onClick)
    local b = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    b:SetSize(86, 22)
    b:SetPoint("BOTTOMLEFT", x, 12)
    b:SetText(text)
    b:SetScript("OnClick", onClick)
    return b
  end
  f.back = Button("Back", 12, function() ns.DemoGo(step - 1) end)
  f.next = Button("Next", 107, function() ns.DemoGo(step + 1) end)
  Button("End tour", 202, function() ns.DemoEnd() end)
  return f
end

local function Place()
  if panel.dragged then return end
  panel:ClearAllPoints()
  local host = Host()
  if host then panel:SetPoint("TOPLEFT", host, "TOPRIGHT", 4, 0)
  else panel:SetPoint("TOP", UIParent, "TOP", 0, -80) end
end

function ns.DemoGo(i)
  if i < 1 or i > #STEPS then return end
  if not ns.demo then
    local copy = {}
    for k, v in pairs(ns.DB()) do if type(v) ~= "table" then copy[k] = v end end
    copy.minCopper, copy.closeWhenDone, copy.report, copy.skinParty = 100, true, false, false
    ns.demo = { db = copy }
    farthest = 0
    Say("A made-up corpse in chat and made-up settings in PickyLooter's window, marked DEMO. "
      .. "Nothing is saved, nothing is looted, and /reload ends it.")
  end
  if ns.DemoLootHide then ns.DemoLootHide() end
  step = i
  farthest = math.max(farthest, i)
  local s = STEPS[i]
  for k, v in pairs(s.set or {}) do ns.demo.db[k] = v end
  ns.OpenSettings()
  if ns.RefreshPanel then ns.RefreshPanel() end
  panel = panel or BuildPanel()
  panel.mark:SetShown(not ns.demoShots)
  panel.count:SetText(i .. "/" .. #STEPS)
  panel.heading:SetText(s.title)
  panel.text:SetText(table.concat(s.lines, "\n"))
  panel:SetHeight(50 + (panel.heading:GetStringHeight() or 14) + 6 + (panel.text:GetStringHeight() or 60) + 46)
  panel.back:SetEnabled(i > 1)
  panel.next:SetEnabled(i < #STEPS)
  Place()
  panel:Show()
  Say("|cffffffff" .. i .. "/" .. #STEPS .. " " .. s.title .. "|r")
  for _, line in ipairs(s.lines) do Say(line) end
  if s.show then s.show() end
end

function ns.DemoEnd()
  if not ns.demo then return end
  ns.demo = nil
  if panel then panel:Hide() end
  if ns.DemoLootHide then ns.DemoLootHide() end
  if ns.RefreshPanel then ns.RefreshPanel() end
  Say("Ended: your own settings are back, and PickyLooter loots again.")
  -- Only a finished tour proves 2.2.17.2; ending early (say, after one step for a screenshot) is no failure.
  if farthest == #STEPS then ns.Journal("acc-demo-tour", true, farthest .. "/" .. #STEPS .. " steps") end
end

-- /picky demo [next|back|off|list|<step>|shots]
function ns.DemoCommand(arg)
  if arg == "" or arg == "start" then ns.DemoGo(1)
  elseif arg == "next" then if ns.demo then ns.DemoGo(step + 1) else ns.DemoGo(1) end
  elseif arg == "back" then if ns.demo then ns.DemoGo(step - 1) end
  elseif arg == "off" or arg == "end" or arg == "stop" then ns.DemoEnd()
  elseif arg == "shots" then
    if ns.DemoShotsToggle then ns.DemoShotsToggle() else ns.Print("Screenshot mode is only in dev builds.") end
  elseif arg == "list" then
    for i, s in ipairs(STEPS) do ns.Print(i .. ". " .. s.key .. " - " .. s.title) end
  else
    for i, s in ipairs(STEPS) do
      if s.key == arg then ns.DemoGo(i) return end
    end
    ns.Print("|cffffd200/picky demo|r, then next, back, off, list, or a step: picky, leftover, stack, close, room, skin, autoloot, start")
  end
end

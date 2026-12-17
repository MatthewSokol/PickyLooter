-- /picky and the settings panel (Esc > Options > AddOns > PickyLooter).

local ADDON, ns = ...
local P = ns.Print

-- "1g 2s 3c", "1g50s", "75s", "20c", or a bare number of copper. nil when it isn't money.
function ns.ParseMoney(text)
  text = (text or ""):lower():gsub("%s+", "")
  if text == "" then return nil end
  if text:match("^%d+$") then return tonumber(text) end
  local total, rest = 0, text
  for _, unit in ipairs({ { "g", 10000 }, { "s", 100 }, { "c", 1 } }) do
    local n, after = rest:match("^(%d+)" .. unit[1] .. "(.*)$")
    if n then total, rest = total + tonumber(n) * unit[2], after end
  end
  if rest ~= "" or total == 0 and not text:match("^0") then return nil end
  return total
end

local function OnOff(v) return v and "|cff33ff99on|r" or "|cffff4040off|r" end

local function Status()
  local db = ns.DB()
  if ns.demo then P("|cffff3333DEMO:|r the tour's made-up settings (|cffffd200/picky demo off|r ends it).") end
  P("%s. Loots grey stacks worth at least %s; money, quest items and better than grey always.",
    OnOff(db.enabled), ns.Money(db.minCopper))
  P("Value stackable greys as a full stack: %s.", OnOff(db.fullStack))
  P("Close when only cheap greys are left: %s. Report what's left: %s.", OnOff(db.closeWhenDone), OnOff(db.report))
  P("Bag room: %s. Skinnable corpses: when I skin %s (Skinning %s), with a group skinner %s.",
    db.roomSlots > 0 and ("every grey while " .. db.roomSlots .. " bag slots are free") or OnOff(false),
    OnOff(db.skinSelf), ns.KnowsSkinning() and "known" or "not known", OnOff(db.skinParty))
  P("Chat logging: %s.", ns.ChatLevel())
  P("Blizzard Auto Loot: %s%s", OnOff(GetCVarBool("autoLootDefault")),
    GetCVarBool("autoLootDefault") and " (it takes everything first, so PickyLooter waits; turn it off in the game's options, Controls)"
    or " (good: PickyLooter auto-loots)")
end

local TOGGLES = { on = "enabled", stack = "fullStack", close = "closeWhenDone", report = "report", skin = "skinSelf",
  party = "skinParty" }

local function Help()
  P("|cffffd200/picky|r status · |cffffd200on||off|r · |cffffd200min 1g 2s 3c|r (or 50s, 75c)")
  P("|cffffd200stack on||off|r (value greys as a full stack) · |cffffd200close on||off|r · |cffffd200report on||off|r · |cffffd200room <slots>||off|r")
  P("|cffffd200skin on||off|r (you skin) · |cffffd200party on||off|r (a group member skins)")
  P("|cffffd200log off||basic||verbose|r (chat logging) · |cffffd200debug|r (verbose on/off) · |cffffd200test|r")
  P("|cffffd200/picky settings|r (or |cffffd200options|r) opens the settings. |cffffd200/picky|r alone shows the status.")
  P("|cffffd200demo|r a two-minute tour of every feature · |cffffd200whatsnew|r what's new in this version")
end

function ns.Slash(msg)
  local db = ns.DB()
  local cmd, rest = (msg or ""):lower():match("^%s*(%S*)%s*(.-)%s*$")
  if cmd == "" or cmd == "status" then return Status() end
  if cmd == "help" or cmd == "?" then return Help() end
  if cmd == "demo" then return ns.DemoCommand(rest) end
  if cmd == "whatsnew" then return ns.WhatsNewCommand() end
  if cmd == "on" or cmd == "off" then
    db.enabled = cmd == "on"; P("PickyLooter is %s.", OnOff(db.enabled))
  elseif cmd == "min" then
    local c = ns.ParseMoney(rest)
    if not c then return P("Give an amount, like |cffffd200/picky min 1s 50c|r or |cffffd200/picky min 2g|r.") end
    db.minCopper = c; P("Grey stacks worth at least %s are looted.", ns.Money(c))
  elseif cmd == "room" then
    local n = rest == "off" and 0 or tonumber(rest)
    if not n or n < 0 then return P("Give a number of free bag slots, or off.") end
    db.roomSlots = math.floor(n)
    P(n > 0 and ("Every grey is looted while %d bag slots are free."):format(n) or "Bag-room rule is off.")
  elseif cmd == "settings" or cmd == "options" or cmd == "config" then
    return ns.OpenSettings()
  elseif cmd == "log" then
    if rest == "" then return P("Chat logging: %s (|cffffd200/picky log off||basic||verbose|r).", ns.ChatLevel()) end
    if not (rest == "off" or rest == "basic" or rest == "verbose") then return P("Chat logging is off, basic or verbose.") end
    ns.SetChatLevel(rest); P("Chat logging: %s.", ns.ChatLevel())
  elseif cmd == "debug" then
    ns.ToggleVerbose(); P("Chat logging: %s.", ns.ChatLevel())
  elseif cmd == "test" then
    return ns.RunTests()
  elseif TOGGLES[cmd] then
    local key = TOGGLES[cmd]
    if rest == "on" then db[key] = true elseif rest == "off" then db[key] = false else db[key] = not db[key] end
    P("%s: %s", cmd, OnOff(db[key]))
  else
    return P("Unknown command '%s': |cffffd200/picky help|r lists them.", cmd)
  end
  if ns.RefreshPanel then ns.RefreshPanel() end
end

SLASH_PICKYLOOTER1, SLASH_PICKYLOOTER2 = "/picky", "/pickylooter"
SlashCmdList.PICKYLOOTER = function(msg) ns.Slash(msg) end

---------------------------------------------------------------------------------------------------
-- Settings panel

local category
local refreshers = {}
function ns.RefreshPanel() for _, fn in ipairs(refreshers) do fn() end end
function ns.Category() return category end

local function Text(parent, template, text, anchor, x, y)
  local fs = parent:CreateFontString(nil, "ARTWORK", template)
  fs:SetPoint("TOPLEFT", anchor, anchor == parent and "TOPLEFT" or "BOTTOMLEFT", x, y)
  fs:SetWidth(560); fs:SetJustifyH("LEFT"); fs:SetText(text)
  return fs
end

local function Check(parent, label, key, anchor, y)
  local cb = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
  cb:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, y or -4)
  cb.Text:SetText(label)
  cb:SetScript("OnClick", function(self) ns.DB()[key] = self:GetChecked() and true or false end)
  refreshers[#refreshers + 1] = function() cb:SetChecked(ns.DB()[key]) end
  return cb
end

-- SetText on a box that is hidden or never drawn can leave its text scrolled out of view (an empty-looking box
-- on the first open after a /reload): every write goes through Show, which also puts the cursor back at the start.
local function Show(eb, text) eb:SetText(text); eb:SetCursorPosition(0) end

local function Box(parent, width, anchor, x, y, get, set)
  local eb = CreateFrame("EditBox", nil, parent, "InputBoxTemplate")
  eb:SetSize(width, 20); eb:SetAutoFocus(false)
  eb:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", x, y)
  local function apply(self)
    if not set(self:GetText()) then P("That isn't a valid amount.") end
    Show(self, get()); self:ClearFocus()
  end
  eb:SetScript("OnEnterPressed", apply)
  eb:SetScript("OnEditFocusLost", function(self) Show(self, get()) end)
  eb:SetScript("OnEscapePressed", function(self) Show(self, get()); self:ClearFocus() end)
  refreshers[#refreshers + 1] = function() Show(eb, get()) end
  return eb
end

-- A dropdown of choices() = { { value, text, tip } }, ticked at cur(); picking one calls set(value).
local function ChoiceDropDown(name, parent, width, choices, cur, set)
  local dd = CreateFrame("Frame", name, parent, "UIDropDownMenuTemplate")
  UIDropDownMenu_SetWidth(dd, width)
  local function TextOf(v) for _, c in ipairs(choices()) do if c.value == v then return c.text end end return v end
  UIDropDownMenu_Initialize(dd, function(_, level)
    for _, c in ipairs(choices()) do
      local info = UIDropDownMenu_CreateInfo()
      info.text, info.arg1, info.checked = c.text, c.value, cur() == c.value
      info.tooltipTitle, info.tooltipText, info.tooltipOnButton = c.text, c.tip, true
      info.func = function(_, v) set(v); CloseDropDownMenus(); UIDropDownMenu_SetText(dd, TextOf(cur())) end
      UIDropDownMenu_AddButton(info, level)
    end
  end)
  refreshers[#refreshers + 1] = function() UIDropDownMenu_SetText(dd, TextOf(cur())) end
  return dd
end

local LOG_CHOICES = {
  { value = "off", text = "Off", tip = "No log lines in chat. Results, warnings and command replies still show." },
  { value = "basic", text = "Basic", tip = "Also a line when PickyLooter closes a loot window it left cheap greys in." },
  { value = "verbose", text = "Verbose", tip = "Also one line per loot slot: looted or left, and why." },
}

local function MoneyText(c)
  local g, s, k = math.floor(c / 10000), math.floor(c / 100) % 100, c % 100
  local parts = {}
  if g > 0 then parts[#parts + 1] = g .. "g" end
  if s > 0 then parts[#parts + 1] = s .. "s" end
  if k > 0 or #parts == 0 then parts[#parts + 1] = k .. "c" end
  return table.concat(parts, " ")
end
ns.MoneyText = MoneyText

local function BuildPanel()
  local panel = CreateFrame("Frame")
  panel.name = "PickyLooter"
  local title = Text(panel, "GameFontNormalLarge", "PickyLooter", panel, 16, -16)
  local intro = Text(panel, "GameFontHighlightSmall", "Auto-loots everything except grey stacks worth less than " ..
    "the minimum below (vendor price x stack size). Money, quest items and anything better than grey are always looted.",
    title, 0, -8)
  -- The DEMO marker while the tour shows made-up settings here (hidden only in dev screenshot mode).
  local mark = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  mark:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -16, -16)
  mark:SetText("|cffff3333DEMO|r"); mark:Hide()
  refreshers[#refreshers + 1] = function() mark:SetShown(ns.demo ~= nil and not ns.demoShots) end

  local on = Check(panel, "Enabled", "enabled", intro, -8)
  local minLabel = Text(panel, "GameFontNormal", "Minimum grey stack value (like 1g 2s 3c, 50s or 75c; press Enter):", on, 0, -10)
  Box(panel, 120, minLabel, 6, -6, function() return MoneyText(ns.DB().minCopper) end, function(t)
    local c = ns.ParseMoney(t); if c then ns.DB().minCopper = c end; return c
  end)
  local full = Check(panel, "Value stackable greys as a full stack (what one bag slot holds), however few dropped", "fullStack", minLabel, -32)
  local close = Check(panel, "Close the loot window when only cheap greys are left", "closeWhenDone", full)
  local report = Check(panel, "Say in chat how many cheap greys were left", "report", close)

  local roomLabel = Text(panel, "GameFontNormal", "Loot every grey while at least this many bag slots are free (0 = off):", report, 0, -10)
  Box(panel, 50, roomLabel, 6, -6, function() return tostring(ns.DB().roomSlots) end, function(t)
    local n = tonumber(t); if n and n >= 0 then ns.DB().roomSlots = math.floor(n) end; return n
  end)

  local skinHead = Text(panel, "GameFontNormal", "Skinning: a corpse can only be skinned once it's empty.", roomLabel, 0, -36)
  local skin = Check(panel, "Loot every grey from skinnable corpses when I know Skinning", "skinSelf", skinHead)
  local party = Check(panel, "Loot every grey from skinnable corpses while I'm grouped with a skinner", "skinParty", skin, -2)
  local partyNote = Text(panel, "GameFontHighlightSmall", "The game doesn't show other players' professions, so tick " ..
    "this yourself when a skinner joins. It only applies while you're in a group.", party, 26, -2)

  local blizzHead = Text(panel, "GameFontNormal", "Blizzard's Auto Loot", partyNote, -26, -14)
  local blizzNote = Text(panel, "GameFontHighlightSmall", "", blizzHead, 0, -4)
  -- The second way to run the self-tests, besides /picky test (they never loot or change settings).
  local testBtn = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
  testBtn:SetSize(160, 22); testBtn:SetPoint("TOPLEFT", blizzNote, "BOTTOMLEFT", 0, -16)
  testBtn:SetText("Run self-tests")
  testBtn:SetScript("OnClick", function() ns.RunTests() end)
  ns.testButton = testBtn

  local logLabel = Text(panel, "GameFontNormal", "Chat logging:", testBtn, 0, -14)
  ns.logDropDown = ChoiceDropDown("PickyLooterLogDropDown", panel, 120, function()
    if ns.ChatLevelsOffered() then return LOG_CHOICES end
    return { LOG_CHOICES[1], LOG_CHOICES[2] }
  end, ns.ChatLevel, function(v) ns.SetChatLevel(v) end)
  ns.logDropDown:SetPoint("TOPLEFT", logLabel, "BOTTOMLEFT", -16, -4)

  refreshers[#refreshers + 1] = function()
    local blizz = GetCVarBool("autoLootDefault")
    blizzNote:SetText(blizz and "|cffff8040On:|r it takes everything first, so PickyLooter waits. Turn Auto Loot off in the game's options (Controls)."
      or "|cff33ff99Off:|r PickyLooter auto-loots for you. Hold Shift while looting to take everything, the usual way.")
  end

  panel:SetScript("OnShow", function()
    ns.RefreshPanel()
    ns.Journal("acc-settings", true)
  end)
  if Settings and Settings.RegisterCanvasLayoutCategory then
    category = Settings.RegisterCanvasLayoutCategory(panel, panel.name)
    Settings.RegisterAddOnCategory(category)
  elseif InterfaceOptions_AddCategory then
    InterfaceOptions_AddCategory(panel)
    category = panel
  end
end

function ns.OpenSettings()
  if not category then return end
  if Settings and Settings.OpenToCategory and category.GetID then
    Settings.OpenToCategory(category:GetID())
  elseif InterfaceOptionsFrame_OpenToCategory then
    InterfaceOptionsFrame_OpenToCategory(category)
  end
end

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function(self)
  self:UnregisterEvent("PLAYER_LOGIN")
  BuildPanel()
end)

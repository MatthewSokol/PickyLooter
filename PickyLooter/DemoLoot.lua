-- The demo tour's stand-in loot window (/picky demo leftover): the made-up corpse (ns.DEMO_CORPSE) in a
-- window of its own, marked DEMO. PickyLooter's choices play out slot by slot, each with its verbose chat
-- line, until only the cheap greys are left. It's a picture: it never touches Blizzard's loot window,
-- loots nothing and saves nothing. Every name here is made up.
local _, ns = ...

local ICONS = {
  "Interface\\Icons\\INV_Misc_Coin_02", "Interface\\Icons\\INV_Fabric_Linen_01",
  "Interface\\Icons\\INV_Misc_Organ_03", "Interface\\Icons\\INV_Drink_06",
  "Interface\\Icons\\INV_Misc_LeatherScrap_03", "Interface\\Icons\\INV_Misc_MonsterClaw_04",
  "Interface\\Icons\\INV_Weapon_ShortBlade_01",
}
local GREY, WHITE = "|cff9d9d9d", "|cffffffff"
local ROW, STEP_SECONDS = 40, 0.6

local win, run = nil, 0
local function Build()
  local ok, f = pcall(CreateFrame, "Frame", "PickyLooterDemoLoot", UIParent, "BasicFrameTemplateWithInset")
  if not ok then f = CreateFrame("Frame", "PickyLooterDemoLoot", UIParent) end
  f:SetSize(200, 52 + ROW * #ns.DEMO_CORPSE)
  f:SetPoint("LEFT", UIParent, "LEFT", 60, 60)
  f:SetFrameStrata("DIALOG")
  f:EnableMouse(true)
  f:SetMovable(true)
  f:RegisterForDrag("LeftButton")
  f:SetScript("OnDragStart", function() f:StartMoving() end)
  f:SetScript("OnDragStop", function() f:StopMovingOrSizing() end)
  if type(f.CloseButton) == "table" then f.CloseButton:SetScript("OnClick", function() ns.DemoLootHide() end) end
  local title = type(f.TitleText) == "table" and f.TitleText or f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  if title ~= f.TitleText then title:SetPoint("TOP", 0, -6) end
  title:SetText("Made-up Wolf")
  f.mark = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  f.mark:SetPoint("TOPRIGHT", -14, -30)
  f.mark:SetText("|cffff3333DEMO|r")
  f.rows = {}
  for i, s in ipairs(ns.DEMO_CORPSE) do
    local r = CreateFrame("Frame", nil, f)
    r:SetSize(176, ROW - 4)
    r:SetPoint("TOPLEFT", 12, -44 - (i - 1) * ROW)
    r.icon = r:CreateTexture(nil, "ARTWORK")
    r.icon:SetSize(34, 34)
    r.icon:SetPoint("LEFT")
    r.icon:SetTexture(ICONS[i])
    r.count = r:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
    r.count:SetPoint("BOTTOMRIGHT", r.icon, "BOTTOMRIGHT", -2, 2)
    r.count:SetText((s.quantity or 1) > 1 and s.quantity or "")
    r.name = r:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    r.name:SetPoint("LEFT", r.icon, "RIGHT", 6, 0)
    r.name:SetWidth(130)
    r.name:SetJustifyH("LEFT")
    local name = s.kind == "money" and "1 Silver, 20 Copper" or s.label:gsub(" x%d+", ""):gsub(" %(.*%)", "")
    r.name:SetText((s.quality == 0 and GREY or WHITE) .. name .. "|r")
    f.rows[i] = r
  end
  return f
end

function ns.DemoLootHide()
  run = run + 1
  if win then win:Hide() end
end

-- What a verbose chat log says for a slot, in play's format (Core.lua's "Slot %d (...)" line).
local function SlotLine(i, r)
  local s = r.s
  return ("|cff888888Slot %d (%s, q%s x%s): %s, %s|r"):format(i, s.kind, tostring(s.quality),
    tostring(s.quantity), r.action, tostring(r.why))
end

-- Shows the full corpse, then takes the slots PickyLooter loots one at a time, leaving the cheap greys.
function ns.DemoLootPlay()
  ns.DemoLootHide()
  win = win or Build()
  win.mark:SetShown(not ns.demoShots)
  for _, r in ipairs(win.rows) do r:Show() end
  win:Show()
  local mine, rows = run, ns.DemoJudge(ns.DB())
  local function Slot(i)
    if mine ~= run or not ns.demo then return end
    if i > #rows then
      return ns.Print("|cffffd200Tour:|r Only cheap greys left on the corpse. Replay: /picky demo leftover.")
    end
    ns.Print(SlotLine(i, rows[i]))
    if rows[i].action == "loot" then win.rows[i]:Hide() end
    C_Timer.After(STEP_SECONDS, function() Slot(i + 1) end)
  end
  C_Timer.After(1.5, function() Slot(1) end)
end

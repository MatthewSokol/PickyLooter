-- Skinner rules: a corpse can only be skinned once it's empty, so when a skinner is around, every grey
-- on a skinnable corpse is looted. Two switches, because the game shows no one else's professions:
--   skinSelf:  you know Skinning (detected).
--   skinParty: you're in a group with a skinner (your word; applies only while you're in a group).
-- A corpse counts as skinnable when its tooltip says so; when the corpse can't be read (no target or
-- mouseover on it), it counts as skinnable, so a skinner is never left with a corpse they can't skin.

local ADDON, ns = ...

ns.DEFAULTS.skinSelf = true
ns.DEFAULTS.skinParty = false

-- Skinning's rank spells (Apprentice to Artisan), which classic-style clients teach per rank.
local SKINNING_SPELLS = { 8613, 8617, 8618, 10768 }

function ns.KnowsSkinning()
  for _, id in ipairs(SKINNING_SPELLS) do
    if (IsPlayerSpell and IsPlayerSpell(id)) or (IsSpellKnown and IsSpellKnown(id)) then return true end
  end
  -- Skill lines (the profession list in the Skills tab), matched by Skinning's spell name.
  local name = (C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(8613))
    or (GetSpellInfo and GetSpellInfo(8613))
  if name and GetNumSkillLines and GetSkillLineInfo then
    for i = 1, GetNumSkillLines() do
      if GetSkillLineInfo(i) == name then return true end
    end
  end
  return false
end

-- Does a tooltip line say `text`? true, false, or nil when the line is a secret value (can't be compared).
local function LineSays(s, text)
  local secret = rawget(_G, "issecretvalue")
  if secret and secret(s) then return nil end
  return s == text
end

-- Reads "Skinnable" off a dead unit's tooltip: true, false, or nil when it can't be read.
-- C_TooltipInfo reads the lines without a tooltip frame, so no Blizzard tooltip code runs tainted by us.
-- (A GameTooltipTemplate frame made Blizzard watch the unit's health, a secret value on Forever, and its
-- health bar threw hundreds of errors per loot window.)
local tip
local function TooltipSays(unit, text)
  local info = rawget(_G, "C_TooltipInfo")
  if info and info.GetUnit then
    local ok, data = pcall(info.GetUnit, unit)
    if not ok or type(data) ~= "table" or type(data.lines) ~= "table" then return nil end
    local unreadable = false
    for _, line in ipairs(data.lines) do
      local says = LineSays(line.leftText, text)
      if says then return true elseif says == nil then unreadable = true end
    end
    if unreadable then return nil end
    return false
  end
  -- Clients without C_TooltipInfo: a hidden scan tooltip, hidden again after reading so it stops
  -- watching the unit.
  if not tip then
    tip = CreateFrame("GameTooltip", "PickyLooterScanTip", nil, "GameTooltipTemplate")
  end
  tip:SetOwner(WorldFrame or UIParent, "ANCHOR_NONE")
  tip:ClearLines()
  tip:SetUnit(unit)
  local found = false
  for i = 1, tip:NumLines() or 0 do
    local line = _G["PickyLooterScanTipTextLeft" .. i]
    if line and LineSays(line:GetText(), text) then found = true; break end
  end
  tip:Hide()
  return found
end

-- true, false, or nil when the corpse can't be read.
function ns.CorpseSkinnable()
  local text = UNIT_SKINNABLE_LEATHER
  if not text then return nil end
  for _, unit in ipairs({ "mouseover", "target" }) do
    if UnitExists(unit) and UnitIsDead(unit) and not UnitIsPlayer(unit) then
      return TooltipSays(unit, text)
    end
  end
  return nil
end

function ns.SkinnerReason()
  local db = ns.DB()
  local who
  if db.skinSelf and ns.KnowsSkinning() then who = "skinner self"
  elseif db.skinParty and IsInGroup() then who = "skinner party" end
  if not who then return nil end
  if ns.CorpseSkinnable() == false then return nil end
  return who
end

table.insert(ns.lootAllRules, 1, ns.SkinnerReason)

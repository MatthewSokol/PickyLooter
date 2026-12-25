-- Welcome and What's new popups. Once after a fresh install (Welcome) or an upgrade with highlights
-- (What's new), after login settles and out of combat; /picky whatsnew shows it again. The highlights,
-- newest first: a version's lines are added when its candidate is made, from its changelog's
-- Added/Changed bullets. A fix-only patch adds none. lastSeenVersion is saved in PickyLooterDB.
local ADDON, ns = ...

ns.WhatsNew = {
  { v = "1.0.1",
    "Fixed: Skinners no longer get HealthBar Lua errors when a loot window opens." },
  { v = "1.0.0",
    "New: with LagLens installed (optional), your loot counts show in its lag reports." },
  { v = "0.1.0",
    "New: /picky demo, a two-minute tour of every feature with a made-up corpse.",
    "This popup: what's new after each update, with a button for the tour." },
}

local function Parse(v)
  local a, b, c = tostring(v or ""):match("(%d+)%.(%d+)%.(%d+)")
  if not a then return nil end
  return { tonumber(a), tonumber(b), tonumber(c) }
end
function ns.VersionNewer(a, b) -- is X.Y.Z a newer than b? (nil b: yes)
  local x, y = Parse(a), Parse(b)
  if not x then return false end
  if not y then return true end
  for i = 1, 3 do
    if x[i] ~= y[i] then return x[i] > y[i] end
  end
  return false
end

-- The version the popups go by: the TOC's X.Y.Z part. A dev build (v0.0.1-3-gabc1234, or the
-- unfilled token) previews the newest highlights once, so they can be tested before the release.
local GetMeta = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
function ns.RunningVersion()
  local v = (GetMeta and GetMeta(ADDON, "Version")) or ""
  local xyz = v:match("%d+%.%d+%.%d+")
  local newest = ns.WhatsNew[1] and ns.WhatsNew[1].v
  if ns.IsDevBuild(v) and newest and (not xyz or ns.VersionNewer(newest, xyz)) then return newest end
  return xyz or newest
end

-- The highlights since a version, newest first: at most three a version and eight in all.
function ns.WhatsNewSince(last, running)
  local lines, more = {}, false
  for _, e in ipairs(ns.WhatsNew) do
    if ns.VersionNewer(e.v, last) and not ns.VersionNewer(e.v, running) then
      for i = 1, math.min(#e, 3) do
        if #lines < 8 then lines[#lines + 1] = { v = e.v, text = e[i] } else more = true end
      end
      if #e > 3 then more = true end
    end
  end
  return lines, more
end

local popup
local function Build()
  local ok, f = pcall(CreateFrame, "Frame", "PickyLooterWhatsNew", UIParent, "BasicFrameTemplateWithInset")
  if not ok then f = CreateFrame("Frame", "PickyLooterWhatsNew", UIParent) end
  f:SetSize(380, 250)
  f:SetPoint("CENTER", 0, 80)
  f:SetFrameStrata("DIALOG")
  f:EnableMouse(true)
  f:SetMovable(true)
  f:RegisterForDrag("LeftButton")
  f:SetScript("OnDragStart", function() f:StartMoving() end)
  f:SetScript("OnDragStop", function() f:StopMovingOrSizing() end)
  tinsert(UISpecialFrames, "PickyLooterWhatsNew") -- Escape closes it
  local icon = f:CreateTexture(nil, "ARTWORK")
  icon:SetSize(32, 32)
  icon:SetPoint("TOPLEFT", 14, -30)
  icon:SetTexture("Interface\\AddOns\\PickyLooter\\Media\\Logo")
  f.heading = f:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  f.heading:SetPoint("LEFT", icon, "RIGHT", 10, 0)
  f.body = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  f.body:SetPoint("TOPLEFT", 16, -72)
  f.body:SetWidth(348)
  f.body:SetJustifyH("LEFT")
  f.body:SetSpacing(4)
  local function Button(text, point, x, onClick)
    local b = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    b:SetSize(120, 24)
    b:SetPoint(point, x, 16)
    b:SetText(text)
    b:SetScript("OnClick", onClick)
  end
  Button("Take the tour", "BOTTOMLEFT", 16, function() f:Hide(); ns.DemoGo(1) end)
  Button("Close", "BOTTOMRIGHT", -16, function() f:Hide() end)
  f:SetScript("OnHide", function() if f.onClose then f.onClose() end end)
  local title = type(f.TitleText) == "table" and f.TitleText or f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  if title ~= f.TitleText then title:SetPoint("TOP", 0, -6) end
  title:SetText("PickyLooter " .. (ns.RunningVersion() or ""))
  return f
end

-- kind: "welcome" or "whatsnew". onClose runs once when it closes (saves lastSeenVersion).
function ns.ShowWhatsNew(kind, lines, more, onClose)
  popup = popup or Build()
  if kind == "welcome" then
    popup.heading:SetText("Welcome to PickyLooter")
    popup.body:SetText("PickyLooter auto-loots everything except grey stacks worth less than your minimum "
      .. "(1 silver to start). Turn Blizzard's Auto Loot off in the game's options (Controls) so it can "
      .. "choose.\n\nSettings: |cffffd200/picky settings|r. New here? Take the two-minute tour.")
  else
    local out, last = {}, nil
    for _, l in ipairs(lines) do
      if l.v ~= last then out[#out + 1] = "|cffffd200" .. l.v .. "|r"; last = l.v end
      out[#out + 1] = "- " .. l.text
    end
    if more then out[#out + 1] = "|cffbbbbbband more: see the changelog|r" end
    if #out == 0 then out[1] = "Nothing new to show for this version." end
    popup.heading:SetText("What's new")
    popup.body:SetText(table.concat(out, "\n"))
  end
  popup.onClose = function()
    popup.onClose = nil
    if onClose then onClose() end
  end
  popup:Show()
  if kind == "welcome" then ns.Journal("acc-welcome", true)
  else ns.Journal("acc-whatsnew", true, #lines .. " lines") end
end

-- /picky whatsnew: the latest highlights, up to this version.
function ns.WhatsNewCommand()
  local lines, more = ns.WhatsNewSince("0.0.0", ns.RunningVersion())
  ns.ShowWhatsNew("whatsnew", lines, more)
end

-- At login: Welcome on a fresh install, What's new after an upgrade with highlights, else nothing.
-- ns.freshInstall is set by Core.lua when there was no saved data at all.
local function Maybe()
  if ns.demo or (PickyLooterWhatsNew and PickyLooterWhatsNew:IsShown()) or not PickyLooterDB then return end
  local running = ns.RunningVersion()
  if not running then return end
  local last = PickyLooterDB.lastSeenVersion
  local function Seen() PickyLooterDB.lastSeenVersion = running end
  if ns.freshInstall then
    ns.ShowWhatsNew("welcome", {}, false, Seen)
    return
  end
  if not ns.VersionNewer(running, last) then return end
  local lines, more = ns.WhatsNewSince(last or "0.0.0", running)
  if #lines == 0 then Seen() return end
  ns.ShowWhatsNew("whatsnew", lines, more, Seen)
end
ns.MaybeWhatsNew = Maybe

local ev = CreateFrame("Frame")
ns.RegisterEvents(ev, { "PLAYER_ENTERING_WORLD" })
ev:SetScript("OnEvent", function(self, event)
  if event == "PLAYER_ENTERING_WORLD" then
    self:UnregisterEvent("PLAYER_ENTERING_WORLD")
    C_Timer.After(6, function()
      if InCombatLockdown() then ns.RegisterEvents(self, { "PLAYER_REGEN_ENABLED" }) else Maybe() end
    end)
  else
    self:UnregisterEvent("PLAYER_REGEN_ENABLED")
    Maybe()
  end
end)

-- Optional Mechanic integration (github.com/Falkicon/Mechanic, a developer tool players won't have).
-- With it, the self-tests show in its Tests tab and debug lines go to its console. Without it, nothing.

local ADDON, ns = ...

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function(self)
  self:UnregisterEvent("PLAYER_LOGIN")
  local ML = _G.LibStub and _G.LibStub("MechanicLib-1.0", true)
  if not ML then return end
  local GetMetadata = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
  ML:Register(ADDON, {
    version = GetMetadata and GetMetadata(ADDON, "Version") or "?",
    getDebugBuffer = function() return ns.debugBuffer end,
    clearDebugBuffer = function() for i = #ns.debugBuffer, 1, -1 do ns.debugBuffer[i] = nil end end,
    tests = ns.tests,
  })
  local category = ML.Categories and ML.Categories.CORE
  ns.OnDebug = function(msg) ML:Log(ADDON, msg, category) end
  ns.OnDebug("Registered with Mechanic")
end)

-- PickyLooter: auto-loots everything except grey (Poor) stacks worth less than a minimum you set.
-- This is the skeleton: settings, output, debug lines, the test journal and event registration.

local ADDON, ns = ...

ns.DEFAULTS = {
  enabled = true,
  minCopper = 100,        -- 1 silver
  closeWhenDone = true,   -- close the window when only cheap greys are left
  roomSlots = 0,          -- loot every grey while this many bag slots are free (0 = off)
  report = false,         -- one chat line per corpse with what was left
  debug = false,
}

local db

---------------------------------------------------------------------------------------------------
-- Output, debug and the test journal

function ns.Print(msg, ...)
  if select("#", ...) > 0 then msg = msg:format(...) end
  DEFAULT_CHAT_FRAME:AddMessage("|cff33ff99PickyLooter|r: " .. msg)
end

-- The last 200 debug lines are always kept (Mechanic's console shows them); /picky debug prints them.
ns.debugBuffer = {}
function ns.Dbg(msg, ...)
  if select("#", ...) > 0 then msg = msg:format(...) end
  local buf = ns.debugBuffer
  buf[#buf + 1] = msg
  if #buf > 200 then table.remove(buf, 1) end
  if ns.OnDebug then ns.OnDebug(msg) end
  if db and db.debug then ns.Print("|cff888888[debug]|r %s", msg) end
end

-- Test journal: release checklist steps proven in game, stamped with this build's version. Counts and
-- kinds only, never item, character or player names. tools/release-check.js reads it.
local GetMetadata = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
function ns.Journal(step, ok, info)
  if not (db and step) then return end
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

function ns.DB() return db end

local ev = CreateFrame("Frame")
ns.RegisterEvents(ev, { "ADDON_LOADED", "PLAYER_LOGIN" })
ev:SetScript("OnEvent", function(_, event, a1)
  if event == "ADDON_LOADED" and a1 == ADDON then
    PickyLooterDB = PickyLooterDB or {}
    db = PickyLooterDB
    for k, v in pairs(ns.DEFAULTS) do if db[k] == nil then db[k] = v end end
  elseif event == "PLAYER_LOGIN" then
    ns.Journal("smoke-login", true, next(ns.missingEvents) and "missing events" or "all events")
  end
end)

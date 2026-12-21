-- LagLens reports (optional): what PickyLooter did and how it stands, for LagLens's snapshots and
-- /laglens api, so a hitch while looting can be told apart from PickyLooter. LagLens's API.md has the
-- calls. Every call is guarded: without LagLens (or with an older one) each helper does nothing.
-- Counts are cheap and live in the loot pass; the state below is read only at a snapshot or /laglens api.
-- Nothing here names a player, an item or a corpse.
local ADDON, ns = ...

-- Session totals, also shown by the provider.
ns.lag = ns.lag or { windows = 0, passes = 0 }

-- Work done (Core.lua calls these): constant keys only, no strings built here.
function ns.LagCount(key, n)
  local LL = rawget(_G, "LagLens")
  if LL and LL.Count then LL.Count(ADDON, key, n) end
end

function ns.LagMark(text)
  local LL = rawget(_G, "LagLens")
  if LL and LL.Mark then LL.Mark(ADDON, text) end
end

-- How things stand: plain values PickyLooter already keeps, nothing scanned, nothing reset.
function ns.LagState()
  local db, st = ns.DB(), ns.state
  local pending = 0
  for _ in pairs(st.pending) do pending = pending + 1 end
  return {
    on = db and db.enabled or false,
    demo = ns.demo ~= nil,
    ["window open"] = st.open,
    pending = pending,
    waiting = st.waiting,
    blocked = st.blocked or false,
    ["min copper"] = db and db.minCopper or 0,
    ["full stack"] = db and db.fullStack or false,
    ["room slots"] = db and db.roomSlots or 0,
    windows = ns.lag.windows,
    passes = ns.lag.passes,
  }
end

do
  local LL = rawget(_G, "LagLens")
  if LL and LL.Provide then LL.Provide(ADDON, function() return ns.LagState() end) end
end

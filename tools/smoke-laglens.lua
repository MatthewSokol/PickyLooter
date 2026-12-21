-- LagLens reports: a fake LagLens records the calls. PickyLooter counts its loot passes and provides its
-- state, and works the same with no LagLens at all (every other smoke script runs without one).
local calls = { counts = {}, marks = {} }
LagLens = {
  Count = function(addon, key, n) calls.counts[key] = (calls.counts[key] or 0) + (n or 1); calls.addon = addon end,
  Mark = function(addon, text) calls.marks[#calls.marks + 1] = text end,
  Provide = function(addon, fn) calls.provider, calls.providerAddon = fn, addon end,
}
local ns = LOGIN()
local ok, _, failed = ns.RunTests()
EXPECT("self-tests pass with LagLens", ok, failed .. " failed")
EXPECT("provider registered at load", type(calls.provider) == "function" and calls.providerAddon == "PickyLooter")

-- A corpse with a green and an expensive grey, both looted (no early close): one window, one pass.
OPEN_LOOT({ { id = 101 }, { id = 103 } })
END_LOOT()
EXPECT("counted under PickyLooter", calls.addon == "PickyLooter", tostring(calls.addon))
EXPECT("one window", calls.counts.windows == 1, tostring(calls.counts.windows))
EXPECT("one pass", calls.counts.passes == 1, tostring(calls.counts.passes))
EXPECT("two slots read", calls.counts["slots read"] == 2, tostring(calls.counts["slots read"]))
EXPECT("two slots looted", calls.counts["slots looted"] == 2, tostring(calls.counts["slots looted"]))

-- An uncached price: a wait, then a second pass when the item info arrives.
OPEN_LOOT({ { id = 105 } })
EXPECT("price wait counted", calls.counts["price waits"] == 1, tostring(calls.counts["price waits"]))
STUB_ITEMS[105].cached = true
FIRE("GET_ITEM_INFO_RECEIVED", 105, true)
END_LOOT()
EXPECT("second pass counted", calls.counts.passes == 3, tostring(calls.counts.passes))

local s = calls.provider("api")
EXPECT("state: windows and passes", s.windows == 2 and s.passes == 3, tostring(s.windows) .. "/" .. tostring(s.passes))
EXPECT("state: settings", s.on == true and s["min copper"] == 100 and s["full stack"] == false and s["room slots"] == 0)
EXPECT("state: window closed, nothing pending", s["window open"] == false and s.pending == 0 and s.waiting == 0)
local keys = 0
for _ in pairs(s) do keys = keys + 1 end
EXPECT("state: at most 20 keys", keys <= 20, keys)
EXPECT("no marks in normal looting", #calls.marks == 0)

FIRE("ADDON_ACTION_BLOCKED", "PickyLooter", "LootSlot")
EXPECT("blocked looting is marked", calls.marks[1] == "looting blocked by the game", tostring(calls.marks[1]))
FIRE("ADDON_ACTION_BLOCKED", "PickyLooter", "LootSlot")
EXPECT("blocked again: still one mark", #calls.marks == 1, #calls.marks)

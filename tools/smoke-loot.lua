-- Loot windows end to end, without Mechanic. Minimum: the default 1 silver.
local ns = LOGIN()
local db = PickyLooterDB
EXPECT("defaults: on, 1 silver", db.enabled == true and db.minCopper == 100, db.minCopper)
local ok, _, failed = ns.RunTests()
EXPECT("self-tests pass", ok, failed .. " failed")
EXPECT("no events missing", next(ns.missingEvents) == nil)

-- 1. The basic corpse: money, green, quest grey, expensive grey looted; cheap grey left; window closed.
OPEN_LOOT({ { kind = "money" }, { id = 100 }, { id = 101 }, { id = 103 }, { id = 104, quest = true } })
EXPECT("money looted", LOOTED("money"), LOOTED_LIST())
EXPECT("expensive grey looted", LOOTED(101), LOOTED_LIST())
EXPECT("green looted", LOOTED(103))
EXPECT("quest grey looted", LOOTED(104))
EXPECT("cheap grey left", not LOOTED(100))
EXPECT("window closed with only the cheap grey left", STUB_CLOSED)
END_LOOT()

-- 2. Stack value: 30c x 4 = 1s 20c is looted, 30c x 3 = 90c isn't.
OPEN_LOOT({ { id = 102, qty = 4 } })
EXPECT("grey stack worth 1s 20c looted", LOOTED(102))
END_LOOT()
OPEN_LOOT({ { id = 102, qty = 3 } })
EXPECT("grey stack worth 90c left", not LOOTED(102))
END_LOOT()

-- 3. Price not cached: waits, then decides when the item info arrives.
OPEN_LOOT({ { id = 105 }, { id = 100 } })
EXPECT("uncached grey waits", not LOOTED(105) and not STUB_CLOSED)
EXPECT("item data requested", STUB_REQUESTED ~= nil)
STUB_ITEMS[105].cached = true
FIRE("GET_ITEM_INFO_RECEIVED", 105, true)
EXPECT("looted once the 5s price arrives", LOOTED(105))
EXPECT("then closed (cheap grey left)", STUB_CLOSED)
END_LOOT()
STUB_ITEMS[105].cached = false
OPEN_LOOT({ { id = 105 } })
RUN_TIMERS()
EXPECT("never cached: looted after the wait", LOOTED(105))
END_LOOT()

-- 4. Locked slots (a roll) keep the window open.
OPEN_LOOT({ { id = 103, locked = true }, { id = 100 } })
EXPECT("locked slot not looted", not LOOTED(103))
EXPECT("window stays open while something is locked", not STUB_CLOSED)
END_LOOT()

-- 5. A slot that doesn't clear (bind prompt, full bags): don't close.
STUB_HOLD_CLEAR = true
OPEN_LOOT({ { id = 103 }, { id = 100 } })
EXPECT("pending loot keeps the window open", LOOTED(103) and not STUB_CLOSED)
STUB_HOLD_CLEAR = false
END_LOOT()

-- 6. Blizzard Auto Loot: PickyLooter stands aside (on, or off with Shift held, or the event says so).
STUB_CVARS.autoLootDefault = "1"
local n = #STUB_CHAT
OPEN_LOOT({ { id = 100 } })
EXPECT("Blizzard Auto Loot on: hands off", #STUB_LOOTED == 0)
EXPECT("Blizzard Auto Loot on: one chat line", #STUB_CHAT == n + 1 and STUB_CHAT[n + 1]:find("Auto Loot is on") ~= nil)
END_LOOT()
OPEN_LOOT({ { id = 100 } })
EXPECT("only once per session", #STUB_CHAT == n + 1)
END_LOOT()
STUB_CVARS.autoLootDefault = "0"; STUB_SHIFT = true
OPEN_LOOT({ { id = 100 } })
EXPECT("Shift held: hands off", #STUB_LOOTED == 0)
STUB_SHIFT = false
END_LOOT()
OPEN_LOOT({ { id = 100 } }, true)
EXPECT("LOOT_READY autoLoot arg: hands off", #STUB_LOOTED == 0)
END_LOOT()

-- 7. Off, close off, report, bag room (settings set directly; Options has the commands)
db.enabled = false
OPEN_LOOT({ { id = 101 } })
EXPECT("off: nothing looted", #STUB_LOOTED == 0)
END_LOOT()
db.enabled = true
db.closeWhenDone = false
OPEN_LOOT({ { id = 100 } })
EXPECT("close off: window stays open", not STUB_CLOSED)
END_LOOT()
db.closeWhenDone, db.report = true, true
OPEN_LOOT({ { id = 100 } })
END_LOOT()
db.report, db.roomSlots, STUB_FREE = false, 5, 10
OPEN_LOOT({ { id = 100 } })
EXPECT("10 free slots, room 5: cheap grey looted", LOOTED(100))
END_LOOT()
STUB_FREE = 3
OPEN_LOOT({ { id = 100 } })
EXPECT("3 free slots: cheap grey left", not LOOTED(100))
END_LOOT()
db.roomSlots = 0
db.fullStack = true
OPEN_LOOT({ { id = 100 }, { id = 106 } })
EXPECT("full stack: 50c grey that stacks to 20 looted", LOOTED(100))
EXPECT("full stack: 50c grey that doesn't stack left", not LOOTED(106))
END_LOOT()
db.fullStack = false

-- 8. Blocked: stops trying.
FIRE("ADDON_ACTION_BLOCKED", ADDON_NAME, "LootSlot()")
OPEN_LOOT({ { id = 101 } })
EXPECT("after a block: no more LootSlot calls", #STUB_LOOTED == 0)
END_LOOT()

EXPECT_JOURNAL({ "smoke-login", "smoke-selftest", "acc-loot-worth", "acc-skip-cheap", "acc-autoloot-warn",
  "acc-lootall-bag-room", "acc-loot-full-stack" })
EXPECT("journal records the block", JOURNAL_SEEN()["acc-loot-unblocked"] == false)
EXPECT("not registered with Mechanic (not installed)", ns.OnDebug == nil)

-- The /reload-after-update case: Core.lua is new but the client's file list (read at startup) lacks
-- LagLensReports.lua. Core.lua's defaults keep looting working, with no Lua errors.
SKIP_FILES = { ["LagLensReports.lua"] = true }
local ns = LOGIN()
OPEN_LOOT({ { id = 101 }, { id = 103 } })
EXPECT("loots without LagLensReports.lua", LOOTED(101) and LOOTED(103), LOOTED_LIST())
END_LOOT()
FIRE("ADDON_ACTION_BLOCKED", "PickyLooter", "LootSlot")
EXPECT("blocked warning still prints", ns.state.blocked == true)

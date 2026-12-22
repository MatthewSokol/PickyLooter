-- Skinner rules: every grey on a skinnable corpse is looted when a skinner is around.
local ns = LOGIN()
local db = PickyLooterDB
EXPECT("defaults: skinSelf on, skinParty off", db.skinSelf == true and db.skinParty == false)

STUB_SKINS, STUB_CORPSE = true, "skinnable"
EXPECT("Skinning detected", ns.KnowsSkinning())
OPEN_LOOT({ { id = 100 } })
EXPECT("I skin, skinnable corpse: cheap grey looted", LOOTED(100))
END_LOOT()
STUB_CORPSE = "plain"
OPEN_LOOT({ { id = 100 } })
EXPECT("I skin, corpse not skinnable: cheap grey left", not LOOTED(100))
END_LOOT()
STUB_CORPSE = nil
OPEN_LOOT({ { id = 100 } })
EXPECT("I skin, corpse unreadable: looted (counts as skinnable)", LOOTED(100))
END_LOOT()
SLASH("skin off")
STUB_CORPSE = "skinnable"
OPEN_LOOT({ { id = 100 } })
EXPECT("skin off: cheap grey left", not LOOTED(100))
END_LOOT()

STUB_SKINS = false
EXPECT("no Skinning", not ns.KnowsSkinning())
SLASH("party on")
OPEN_LOOT({ { id = 100 } })
EXPECT("party on but solo: left", not LOOTED(100))
END_LOOT()
STUB_GROUP = true
OPEN_LOOT({ { id = 100 } })
EXPECT("party on, in a group: looted", LOOTED(100))
END_LOOT()
STUB_CORPSE = "plain"
OPEN_LOOT({ { id = 100 } })
EXPECT("party on, not skinnable: left", not LOOTED(100))
END_LOOT()
SLASH("party off")
STUB_CORPSE = "skinnable"
OPEN_LOOT({ { id = 100 } })
EXPECT("party off: left", not LOOTED(100))
END_LOOT()

EXPECT_JOURNAL({ "acc-lootall-skinner-self", "acc-lootall-skinner-party" })

-- C_TooltipInfo reads the corpse without a tooltip frame; a secret line counts as unreadable (skinnable).
SLASH("skin on")
STUB_SKINS, STUB_CORPSE, STUB_TIPINFO_CALLS = true, "secret", 0
OPEN_LOOT({ { id = 100 } })
EXPECT("secret tooltip line: looted (counts as skinnable)", LOOTED(100))
EXPECT("read through C_TooltipInfo", STUB_TIPINFO_CALLS > 0)
END_LOOT()
EXPECT("no scan tooltip frame made", rawget(_G, "PickyLooterScanTip") == nil)

-- Without C_TooltipInfo: the scan tooltip, hidden after reading.
local saved = C_TooltipInfo
C_TooltipInfo = nil
STUB_CORPSE = "plain"
OPEN_LOOT({ { id = 100 } })
EXPECT("scan tooltip, not skinnable: left", not LOOTED(100))
END_LOOT()
STUB_CORPSE = "skinnable"
OPEN_LOOT({ { id = 100 } })
EXPECT("scan tooltip, skinnable: looted", LOOTED(100))
END_LOOT()
local tip = rawget(_G, "PickyLooterScanTip")
EXPECT("scan tooltip hidden after reading", tip and not (tip.IsShown and tip:IsShown()))
C_TooltipInfo = saved

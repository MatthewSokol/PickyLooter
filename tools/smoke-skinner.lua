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

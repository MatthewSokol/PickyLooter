-- Load and log in: saved settings get their defaults and the journal records the login.
local ns = LOGIN()
local db = PickyLooterDB
for k, v in pairs(ns.DEFAULTS) do EXPECT("default " .. k, db[k] == v, tostring(db[k])) end
EXPECT("fresh install: chat logging off, nothing saved", db.chatLog == nil and ns.ChatLevel() == "off")
EXPECT("no events missing", next(ns.missingEvents) == nil)
EXPECT_JOURNAL({ "smoke-login" })

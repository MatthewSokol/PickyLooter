-- Chat logging levels: off by default, a saved choice is kept, the one-time migration, /picky log and
-- /picky debug, the panel dropdown.
PickyLooterDB = { minCopper = 100 } -- an existing install, no saved chat level, on a dev build
local ns = LOGIN()
local db = PickyLooterDB
EXPECT("existing dev install keeps basic once", db.chatLog == "basic" and db.chatLogMigrated == true)

local function Again(fresh) db.chatLog, db.chatLogMigrated = nil, nil; ns.MigrateChatLevel(fresh) end
Again(true)
EXPECT("fresh install starts at off", db.chatLog == nil and ns.ChatLevel() == "off")
STUB_VERSION = "1.2.0"
Again(false)
EXPECT("existing release install starts at off", db.chatLog == nil)
db.debug = true
Again(false)
EXPECT("old debug = true becomes verbose", db.chatLog == "verbose" and db.debug == nil)
db.chatLog = "basic"
ns.MigrateChatLevel(false)
EXPECT("migration runs once: a saved choice is never reset", db.chatLog == "basic")

local n = #STUB_CHAT
ns.Log("basic", "routine line")
ns.Log("verbose", "detail line")
EXPECT("basic: routine lines show, detail doesn't", CHAT_SINCE(n):find("routine line") and not CHAT_SINCE(n):find("detail line"))
SLASH("log off")
n = #STUB_CHAT
ns.Log("basic", "routine line")
EXPECT("off: no log lines", #STUB_CHAT == n)
EXPECT("off: log lines still kept for Mechanic", ns.debugBuffer[#ns.debugBuffer] == "routine line")
SLASH("log verbose")
EXPECT("/picky log verbose", db.chatLog == "verbose")
SLASH("log loud")
EXPECT("unknown level refused", db.chatLog == "verbose")
SLASH("log basic")
SLASH("debug")
EXPECT("/picky debug: verbose", db.chatLog == "verbose")
SLASH("debug")
EXPECT("/picky debug again: back to basic, not the default", db.chatLog == "basic")

local choices = DROPDOWN_CHOICES("PickyLooterLogDropDown")
EXPECT("release build, basic saved: Off and Basic offered", #choices == 2)
STUB_VERSION = "v1.2.0-3-gabc1234"
choices = DROPDOWN_CHOICES("PickyLooterLogDropDown")
EXPECT("dev build: Verbose offered too", #choices == 3 and choices[3].arg1 == "verbose")
EXPECT("current level ticked", choices[2].checked == true and choices[2].tooltipText ~= nil)
CALL("pick Off", choices[1].func, nil, "off")
local _, text = DROPDOWN_CHOICES("PickyLooterLogDropDown")
EXPECT("picking Off saves it and shows it", db.chatLog == "off" and text == "Off")

db.chatLog, db.chatLogBefore = nil, nil -- never picked: off
SLASH("debug")
SLASH("debug")
EXPECT("/picky debug twice from an unsaved off: back to off", ns.ChatLevel() == "off")

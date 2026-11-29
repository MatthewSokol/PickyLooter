-- /picky and the settings panel.
local ns = LOGIN()
local db = PickyLooterDB
EXPECT("settings panel registered", STUB_CATEGORY and STUB_CATEGORY.name == "PickyLooter")
local ok, _, failed = ns.RunTests()
EXPECT("self-tests pass", ok, failed .. " failed")

local n = #STUB_CHAT
SLASH("")
EXPECT("bare /picky shows the status", CHAT_SINCE(n):find("Loots grey stacks") ~= nil)
n = #STUB_CHAT
SLASH("help")
EXPECT("/picky help lists commands and names settings", CHAT_SINCE(n):find("/picky settings") ~= nil)
n = #STUB_CHAT
SLASH("?")
EXPECT("/picky ? is help", CHAT_SINCE(n):find("/picky settings") ~= nil)
n = #STUB_CHAT
SLASH("banana")
EXPECT("unknown word: one line", #STUB_CHAT == n + 1 and STUB_CHAT[#STUB_CHAT]:find("Unknown command 'banana'") ~= nil)
SLASH("off")
EXPECT("/picky off", db.enabled == false)
OPEN_LOOT({ { id = 101 } })
EXPECT("/picky off: nothing looted", #STUB_LOOTED == 0)
END_LOOT()
SLASH("on")
EXPECT("/picky on", db.enabled == true)

SLASH("min 2g 5s")
EXPECT("/picky min 2g 5s", db.minCopper == 20500, db.minCopper)
OPEN_LOOT({ { id = 101 } })
EXPECT("3s grey left with a 2g 5s minimum", not LOOTED(101))
END_LOOT()
SLASH("min banana")
EXPECT("bad amount changes nothing", db.minCopper == 20500)
SLASH("min 1s")

SLASH("stack on")
EXPECT("/picky stack on", db.fullStack == true)
SLASH("stack off")
EXPECT("/picky stack off", db.fullStack == false)
SLASH("room 5")
EXPECT("/picky room 5", db.roomSlots == 5)
SLASH("room off")
EXPECT("/picky room off", db.roomSlots == 0)
SLASH("room -3")
EXPECT("negative room refused", db.roomSlots == 0)
SLASH("close off")
EXPECT("/picky close off", db.closeWhenDone == false)
SLASH("close")
EXPECT("/picky close toggles", db.closeWhenDone == true)
SLASH("report on")
EXPECT("/picky report on", db.report == true)
SLASH("report off")

local cvar = STUB_CVARS.autoLootDefault
SLASH("autoloot off")
EXPECT("/picky autoloot is gone: Blizzard's setting untouched", STUB_CVARS.autoLootDefault == cvar
  and STUB_CHAT[#STUB_CHAT]:find("Unknown command") ~= nil)

for _, word in ipairs({ "settings", "options", "config" }) do
  STUB_OPENED = nil
  SLASH(word)
  EXPECT("/picky " .. word .. " opens the panel", STUB_OPENED == 42)
  STUB_OPENED = nil
  CALL("/pickylooter " .. word, SlashCmdList.PICKYLOOTER, word)
  EXPECT("/pickylooter " .. word .. " opens the panel", STUB_OPENED == 42)
end
CALL("panel OnShow", STUB_CATEGORY.panel:GetScript("OnShow"))
local before = #STUB_CHAT
CALL("Run self-tests button", ns.testButton:GetScript("OnClick"))
EXPECT("Run self-tests button runs them", CHAT_SINCE(before):find("passed") ~= nil)
SLASH("debug")
EXPECT("debug switches verbose on", db.chatLog == "verbose")
SLASH("debug")
SLASH("test")
EXPECT("debug lines kept", #ns.debugBuffer > 0)
EXPECT_JOURNAL({ "smoke-login", "smoke-selftest", "acc-settings" })

-- The demo tour and the Welcome / What's new popups.
local ns = LOGIN() -- a fresh install
local db = PickyLooterDB
db.report, db.minCopper = false, 500
local before = {}
for k, v in pairs(db) do if type(v) ~= "table" then before[k] = v end end

-- Welcome on a fresh install, once login settles; Take the tour runs the tour.
FIRE("PLAYER_ENTERING_WORLD")
RUN_TIMERS()
EXPECT("fresh install: Welcome popup", PickyLooterWhatsNew and PickyLooterWhatsNew:IsShown()
  and PickyLooterWhatsNew.heading:GetText() == "Welcome to PickyLooter")
CALL("close the popup", PickyLooterWhatsNew.Hide, PickyLooterWhatsNew)
CALL("closing runs onHide", PickyLooterWhatsNew:GetScript("OnHide"), PickyLooterWhatsNew)
EXPECT("closing saves lastSeenVersion", db.lastSeenVersion == ns.RunningVersion(), tostring(db.lastSeenVersion))
before.lastSeenVersion = db.lastSeenVersion
local journalBefore = #(db.journal or {})

-- The tour: every step, then off.
local n = #STUB_CHAT
SLASH("demo")
EXPECT("/picky demo starts the tour", ns.demo ~= nil and PickyLooterTour:IsShown())
EXPECT("tour step 1 judges the made-up corpse", CHAT_SINCE(n):find("Chipped Boar Tusk") ~= nil)
EXPECT("the tour opens the settings", STUB_OPENED == 42)
EXPECT("settings read the tour's copy", ns.DB() ~= db and ns.DB().minCopper == 100)
for i = 2, #ns.DEMO_STEPS do SLASH("demo next") end
EXPECT("next reaches the last step", CHAT_SINCE(n):find("Your turn") ~= nil)

-- While it runs: settings changes go to the copy, and nothing is looted.
SLASH("min 3g")
SLASH("stack on")
SLASH("log verbose")
EXPECT("settings changes stay in the copy", db.minCopper == 500 and db.fullStack == false and ns.DB().minCopper == 30000)
n = #STUB_CHAT
OPEN_LOOT({ { id = 101 }, { kind = "money" } })
EXPECT("the tour loots nothing", #STUB_LOOTED == 0, LOOTED_LIST())
EXPECT("and says why", CHAT_SINCE(n):find("Not in demo mode") ~= nil)
END_LOOT()
-- SLASH runs timers; CALL doesn't, so these see the window before time passes.
CALL("/picky demo leftover", SlashCmdList.PICKYLOOTER, "demo leftover")
EXPECT("leftover: the stand-in window shows every slot", PickyLooterDemoLoot and PickyLooterDemoLoot:IsShown()
  and PickyLooterDemoLoot.rows[1]:IsShown() and PickyLooterDemoLoot.mark:IsShown())
RUN_TIMERS()
local rows = PickyLooterDemoLoot.rows
EXPECT("leftover: looted slots gone, the two cheap greys stay", not rows[1]:IsShown() and not rows[2]:IsShown() and not rows[3]:IsShown()
  and rows[6]:IsShown() and rows[7]:IsShown())
EXPECT("leftover: a verbose line per slot", CHAT_SINCE(n):find("Slot 7 %(item, q0 x1%): skip, cheap grey") ~= nil, CHAT_SINCE(n))
EXPECT("leftover: still nothing looted", #STUB_LOOTED == 0)
SLASH("demo shots")
EXPECT("screenshot mode hides its marker", PickyLooterDemoLoot.mark:IsShown() == false)
SLASH("demo shots")
SLASH("demo next")
EXPECT("the next step hides the stand-in window", not PickyLooterDemoLoot:IsShown())
SLASH("demo close")
EXPECT("close step closes the window again", ns.DB().closeWhenDone == true)
local m = #STUB_CHAT
CALL("/picky demo leftover", SlashCmdList.PICKYLOOTER, "demo leftover")
CALL("/picky demo next", SlashCmdList.PICKYLOOTER, "demo next")
RUN_TIMERS()
EXPECT("leaving the step hides it, and stale timers stay quiet", not PickyLooterDemoLoot:IsShown()
  and not CHAT_SINCE(m):find("Slot 1"))
SLASH("demo back")
SLASH("demo skin")
EXPECT("a step by name", CHAT_SINCE(n):find("Skinners get empty corpses") ~= nil)
SLASH("demo list")
SLASH("demo banana")
SLASH("demo shots")
EXPECT("dev build: screenshot mode", ns.demoShots == true)
SLASH("demo shots")
SLASH("demo off")
EXPECT("/picky demo off ends it", ns.demo == nil and not PickyLooterTour:IsShown())

for k, v in pairs(before) do EXPECT("saved " .. k .. " untouched", db[k] == v, tostring(db[k])) end
for k in pairs(db) do
  if type(db[k]) ~= "table" and before[k] == nil then print("FAIL  the tour saved " .. k) end
end
-- Ending early (one step for a screenshot) writes nothing: it isn't a failed test.
local early = #db.journal
SLASH("demo stack")
SLASH("demo off")
EXPECT("an early end writes no journal entry", #db.journal == early, #db.journal - early)
local seen = JOURNAL_SEEN()
EXPECT("the journal has only the tour's end", #db.journal == journalBefore + 1 and seen["acc-demo-tour"] == true)

-- After the tour, looting works again.
OPEN_LOOT({ { kind = "money" } })
EXPECT("looting is back after the tour", #STUB_LOOTED == 1)
END_LOOT()

-- What's new: on demand, and after an upgrade from an older version.
SLASH("whatsnew")
EXPECT("/picky whatsnew shows What's new", PickyLooterWhatsNew.heading:GetText() == "What's new")
local lines = ns.WhatsNewSince("0.0.1", "0.1.0")
EXPECT("upgrade from 0.0.1 has highlights", #lines >= 1)
EXPECT("no highlights since this version", #ns.WhatsNewSince("0.1.0", "0.1.0") == 0)
EXPECT("dev build previews the newest", ns.RunningVersion() == ns.WhatsNew[1].v, ns.RunningVersion())
SLASH("help")
EXPECT("help lists demo and whatsnew", CHAT_SINCE(n):find("demo") and CHAT_SINCE(n):find("whatsnew"))
local ok, _, failed = ns.RunTests()
EXPECT("self-tests pass", ok, failed .. " failed")

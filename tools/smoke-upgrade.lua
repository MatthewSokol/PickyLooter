-- An upgrade from 0.0.1 (saved data, no lastSeenVersion): What's new once, not Welcome; never in combat.
PickyLooterDB = { minCopper = 100, chatLog = "basic", chatLogMigrated = true }
local ns = LOGIN()
STUB_COMBAT = true
FIRE("PLAYER_ENTERING_WORLD")
RUN_TIMERS()
EXPECT("in combat: no popup yet", PickyLooterWhatsNew == nil or not PickyLooterWhatsNew:IsShown())
STUB_COMBAT = false
FIRE("PLAYER_REGEN_ENABLED")
EXPECT("after combat: What's new", PickyLooterWhatsNew and PickyLooterWhatsNew:IsShown()
  and PickyLooterWhatsNew.heading:GetText() == "What's new")
EXPECT("it lists the highlights", PickyLooterWhatsNew.body:GetText():find("/picky demo") ~= nil)
CALL("close it", PickyLooterWhatsNew:GetScript("OnHide"), PickyLooterWhatsNew)
EXPECT("seen: this version", PickyLooterDB.lastSeenVersion == ns.WhatsNew[1].v, tostring(PickyLooterDB.lastSeenVersion))
EXPECT("chat level kept", PickyLooterDB.chatLog == "basic")
-- A later login on the same version shows nothing.
PickyLooterWhatsNew:Hide()
ns.MaybeWhatsNew()
EXPECT("same version: no popup", not PickyLooterWhatsNew:IsShown())

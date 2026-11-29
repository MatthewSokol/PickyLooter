# PickyLooter

WoW **Forever** addon (interface 16001; the TOC also lists Classic Era 11509). The addon lives in `PickyLooter/`; `README.md` documents its features.

Pipeline: `.devroutine/pipeline.json`, run with the dev-routine skill (`pipeline.js loop` after every edit). The wow-mod-dev skill covers the rest (check, install, verify, branch and PR, no merge until tested in game, "How to test"); wow-mod-debug covers bugs. Debug command: `/picky debug`; self-tests: `/picky test`.

## Repo specifics

- **Checks:** `node tools/check-all.js` (TOC, changelog, Lua structure, smoke tests in a Lua VM via `tools/harness.js` + `tools/wowstub.lua`). A bare `|` in chat text is a WoW escape: write `||` (the harness fails on it).
- **Files:** `Core.lua` (settings, the rule `ns.Decide`, the loot window), `Skinner.lua` (skinner loot-all rules), `Options.lua` (`/picky`, the panel), `Tests.lua` (self-tests), `Mechanic.lua` (optional).
- **Mechanic is never a dependency** (`## OptionalDeps: !Mechanic` only sets load order). Expose state through `ns`, not new globals. Register events through `ns.RegisterEvents`, which skips events this client doesn't have and reports them in the `client.events` test. A call to a new WoW API goes into the `client.api` test.
- **Self-tests never loot, close windows or change settings or saved data.**
- **Test journal:** `ns.Journal(step, ok, info)` / `ns.JournalOnce` record `TESTING.md` steps, stamped with the build version. Counts and kinds only: never item, character or player names. `tools/release-check.js` reads it after the game exits (`wow-env.js watch -- node tools/release-check.js`).
- **Releases:** versions come from the tag (the `.toc` says `@project-version@`); `package.ps1` builds `dist/PickyLooter-<version>.zip` from the `vX.Y.Z` tag, `tools/verify-zip.ps1` checks it. Lightweight tags only. `TESTING.md` is the standing next-release checklist.

## Rules

- Looting runs only inside a loot window the player opened, and only while Blizzard's Auto Loot is off for that window. Never confirm bind-on-pickup prompts or rolls for the player, and never loot without an open window.
- Never change Blizzard's Auto Loot (or any other game setting). While it's on, PickyLooter only says so once per session.
- If the client ever blocks `LootSlot` (`ADDON_ACTION_BLOCKED`), PickyLooter stops trying for the session. The fallback would be highlighting slots for the player to click: see `BACKLOG.md`.
- Not compatible with fast auto-loot addons that need Blizzard's Auto Loot on (SpeedyAutoLoot): the README says so.

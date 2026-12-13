# PickyLooter

WoW **Forever** addon (interface 16001; the TOC also lists Classic Era 11509). The addon lives in `PickyLooter/`; `README.md` documents its features.

Pipeline: `.devroutine/pipeline.json`, run with the dev-routine skill (`pipeline.js loop` after every edit). The wow-mod-dev skill covers the rest (check, install, verify, branch and PR, no merge until tested in game, "How to test"); wow-mod-debug covers bugs. Debug command: `/picky debug`; self-tests: `/picky test`.

## Repo specifics

- **Checks:** `node tools/check-all.js` (TOC, changelog, Lua structure, smoke tests in a Lua VM via `tools/harness.js` + `tools/wowstub.lua`). A bare `|` in chat text is a WoW escape: write `||` (the harness fails on it).
- **Files:** `Core.lua` (settings, the rule `ns.Decide`, the loot window), `Skinner.lua` (skinner loot-all rules), `Options.lua` (`/picky`, the panel), `Tests.lua` (self-tests), `Mechanic.lua` (optional).
- **Mechanic is never a dependency** (`## OptionalDeps: !Mechanic` only sets load order). Expose state through `ns`, not new globals. Register events through `ns.RegisterEvents`, which skips events this client doesn't have and reports them in the `client.events` test. A call to a new WoW API goes into the `client.api` test.
- **Self-tests never loot, close windows or change settings or saved data.**
- **Test journal:** `ns.Journal(step, ok, info)` / `ns.JournalOnce` record `TESTING.md` steps, stamped with the build version. Counts and kinds only: never item, character or player names. `tools/release-check.js` reads it after the game exits (`wow-env.js watch -- node tools/release-check.js`).
- **Releases:** versions come from the tag (the `.toc` says `@project-version@`); `package.ps1` builds `dist/PickyLooter-<version>.zip` from the `vX.Y.Z` tag, `tools/verify-zip.ps1` checks it. Lightweight tags only, plain `vX.Y.Z`, pushed by name. `TESTING.md` is the standing next-release checklist.
- **Shipping:** pushing a `vX.Y.Z` tag that's on main runs `.github/workflows/release.yml`: checks, `package.ps1` under pwsh, the zip check, then `tools/cf-upload.js` uploads to CurseForge project 1840675 as `CF_RELEASE_TYPE` (beta by default). Every candidate ships as a Beta; a Release promotes that file with the user's go-ahead. A mod's first full release is 1.0.0. A manual run or a branch push touching the release files is a dry run. Needs the `CF_API_KEY` secret (the user's step) and `CF_GAME_VERSION=1.60.1`; CurseForge's GitHub packaging webhook must stay disconnected. While PickyLooter is parked, push no tags.

## Rules

- Looting runs only inside a loot window the player opened, and only while Blizzard's Auto Loot is off for that window. Never confirm bind-on-pickup prompts or rolls for the player, and never loot without an open window.
- Never change Blizzard's Auto Loot (or any other game setting). While it's on, PickyLooter only says so once per session.
- If the client ever blocks `LootSlot` (`ADDON_ACTION_BLOCKED`), PickyLooter stops trying for the session. The fallback would be highlighting slots for the player to click: see `BACKLOG.md`.
- Not compatible with fast auto-loot addons that need Blizzard's Auto Loot on (SpeedyAutoLoot): the README says so.

## Demo

`/picky demo` (`Demo.lua`) walks through the features with a made-up wolf corpse judged by the real rule (`ns.Decide`) in chat, beside the real settings window, which shows an in-memory copy of the settings (`ns.demo.db`, read through `ns.DB()`). `ns.DemoBlocks` in `Pass`/`Finish` is the one guard: no `LootSlot` or `CloseLoot` while it runs, and `ns.Journal` writes nothing. `/picky demo shots` (dev only, `DemoShots.lua` in the TOC's `#@do-not-package@` block) hides the DEMO markers for screenshots. A feature added later gets its step here and in `Demo.lua`.

| Step | What it shows | Screenshot |
|---|---|---|
| `picky` | The made-up corpse at a 1s minimum: money, white, quest item and two greys looted, two cheap greys left | Settings + chat verdicts |
| `leftover` | A stand-in loot window (`DemoLoot.lua`, marked DEMO) takes the looted slots one by one with the verbose chat line for each; close-the-window off, so the two cheap greys stay | Loot window with only the greys (+ chat lines; GIF) |
| `stack` | Full-stack value on: the 14c Broken Tooth (stacks to 10) is now looted, the Feeble Sword still left | Full-stack box ticked |
| `close` | The window closes on cheap greys; the chat report line | Report line in chat |
| `room` | Bag-room rule at 10 slots with 14 free: every grey looted | Room box at 10 |
| `skin` | Skinner rule: every grey from a skinnable corpse | Skinning section |
| `autoloot` | Blizzard's Auto Loot must be off; Shift takes everything | Auto Loot line |
| `start` | How to start for real and replay the tour | Tour panel |

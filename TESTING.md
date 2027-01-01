# Release testing checklist

The standing checklist for the next release. When a unit of work starts, its rows go in as their own group under 2.2 (`2.2.n <title> (#PR)`). After a release ships, the released groups go and the standing rows are unticked.

Every row starts with an outline id, so you can say "2.2.1.3 is in trouble". Journal step ids in backticks (`acc-loot-worth`) name what the game recorded. Rows tagged **`auto executed · <trigger>`** are run by Claude; **`auto validated`** rows are proven by the journal, the gate or a script (you can only Override them, with a note); untagged rows need your eyes. A problem you note on any row is a failed test: it blocks the release unless you defer it.

```
Build under test: <commit> (<git describe>), stamped <date>        Open problems: 0
Waiting since the last release (1.0.1 Release, promoted 2027-01-01 at its Beta deadline on the user's go-ahead): 0 changes; 2.2.25.2 moved to the testing backlog (known issue in the 1.0.1 notes)
```

`wow-env` means `node ~/.claude/skills/wow-mod-dev/scripts/wow-env.js`. The game must be fully closed for every wow-env command.

<details open><summary><strong>1 Stage 1: automated</strong> · 1 / 2</summary>

- [ ] 1.1 `[P2]` `pipeline.js prep <version>` passed in a clean checkout: check, smoke tests, gate tests, package, verifyPackage `auto executed · when you say you're ready` `auto validated`
- [ ] 1.2 `[P2]` `node tools/check-all.js --release` is GREEN `auto executed · after prep` `auto validated`

</details>

<details open><summary><strong>2.1 Stage 2: <code>_forever_</code> smoke</strong> · 0 / 8</summary>

- [ ] 2.1.1 `[P2]` `wow-env snapshot pre-smoke --client forever` `auto executed · game closed`
- [ ] 2.1.2 `[P2]` Clean install: `wow-env profile clean --addon PickyLooter`, install, restart the game. No Lua errors (`smoke-login`, `smoke-selftest`) `auto validated`
- [ ] 2.1.3 `[P3]` Without Mechanic: `wow-env profile disable !Mechanic Mechanic`, `/reload`. No errors, nothing mentions Mechanic `auto validated`
- [ ] 2.1.4 `[P2]` No other addons: `wow-env profile only PickyLooter !BugGrabber BugSack`. `/picky test` passes (`smoke-selftest`) `auto validated`
- [ ] 2.1.5 `[P3]` Bare command and help: `/picky` shows the status, `/picky help` (or `?`) lists the commands, an unknown word gets one line. `/picky settings` and `/picky options` open the panel, and so does `/pickylooter settings`
- [ ] 2.1.6 `[P3]` Self-tests, both ways: `/picky test` and the panel's **Run self-tests** button each print the results (`smoke-selftest`) `auto validated`
- [ ] 2.1.7 `[P2]` Chat logging: a fresh install is at off. `/picky log basic` and the settings dropdown agree, the dropdown ticks the current level and each choice has a tooltip, and `/reload` keeps the choice. Basic shows a line when a window closes on cheap greys; verbose adds one per slot
- [ ] 2.1.8 `[P2]` `wow-env restore --client forever` `auto executed · after you say the pass is done`

</details>

<details open><summary><strong>2.2 Stage 2: <code>_forever_</code> acceptance</strong> · 0 / 23</summary>

Start with `/picky debug` on and BugSack open.

<details open><summary><strong>2.2.1 Loot greys by stack value, options, skinner (#1, #2, #3) [P2]</strong> · 0 / 19</summary>

- [ ] 2.2.1.1 `[P2]` With Blizzard Auto Loot on, the first loot of the session says PickyLooter isn't filtering, once (`acc-autoloot-warn`) `auto validated`
- [ ] 2.2.1.2 `[P2]` Turning Auto Loot off in the game's options lets PickyLooter filter; PickyLooter never changes that setting (`/picky autoloot` is an unknown command)
- [ ] 2.2.1.3 `[P2]` Right-clicking a corpse loots the money, whites, greens and quest items without a click on each slot. No "blocked" message (`acc-loot-unblocked` never appears)
- [ ] 2.2.1.4 `[P2]` A grey stack worth at least the minimum is looted (`acc-loot-worth`) `auto validated`
- [ ] 2.2.1.5 `[P2]` A grey stack worth less stays on the corpse, and the window closes (`acc-skip-cheap`) `auto validated`
- [ ] 2.2.1.6 `[P3]` The corpse still sparkles, and right-clicking it again shows only the cheap grey
- [ ] 2.2.1.7 `[P2]` Stack size counts: 3 × 40c (1s 20c) is looted with a 1s minimum
- [ ] 2.2.1.8 `[P2]` Shift + right-click takes everything, cheap greys included
- [ ] 2.2.1.9 `[P3]` `/picky min 5s` raises the minimum: a 3s grey now stays
- [ ] 2.2.1.10 `[P3]` `/picky close off`: the window stays open with the cheap grey in it
- [ ] 2.2.1.11 `[P3]` `/picky report on`: one chat line per corpse with how many were left
- [ ] 2.2.1.12 `[P3]` `/picky room 10` with 10+ free slots: every grey is looted (`acc-lootall-bag-room`) `auto validated`
- [ ] 2.2.1.13 `[P3]` A character with Skinning: cheap greys are looted from skinnable beasts (`acc-lootall-skinner-self`) `auto validated`, but not from humanoids
- [ ] 2.2.1.14 `[P4]` Grouped with `/picky party on`: cheap greys are looted from skinnable corpses (`acc-lootall-skinner-party`) `auto validated`. Solo, the option does nothing
- [ ] 2.2.1.15 `[P4]` Group loot: items being rolled on stay in the window, which doesn't close
- [ ] 2.2.1.16 `[P2]` A bind-on-pickup item still asks you to confirm
- [ ] 2.2.1.17 `[P3]` Full bags: the window stays open, no error spam
- [ ] 2.2.1.18 `[P2]` Esc → Options → AddOns → PickyLooter opens the panel; each setting matches `/picky` (`acc-settings`) `auto validated`
- [ ] 2.2.1.19 `[P2]` `/reload` keeps every setting

</details>

<details open><summary><strong>2.2.2 Full-stack value option (#5) [P3]</strong> · 0 / 3</summary>

- [ ] 2.2.2.1 `[P3]` `/picky stack on`, then a single cheap grey that stacks (say 10c, stacks to 20) is looted; `/picky debug` says "as a full stack" (`acc-loot-full-stack`) `auto validated`
- [ ] 2.2.2.2 `[P3]` With it on, a cheap grey that doesn't stack (a broken weapon or armor piece) still stays on the corpse
- [ ] 2.2.2.3 `[P3]` The panel's "Value stackable greys as a full stack" box matches `/picky stack`, and `/reload` keeps it

</details>

<details open><summary><strong>2.2.11 /picky debug returns to off (#11) [P4]</strong> · 0 / 1</summary>

- [ ] 2.2.11.1 `[backlog]` `[P4]` With chat logging at its default (off, never picked): `/picky debug` turns verbose on, a second `/picky debug` turns it back to off (the settings dropdown says Off, not Basic)

</details>

<details open><summary><strong>2.2.15 Feature status on the description page (#15) [P2]</strong> · 0 / 1</summary>

- [ ] 2.2.15.1 `[beta]` `[P2]` After pasting `docs/curseforge-description.md` into CurseForge (project 1840675, Description), the page shows a Feature status section: In Beta (this release's features) and no stale In Alpha list. Regenerate with `feature-status.js --write` after the Beta's GitHub release exists, before pasting

</details>

<details open><summary><strong>2.2.17 Demo tour and What's new popups (#17) [P2]</strong> · 1 / 6</summary>

- [ ] 2.2.17.1 `[backlog]` `[P2]` After installing this build over 0.0.1, the What's new popup shows once after login, with the 0.1.0 highlights; **Take the tour** starts the tour (`acc-whatsnew`) `auto validated`
- [ ] 2.2.17.2 `[backlog]` `[P3]` `/picky demo`: walk every step with Next (8/8). The tour panel sits beside the settings window, the window says DEMO, and each step's lines show in the panel and in chat (`acc-demo-tour`) `auto validated`
- [ ] 2.2.17.3 `[backlog]` `[P2]` During the tour, loot a corpse: nothing is looted, chat says auto-looting is paused. After **End tour**, `/picky` shows your own settings and looting works again
- [ ] 2.2.17.4 `[P2]` A clean install (`wow-env profile clean --addon PickyLooter`) shows the Welcome popup once (`acc-welcome`) `auto validated`
- [x] 2.2.17.5 `[beta]` Right after a `/reload`, `/picky demo picky`: the minimum box shows 1s and the bag-slots box 0 (not empty) · seen 2026-12-17 in the settings retake
- [ ] 2.2.17.6 `[backlog]` `[P3]` After `/picky demo off`, `/picky settings` shows your own values in both boxes

</details>

<details open><summary><strong>2.2.18 Leftover demo: a stand-in loot window (#18) [P3]</strong> · 0 / 3</summary>

- [ ] 2.2.18.1 `[backlog]` `[P3]` `/picky demo leftover`: a window titled Made-up Wolf, marked DEMO, shows 7 slots; after a moment the money, Linen Cloth, Prairie Wolf Heart, Worn Mail Vest and Chipped Boar Tusks vanish one by one, each with a grey `Slot n (...)` chat line; Broken Tooth and Feeble Sword stay, and the window stays open
- [ ] 2.2.18.2 `[backlog]` `[P3]` Next, Back or End tour hides the stand-in window; nothing was looted or saved (`/picky` shows your own settings after End tour)
- [ ] 2.2.18.3 `[P4]` Dev build: `/picky demo shots` hides the stand-in window's DEMO marker too, and a second `/picky demo shots` brings it back

</details>

<details open><summary><strong>2.2.24 LagLens reports (#24) [P2]</strong> · 1 / 3</summary>

- [x] 2.2.24.1 `[beta]` `[P1]` Litmus, with LagLens on: restart the game fully (a new file: `/reload` won't load it), no Lua errors; loot two corpses, then `/laglens api` lists PickyLooter with its counts (windows, passes, slots read) and its state (on, window open, min copper) — passed 2026-12-21 at Skull Rock (minimum 51c), the user's word
- [ ] 2.2.24.2 `[backlog]` `[P3]` With LagLens off (AddOns list), PickyLooter loots as usual and `/picky test` passes, with a warning that LagLens isn't loaded
- [ ] 2.2.24.3 `[backlog]` `[P2]` (was `[release]`; 1.0.0 promoted before it ran, 2026-12-22) After a few days of play, LagLens's saved data shows no performance issue from PickyLooter: no snapshot with it in `cpu.top`, no watch snapshot triggered by it, and `watchLog.PickyLooter` low (`maxMs`, `slowFrames`); no Lua errors from it `auto validated · LagLens.lua`

</details>

<details open><summary><strong>2.2.25 Skinner tooltip: no health bar errors (#25) [P0]</strong> · 0 / 2</summary>

- [x] 2.2.25.1 `[beta]` `[P0]` On the character with Skinning, `/reload`, then loot 10 or more skinnable corpses, some targeted and some under the mouse: no `HealthBar.lua:8` error in BugSack, and every grey on a skinnable corpse is looted (cheap ones too) `auto validated · !BugGrabber.lua` for the errors · passed 2026-12-24 in normal play: Skinner rule ran on g7fdf2fa (journal `acc-lootall-skinner-self`), no PickyLooter errors in BugGrabber sessions 22-115 (the only one is the pre-fix session 21); corpse count not journaled (once per session)
- [ ] 2.2.25.2 `[backlog]` `[P2]` Soft check, LagLens: `watchLog.PickyLooter` stays under about 1 ms `maxMs` with `slowFrames` 0. A hitch snapshot with a loot+ mark charged to PickyLooter doesn't fail this row: it goes to Perf Tuning as a report (outside stalls get charged to whatever code is running) `auto validated · LagLens.lua`

</details>

- [ ] 2.2.3 `[P2]` Gate: exit the game; `node tools/release-check.js` is GREEN (journal for this build, no PickyLooter errors) `auto executed · game exits` `auto validated`

</details>

<details open><summary><strong>3 Deploy</strong> · 0 / 0</summary>

Deploy steps come from `pipeline.js prep` (`RELEASE.md`), written only when every row above passed.

</details>

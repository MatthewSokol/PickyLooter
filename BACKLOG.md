# Backlog

Work to pick from. One line per item: `- [ ] P3 **Title:** what and why (source; level)`, P0–P5 after the box (untagged counts as P3).

## Inbox

## Next

- [ ] P1 **Screenshot sitting 2026-12-31 9:30 AM:** new `docs/screenshots/skinner-chat.png` from `/picky demo skin` (the Skinner rule, shipped 0.0.1, has no picture); checklist page https://claude.ai/artifact/857pBvrEHwFWeDMorGNSbb; game swap to PickyLooter + BugGrabber + BugSack, restore after; crop, README + listing caption, gallery upload (Broad tasks booking, 2026-12-30; level: none)
- [ ] P2 **CurseForge listing for 0.2.0:** upload the 6 images on the Images tab (docs/listing.md order), add the Relation Incompatible: SpeedyAutoLoot, then paste the regenerated description (TESTING 2.2.15.1); by hand, the shipped Beta's page has no images yet (0.2.0 Beta; none)
- [ ] P3 **LagLens relation:** plan page made 2026-12-22, waits on the user's ticks; add LagLens (project 1888231) as an Optional Dependency relation on CurseForge, through an approval page and backup (LagLens session, 2026-12-21; P3)
- [x] **Listing images:** a default logo is in `docs/logo.png` (replace it if you like); three or four screenshots and a 5 to 15 second GIF, in game with every name hidden (paths in `docs/listing.md`); needs the in-game test first (wow-mod-seo; none)
- [ ] P3 **Keywords check:** compare the name and summary in `docs/listing.md` with the sites' current results for "loot filter" and "auto loot" before the first upload (wow-mod-seo; none)
- [x] **TOC website:** `## X-Website` once there's a public page (wow-mod-seo; none)

## Later

- [ ] P4 **Settings in a fight:** `ns.OpenSettings` (Options.lua) calls Settings.OpenToCategory without checking InCombatLockdown(); in combat the game blocks it (ADDON_ACTION_BLOCKED). Print one chat line, wait for PLAYER_REGEN_ENABLED, then open the page (as Goal Getter / Draft Pick do); ride along with the next Options change (Perf Tuning row 46, 2026-12-31; patch)
- [ ] P4 **Screenshot retakes** #screenshot-retake: 1 minor shot from the 2026-12-18 listing sweep. Do it while working on this mod, or in the next broad screenshot sweep (screenshot sweep 2026-12-18; level: none)
  - [ ] P4 `docs/screenshots/minimum-settings.png`: the world faintly shows through Blizzard's see-through options panel (terrain and a dark silhouette left of centre, plain once brightened). Staging: only PickyLooter on (plus BugGrabber/BugSack if wanted), no demo running (`/picky demo off`), stand indoors with the camera against a dark wall, `/picky`, mouse off the panel; capture the PickyLooter title down to the Chat logging dropdown at the same scale; change no setting (chat logging stays as saved)
- [ ] P4 **Classic Era on CurseForge:** uploads list only WoW Forever (`CF_GAME_VERSION=1.60.1`) though the TOC also says 11509; add the Classic Era game version once a build has been played there (none)
- [ ] P5 **Highlight fallback:** if the client ever blocks LootSlot (`acc-loot-unblocked` fails), highlight qualifying loot slots for one click each instead (design note; minor)
- [ ] P5 **Per-character minimum:** optional per-character override of the minimum (idea; minor)

## Done

- [x] **README "What makes PickyLooter different":** a prominent section of true, checked bullets that compare features only (wow-mod-seo 0.2.0; none)
- [x] **Chat logging levels:** off, basic, verbose, set with a panel dropdown (and `/picky log off|basic|verbose`). Defaults to off on every build; a saved basic or verbose is never reset or overwritten. Replaces the `debug` on/off switch; it limits logging only, feature output and warnings always show (wow-mod-dev 1.13.0, ui.md §5; minor)
- [x] **Second way to run the self-tests:** a Run self-tests button in the panel, alongside `/picky test` (wow-mod-dev 1.7.0 two-triggers rule, ui.md §4; patch)
- [x] **`settings` subcommand:** add `settings` alongside `config`/`options` on both aliases (`/picky`, `/pickylooter`; `PickyLooter/Options.lua` ~line 71), plus the standing smoke row (wow-mod-dev 1.6.0 standard, ui.md §3; patch)
- [x] **Bare command and help:** bare `/picky` prints the status, which ui.md §6 keeps; added `/picky help` / `?` and a one-line reply for unknown words (wow-mod-dev 1.14.0; patch)

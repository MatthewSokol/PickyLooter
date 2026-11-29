# Backlog

Work to pick from. One line per item: `- [ ] **Title:** what and why (source; level)`.

## Inbox

## Next

- [ ] **Second way to test a decision:** `/picky test` is the only trigger; add Shift + right-click on a loot slot printing its decision, or a Test button in the panel (wow-mod-dev 1.7.0 two-triggers rule, ui.md §4; patch)
- [ ] **Chat logging levels:** off, basic, verbose, set with a panel dropdown (and `/picky log off|basic|verbose`). Defaults to off on every build; a saved basic or verbose is never reset or overwritten. Replaces the `debug` on/off switch; it limits logging only, feature output and warnings always show (wow-mod-dev 1.13.0, ui.md §5; minor)
- [ ] **README "What makes PickyLooter different":** a prominent section of true, checked bullets that compare features only (wow-mod-seo 0.2.0; none)

## Later

- [ ] **Highlight fallback:** if the client ever blocks LootSlot (`acc-loot-unblocked` fails), highlight qualifying loot slots for one click each instead (design note; minor)
- [ ] **Per-character minimum:** optional per-character override of the minimum (idea; minor)

## Done

- [x] **`settings` subcommand:** add `settings` alongside `config`/`options` on both aliases (`/picky`, `/pickylooter`; `PickyLooter/Options.lua` ~line 71), plus the standing smoke row (wow-mod-dev 1.6.0 standard, ui.md §3; patch)
- [x] **Bare command and help:** bare `/picky` prints the status, which ui.md §6 keeps; added `/picky help` / `?` and a one-line reply for unknown words (wow-mod-dev 1.14.0; patch)

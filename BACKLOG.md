# Backlog

Work to pick from. One line per item: `- [ ] **Title:** what and why (source; level)`.

## Inbox

## Next

- [ ] **`settings` subcommand:** add `settings` alongside `config`/`options` on both aliases (`/picky`, `/pickylooter`; `PickyLooter/Options.lua` ~line 71), plus the standing smoke row (wow-mod-dev 1.6.0 standard, ui.md §3; patch)
- [ ] **Second way to test a decision:** `/picky test` is the only trigger; add Shift + right-click on a loot slot printing its decision, or a Test button in the panel (wow-mod-dev 1.7.0 two-triggers rule, ui.md §4; patch)
- [ ] **Chat logging levels:** off (release default), basic (dev-build default), verbose; set with `/picky log off|basic|verbose` and a panel dropdown. Replaces the `debug` on/off switch; it limits logging only, feature output and warnings always show (wow-mod-dev 1.9.0 standard, ui.md §5; minor)

## Later

- [ ] **Highlight fallback:** if the client ever blocks LootSlot (`acc-loot-unblocked` fails), highlight qualifying loot slots for one click each instead (design note; minor)
- [ ] **Per-character minimum:** optional per-character override of the minimum (idea; minor)

## Done

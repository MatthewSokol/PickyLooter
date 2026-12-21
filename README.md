# PickyLooter (Grey Loot Filter)

A loot filter for greys: auto-loot everything **except grey (Poor) stacks worth less than a minimum you set**. A grey stack is
looted when its vendor value (sell price × stack size) is at or above the minimum; cheaper greys stay on
the corpse. Money, currency, quest items and anything better than grey are always looted.

For WoW Forever (interface 16001) and Classic Era (11509).

## What makes PickyLooter different

- **It judges greys by money, not just by quality.** A grey is looted when its stack's vendor value (sell price × stack size) reaches the minimum you set in gold, silver and copper.
- **Optionally, by what a full bag slot is worth.** `/picky stack on` counts a stackable grey as a full stack, so cheap greys that stack well still come along.
- **Cheap greys stay on the corpse,** and the loot window closes for you, instead of your bags filling with junk you'd sell for a copper.
- **It knows about skinning.** If you skin (or a group member does, when you say so), every grey is looted from skinnable corpses so they can be skinned.
- **Your settings are yours.** It never changes Blizzard's Auto Loot or any other game setting.

## Screenshots

![PickyLooter takes each slot worth having; only the cheap greys stay on the corpse](docs/screenshots/leftover.gif)

![What's left: the cheap greys, in the demo's stand-in loot window](docs/screenshots/leftover-loot-window.png)

![Verbose chat logging: each loot slot's decision and why](docs/screenshots/leftover-chat.png)

![The settings: the minimum in gold, silver and copper and every rule on one page](docs/screenshots/minimum-settings.png)

![Full-stack value: a 14c Broken Tooth stacks to 10, worth 1s 40c a bag slot, so it is looted](docs/screenshots/full-stack-chat.png)

![The chat report: one cheap grey stack left on the corpse, worth 55c](docs/screenshots/chat-report-chat.png)

Screenshots are from `/picky demo`, the built-in tour, with made-up settings.

## How it works

**New here? Type `/picky demo` for a two-minute tour of every feature.** It judges a made-up corpse with your settings window open, marked DEMO; it never loots, and nothing is saved.

- When a loot window opens, PickyLooter reads each slot and loots the ones that qualify.
- **Turn Blizzard's own Auto Loot off** (the game's options, Controls). It loots everything before an
  addon can choose, so while it's on PickyLooter does nothing but say so once per session. With it off,
  PickyLooter does the auto-looting.
- **Hold Shift** (your Auto Loot key) while looting to take everything the usual way.
- **Full-stack value (optional):** `/picky stack on` values a stackable grey as a full stack, what one
  bag slot holds, however few dropped. A 5c grey that stacks to 20 then counts as 1s.
- When only cheap greys are left, the loot window closes (optional), so the rest stays on the corpse.
- Locked slots (group rolls, loot that isn't yours) are left alone, and so are bind-on-pickup prompts:
  you still confirm those yourself.
- If an item's price isn't in the client's cache yet, PickyLooter waits up to a second for it. If the
  price never arrives, the item is looted, so nothing worth keeping is lost.
- Fishing and other loot windows follow the same rules.

## Options

`/picky` shows the status, and `/picky help` lists the commands. Esc → Options → AddOns → PickyLooter (or `/picky settings`, `/picky options`) has the same settings. `/pickylooter` works the same.

| Command | What it does |
|---|---|
| `/picky on` / `off` | Turn PickyLooter on or off |
| `/picky min 1g 2s 3c` | The minimum grey stack value (`50s`, `75c`, or a bare number of copper) |
| `/picky stack on` / `off` | Value stackable greys as a full stack (price × max stack size) instead of what dropped (default off) |
| `/picky close on` / `off` | Close the loot window when only cheap greys are left (default on) |
| `/picky report on` / `off` | One chat line per corpse saying how many cheap greys were left |
| `/picky room 10` / `off` | Loot every grey while at least 10 bag slots are free |
| `/picky skin on` / `off` | Loot every grey from skinnable corpses when you know Skinning (default on) |
| `/picky party on` / `off` | Same, while you're in a group with a skinner (the game doesn't show others' professions, so you say so) |
| `/picky log off` / `basic` / `verbose` | Chat logging (default off; also a dropdown in the settings). Basic adds a line when a window is closed on cheap greys; verbose adds a line per loot slot with the decision and why |
| `/picky debug` | Switch verbose logging on, and back to your previous level |
| `/picky demo` | A two-minute tour of every feature (`next`, `back`, `off`, or a step: `picky`, `leftover`, `stack`, `close`, `room`, `skin`, `autoloot`, `start`). Auto-looting pauses while it runs |
| `/picky whatsnew` | What's new in this version (also shown once after an update) |
| `/picky test` | Run the self-tests (they never loot or change settings); the panel's **Run self-tests** button does the same |

A corpse counts as skinnable when its tooltip says "Skinnable". When the corpse can't be read (you
looted it without targeting or hovering it), it counts as skinnable, so a skinner is never left with a
corpse they can't skin.

## Compatibility

PickyLooter needs Blizzard's Auto Loot off, so it doesn't work alongside fast auto-loot addons that need it on, such as SpeedyAutoLoot: use one or the other.

With [LagLens](https://www.curseforge.com/projects/1888231) (optional), PickyLooter adds its loot counts and state to LagLens's lag snapshots and `/laglens api`.

## Within the rules

PickyLooter only loots inside a loot window you opened yourself, one slot at a time, the way the game's own Auto Loot does. It never opens corpses, confirms bind-on-pickup prompts, rolls on group loot, or acts when you aren't looting.

<!-- feature-status:start -->
## Feature status

### In Beta

In the Beta version. To get Betas in the CurseForge app, right-click the addon and set its release type to Beta.

- **Leftover demo** (`/picky demo leftover`): a stand-in loot window, marked DEMO, plays out what PickyLooter takes slot by slot, with the verbose chat line for each, until only the cheap greys are left. It loots nothing.
- **Demo tour** (`/picky demo`): a two-minute walk through every feature, judging a made-up corpse beside your settings window, marked DEMO. It never loots, auto-looting pauses while it runs, and nothing is saved.
- **Welcome and What's new popups:** a welcome after a fresh install and the highlights after an update, each with a Take the tour button; `/picky whatsnew` shows them again.
- **Picky looting:** loots everything except grey stacks worth less than a minimum (vendor price × stack size, default 1 silver). Money, quest items and anything better than grey are always looted; the window closes when only cheap greys are left.
- **Settings panel and `/picky` commands:** on/off, the minimum (gold, silver, copper), closing the window, a chat report, and a bag-room rule. PickyLooter never changes Blizzard's Auto Loot: while it's on, PickyLooter waits and says so once per session.
- **Full-stack value** (`/picky stack on`): values a stackable grey by what a full bag slot of it is worth, however few dropped.
- **Easy commands:** `/picky settings` and `/picky options` open the settings (`config` still works); `/picky help` lists the commands, and an unknown word gets a one-line hint.
- **Self-tests:** a Run self-tests button in the settings, alongside `/picky test`.
- **Chat logging levels** (off, basic, verbose), with `/picky log` and a dropdown in the settings; off by default, and your saved choice is kept. `/picky debug` switches verbose on and back.
- **Skinner option:** loots every grey from skinnable corpses when you know Skinning, or (your switch) while grouped with a skinner, so the corpse can be skinned.

### In development

Done, not released yet.

- **LagLens reports:** with [LagLens](https://www.curseforge.com/projects/1888231) installed, PickyLooter counts its loot windows, passes, slots read and looted and price waits, and gives LagLens its state (on, window open, pending, the minimum and options), so a lag snapshot shows whether looting was busy. Without LagLens it does nothing.

<!-- feature-status:end -->

## Developer notes

[Mechanic](https://github.com/Falkicon/Mechanic) is optional: with it, the self-tests show in its Tests
tab and debug lines go to its console. PickyLooter works the same without it. The offline checks run
with `node tools/check-all.js` (after `npm ci --prefix tools`).

## License

MIT

# Changelog

All notable changes. The format follows Keep a Changelog; versions follow Semantic Versioning.

## [Unreleased]

## [1.0.1] - 2026-12-25

### Fixed
- **Skinners:** checking whether a corpse is skinnable no longer causes hundreds of Lua errors (HealthBar.lua) when a loot window opens. PickyLooter reads the corpse's tooltip text without a tooltip frame.

## [1.0.0] - 2026-12-21

### Added
- **LagLens reports:** with [LagLens](https://www.curseforge.com/projects/1888231) installed, PickyLooter counts its loot windows, passes, slots read and looted and price waits, and gives LagLens its state (on, window open, pending, the minimum and options), so a lag snapshot shows whether looting was busy. Without LagLens it does nothing.

## [0.2.0] - 2026-12-19

### Added
- **Leftover demo** (`/picky demo leftover`): a stand-in loot window, marked DEMO, plays out what PickyLooter takes slot by slot, with the verbose chat line for each, until only the cheap greys are left. It loots nothing.

### Changed
- **Demo corpse:** the tour's corpse now holds real Classic items (Linen Cloth, Prairie Wolf Heart, Worn Mail Vest, Chipped Boar Tusk, Broken Tooth, Feeble Sword) with their real icons, stack sizes and sell prices.

### Fixed
- The settings window's minimum and bag-slot boxes no longer look empty the first time it opens after a `/reload`.
- `/picky debug` switched twice from the default (off) now returns to off, not basic.
- Ending the demo tour before its last step no longer records a failed tour in the test journal.

## [0.1.0] - 2026-12-12

### Added
- **Demo tour** (`/picky demo`): a two-minute walk through every feature, judging a made-up corpse beside your settings window, marked DEMO. It never loots, auto-looting pauses while it runs, and nothing is saved.
- **Welcome and What's new popups:** a welcome after a fresh install and the highlights after an update, each with a Take the tour button; `/picky whatsnew` shows them again.

## [0.0.1] - 2026-11-29

### Added
- **Picky looting:** loots everything except grey stacks worth less than a minimum (vendor price × stack size, default 1 silver). Money, quest items and anything better than grey are always looted; the window closes when only cheap greys are left.
- **Settings panel and `/picky` commands:** on/off, the minimum (gold, silver, copper), closing the window, a chat report, and a bag-room rule. PickyLooter never changes Blizzard's Auto Loot: while it's on, PickyLooter waits and says so once per session.
- **Full-stack value** (`/picky stack on`): values a stackable grey by what a full bag slot of it is worth, however few dropped.
- **Easy commands:** `/picky settings` and `/picky options` open the settings (`config` still works); `/picky help` lists the commands, and an unknown word gets a one-line hint.
- **Self-tests:** a Run self-tests button in the settings, alongside `/picky test`.
- **Chat logging levels** (off, basic, verbose), with `/picky log` and a dropdown in the settings; off by default, and your saved choice is kept. `/picky debug` switches verbose on and back.
- **Skinner option:** loots every grey from skinnable corpses when you know Skinning, or (your switch) while grouped with a skinner, so the corpse can be skinned.


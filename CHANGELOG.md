# Changelog

All notable changes. The format follows Keep a Changelog; versions follow Semantic Versioning.

## [Unreleased]

### Added
- Auto-loot everything except grey stacks worth less than a minimum (vendor price × stack size, default 1 silver). Money, quest items and anything better than grey are always looted; the window closes when only cheap greys are left.
- `/picky` commands and a settings panel: on/off, the minimum (gold, silver, copper), closing the window, a chat report, a bag-room rule, and a button for Blizzard's Auto Loot.
- Full-stack option (`/picky stack on`): value a stackable grey by what a full bag slot of it is worth, however few dropped.
- `/picky settings` and `/picky options` open the settings (`config` still works), on both commands; `/picky help` lists the commands, and an unknown word gets a one-line hint.
- A **Run self-tests** button in the settings, alongside `/picky test`.
- Skinner option: loot every grey from skinnable corpses when you know Skinning, or (your switch) while grouped with a skinner, so the corpse can be skinned.

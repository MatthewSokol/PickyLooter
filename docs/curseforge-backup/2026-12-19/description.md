# PickyLooter (Grey Loot Filter)

> **Not released yet.** PickyLooter is in development; no download is available.

A loot filter for greys: auto-loot everything **except grey (Poor) stacks worth less than a minimum you set**. A grey stack is looted when its vendor value (sell price × stack size) is at or above the minimum; cheaper greys stay on the corpse. Money, currency, quest items and anything better than grey are always looted.

For WoW Forever and Classic Era.

## What makes PickyLooter different

- **It judges greys by money, not just by quality.** A grey is looted when its stack's vendor value (sell price × stack size) reaches the minimum you set in gold, silver and copper.
- **Optionally, by what a full bag slot is worth.** `/picky stack on` counts a stackable grey as a full stack, so cheap greys that stack well still come along.
- **Cheap greys stay on the corpse,** and the loot window closes for you, instead of your bags filling with junk you'd sell for a copper.
- **It knows about skinning.** If you skin (or a group member does, when you say so), every grey is looted from skinnable corpses so they can be skinned.
- **Your settings are yours.** It never changes Blizzard's Auto Loot or any other game setting unless you ask.

## How it works

- When a loot window opens, PickyLooter reads each slot and loots the ones that qualify.
- **Blizzard's own Auto Loot must be off.** It loots everything before an addon can choose. PickyLooter tells you at login, and `/picky autoloot off` turns it off when you ask.
- **Hold Shift** while looting to take everything the usual way.
- When only cheap greys are left, the loot window closes (optional), so the rest stays on the corpse.
- Group rolls, loot that isn't yours and bind-on-pickup prompts are left to you.
- If an item's price isn't known yet, PickyLooter waits up to a second; if it never arrives, the item is looted, so nothing worth keeping is lost.

## Settings and commands

Esc → Options → AddOns → PickyLooter, or `/picky settings`. `/picky help` lists every command.

- `/picky min 1g 2s 3c`: the minimum grey stack value
- `/picky stack on`: value stackable greys as a full stack
- `/picky room 10`: loot every grey while 10 bag slots are free
- `/picky skin on` / `/picky party on`: loot every grey from skinnable corpses for you or a group skinner
- `/picky close`, `/picky report`, `/picky log off|basic|verbose`, `/picky test`

## Within the rules

PickyLooter only loots inside a loot window you opened yourself, one slot at a time, the way the game's own Auto Loot does. It never opens corpses, confirms bind-on-pickup prompts, rolls on group loot, or acts when you aren't looting.

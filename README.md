# KH3 Archipelago PopTracker Pack
A PopTracker pack for Kingdom Hearts III Archipelago randomizer.

![KH3 PopTracker Preview](images/preview.png)

## Installation
1. Download and extract to your PopTracker `packs/` directory
2. Open PopTracker and select "Kingdom Hearts III Archipelago"
3. Connect to your AP server for auto-tracking

## Apworld compatibility
The logic changes often between apworld versions: use the pack release made for yours.
Apworld downloads: https://ap.aesais.net/games/kingdom-hearts-iii (betas: https://github.com/ashandarei/KH3APWorld/releases)

| Pack | Apworld |
|---|---|
| 1.3.0 | 2.1.3 to 2.3.0 |
| 1.2.1 | 2.1.3 to 2.1.6 |
| 1.2.0 | 2.1.3 to 2.1.6 |
| 1.1.0 | 2.0.5 to 2.0.6 |
| 1.1.0-beta.2 (pre-release) | 2.0.0-beta.3 |
| 1.1.0-beta.1 (pre-release) | 2.0.0 beta (build shared on 2026-11-10) |
| 1.0.1 | 1.0.0 to 1.0.2 |
| 1.0.0 | 1.0.0 to 1.0.2 |
| 0.4.6 | 0.16.x (alpha) |

## Logic
Access rules follow the KH3 apworld, from 2.1.3 to 2.3.0: world portals (keyblades, party
members, or a mix of both per world with Portal Unlocks), the world each
Data Battle waits for, Twilight Town and Caribbean combat gates, the movement and
combat requirements of each check (with one Wall Run unlock per world when Wall
Run is split), Chestsanity keyblades (Roxas opening Oblivion and Oathkeeper chests
with Roxas Chestsanity), Gummi space ships, and the goal items for the final
door, with the Worlds Required of the seed.

The apworld version is read from the seed when connecting, and the rules that
changed between versions follow it. The Apworld Version setting shows it, in red
when the pack does not know that version. Offline, click it to choose one.

A check that only misses combat abilities shows yellow (sequence break) instead
of red, once its world is open and any movement it needs is collected: Block,
Air Slide, Dodge Roll, Cure and Magic, Twilight Town's defensive ability, the
extra defense of Grim Guardianess and Monstropolis' final fight, and the Data
Battles' abilities. The Combat Requirements setting switches back to red.

From apworld 2.3.0, checks set to junk give local consumables and are not multiworld checks: they are
hidden one by one from the seed's data. The Hide Junk Checks setting shows them
again, but they are never cleared automatically.

When connected, the pack reads the seed's settings from the slot data (world
pools, Gummi space, Portal Unlocks, Wall Run, Chestsanity, Heart Pieces, Melody of Memory songs and
music chests, Lucky Emblem and Level Up limits, Level Lock...) and tracks items, checks and
photographed Lucky Emblems automatically.

## Modifying the pack
Folders, rules and step by step changes: [DEVELOPMENT.md](DEVELOPMENT.md).

## Credits
Built for use with the KH3 Archipelago APWorld developed by Aesais.

Icon art from [Kingdom Hearts Re:Collection](https://televo.github.io/kingdom-hearts-recollection)
by Televo, used under its free-use terms.

Enemy portraits from the [Kingdom Hearts Wiki](https://www.khwiki.com).

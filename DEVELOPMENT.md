# Modifying the pack

How the pack is organized, and what to touch for the usual changes.
PopTracker's own format is described in its [pack documentation](https://github.com/black-sliver/PopTracker/blob/master/doc/PACKS.md).

## Folders and files

```
├── manifest.json             pack version and variants
├── versions.json             published versions, read by PopTracker's update check
├── items/
│   ├── items.json            everything the player receives
│   ├── settings.json         seed settings, set by hand when offline
│   ├── melody_of_memory.json one toggle per song and per music chest
│   └── lucky_emblem_spots.json
├── locations/                checks: one or two files per world, one per kind of extra check
│   └── overworld.json        the Overworld tab, made of references to the other files
├── maps/                     map name -> image (maps_dark.json for the dark variants)
├── layouts/                  tabs, item grids and settings window
├── images/
└── scripts/
    ├── init.lua              loads everything, in order
    ├── locations.lua         list of the location files
    ├── logic.lua             loads scripts/logic/
    ├── logic/                functions called by the rules, by theme
    │   ├── access.lua        item counts, yellow checks, has_any, combat...
    │   ├── apworld_version.lua  apworld version of the seed
    │   ├── worlds.lua        portals, world reachability, Level Ups
    │   ├── completion.lua    completed worlds, final door, Data Battles
    │   ├── lucky_emblems.lua
    │   ├── seed_rules.lua    rules that depend on the seed (Chestsanity, junk, songs)
    │   ├── side_content.lua  Moogle Workshop upgrades, Classic Kingdom, Gummi space
    │   └── layouts.lua       parts of the window that follow the settings
    └── autotracking/
        ├── autotracking.lua      connection, items and checks received
        ├── slot_data_compat.lua  unpacks the compact slot_data of apworld 2.0.5 and later
        ├── apworld_tables.lua    tables of each apworld version (generated)
        ├── seed_settings.lua     slot_data -> settings items
        ├── seed_checks.lua       Chestsanity keyblades, Song Bonuses, music chests
        ├── hints.lua             hint colors and photographed Lucky Emblems
        ├── map_follow.lua        game map -> tab
        ├── item_mapping.lua      item name -> tracker code
        ├── location_mapping.lua  loads location_ids/ (location id -> section)
        └── overworld_map.lua     loads overworld_sections/ (section -> Overworld copy)
```

## What happens on connection

```mermaid
flowchart TB
    A["onClear<br/>every check and item is reset"] --> V["DetectApworldVersion<br/>apworld version of the seed"]
    V --> B["ExpandSlotData<br/>compact slot_data -> plain options and location list"]
    B --> C["LoadChestKeyblades, LoadSongBonuses, LoadMusicChests<br/>what each check needs in this seed"]
    C --> D["autoFill<br/>settings items, which show or hide the checks"]
    D --> E["onItem / onLocation<br/>items and checks, as they come"]
```

Offline, the player sets the same settings items by hand. A rule should
therefore read a settings item whenever it can, and not the slot_data.

## Rules in the location files

A check is a section inside a location:

```json
{
  "name": "Olympus - Chest 29 (Large Chest, Realm of the Gods: Corridors)",
  "sections": [
    {
      "name": "Olympus - Chest 29 (Large Chest, Realm of the Gods: Corridors)",
      "item_count": 1,
      "access_rules": ["wr_olympus,$chest_keyblade|1263022848"]
    }
  ],
  "map_locations": [{ "map": "map_olympus_realm_of_the_gods", "x": 438, "y": 377 }]
}
```

- `access_rules` gives the color, `visibility_rules` shows or hides the check.
- Inside a rule, a comma means **and**. Several rules in the list mean **or**.
- Rules of the parents apply too: the portal of a world is written once, at the top of its file.
- A plain word is an item code from `items/`.

| Written | Meaning |
|---|---|
| `$has_any\|a\|b` | Lua function returning 1 or 0 |
| `^$combat\|a\|b` | Lua function returning a level: red, yellow or green |

Keep the `^` when the function returns a level (`LEVEL_NONE`, `LEVEL_SEQUENCE_BREAK`, `LEVEL_NORMAL`),
and leave it out otherwise. Yellow is kept for checks that only miss combat abilities.

The most used functions:

| Function | True when |
|---|---|
| `$portal\|<keyblade>` | the world opened by this keyblade is open (keyblade or party member) |
| `$has_any\|a\|b`, `$has_at_least\|N\|a\|b` | one of the items, at least N of them |
| `^$combat\|a\|b`, `^$combat_any\|...`, `^$combat_at_least\|N\|...` | same with combat abilities, yellow when missing |
| `^$can_reach_any_world\|...` | one of the worlds can be reached |
| `$chest_keyblade\|<id>` | the Chestsanity keyblade of this chest is owned |
| `$not_local_junk\|<id>` | visibility: the check is not junk in this seed |

## Usual changes

### Fix the logic of a check

1. Find the check by name in `locations/`.
2. Change its `access_rules`. The Overworld copy is a reference (`ref`) and follows by itself.
3. If the rule calls a function (`$name`), the function is in `scripts/logic/`.

### Move a pin

Change `x` and `y` in `map_locations`: they are pixels in the image of that map.
The dark maps share the same coordinates: look at both variants, since a few maps do
not have the same image size in light and dark. Three Lucky Emblems have one position per variant,
in `locations/lucky_emblem_pins_light.json` and `lucky_emblem_pins_dark.json`.

### Add a check

1. Add the location and its section to the right file in `locations/`. The section name must be
   unique in the whole pack, since the Overworld copy is found by that name.
2. Add its Archipelago id in `scripts/autotracking/location_ids/`:
   `[id] = { code = "@Location name/Section name" }`.
3. To show it on the Overworld tab, add a section with a `ref` in `locations/overworld.json`:
   `"ref": "Top location/.../Location name/Section name"`.
4. Add that copy in `scripts/autotracking/overworld_sections/`:
   `["Section name"] = "@Overworld location/Section name"`, or a list when there are several copies.

A new location file must also be listed in `scripts/locations.lua`.

### Add an item

1. Add it to `items/items.json` with its image and a new code.
2. Place the code in the layouts that should show it (`layouts/`).
3. Add the Archipelago name in `item_mapping.lua`, with the same type
   (`toggle`, `progressive`, `consumable`). An item missing from this file is ignored.

### Add a setting

1. Add it to `items/settings.json`: a `progressive` with one stage per choice. The first code is the
   setting itself (`space_setting`), the second one is only on the active stages (`active_space`).
2. Place it in `layouts/settings.json`.
3. Set its stage from the slot_data in `autoFill` (`seed_settings.lua`).
4. Use the active code in the rules: `"visibility_rules": ["active_space"]`.

To hide a whole group of items with it, add a line to `OPTION_GROUPS` (`scripts/logic/layouts.lua`)
and a pair of layouts, `group_x.json` and `group_x_hidden.json`.

### Follow the game to another tab

`map_follow.lua` has three tables: world code, room id and minimap id, each giving the name of a tab.
For a map it does not know, the pack prints a line starting with `onKH3MapChanged: no` with the codes the game sent.

### Follow a new apworld version

1. Compare the rules, locations, items and options of both apworld versions, and apply the differences as above.
2. When a rule changed, keep both forms. In `items/settings.json`, add a stage to Apworld Version with the
   codes of the previous stage and a new one (`apworld_2_4_0`), and make it the initial stage. Add the same stage
   to `APWORLD_VERSIONS` (`apworld_version.lua`), then test the code in the rule or in its function.
3. Raise `APWORLD_LAST_KNOWN` in the same file, even when no rule changed: a newer seed shows its version in red.
4. Update `apworld_tables.lua`. The slot_data only names its location list and default options by
   checksum (`sha256`), and this file holds the content behind each checksum. Without the new ones, the
   pack prints `slot_data: unknown location catalog` or `unknown option defaults`. Keep the old entries: older seeds use them.
5. Add a line to the compatibility table of the README.

## Good to know

- `local` names stay in their file. A function used by another file, or by a rule, must be global.
- Archipelago ids come from the apworld: never change or reuse one.
- Blocks between `BEGIN generated` and `END generated`, and `apworld_tables.lua`, are written by
  maintenance scripts that are not in this repository. An edit made by hand works, but the next run
  can overwrite it: tell the maintainers about it.
- PopTracker does not draw a pin whose checks are all hidden.

## Testing a change

1. Put the pack folder in PopTracker's `packs/` and open it.
2. After each edit, press **Ctrl + F5** to reload the pack from disk.
3. Start PopTracker with `--console` to read the errors and the lines printed by the pack.
4. Offline, click items and settings and watch the checks. Then connect to a real seed, and check that
   the settings match its options and that a received item and a sent check both show up.
5. Try a light and a dark variant if maps or layouts changed.

## Releasing

1. Set `package_version` in `manifest.json` and update the README table.
2. Commit, then zip the files tracked by git.
3. Add the version to the top of `versions.json`: link, `sha256` of the zip and changelog.
4. Push the tag and publish the GitHub release with the zip **before** pushing `versions.json` to `main`:
   PopTracker offers the update as soon as that file is online.

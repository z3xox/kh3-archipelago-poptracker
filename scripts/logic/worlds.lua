-- ============================================================
-- Portal unlocks
-- ============================================================

-- Portal Unlocks = Party Members: the character opening each keyblade's world.
PORTAL_PARTY_BY_KEYBLADE = {
    kb_heros_origin    = {"party_hercules"},
    kb_favorite_deputy = {"party_woody"},
    kb_ever_after      = {"party_rapunzel"},
    kb_happy_gear      = {"party_sulley"},
    kb_wheel_of_fate   = {"party_captain_jack_sparrow"},
    kb_nano_gear       = {"party_baymax"},
    kb_crystal_snow    = {"party_marshmallow"},
    kb_shooting_star   = {"party_roxas"},
    kb_oblivion        = {"party_aqua"},
    kb_starlight       = {"party_ventus"},
    kingdom_key        = {"party_kairi"},
    kb_oathkeeper      = {"party_riku"},  -- Data Battles before apworld 2.3.0
}

local function partyOpens(keyblade)
    local party = PORTAL_PARTY_BY_KEYBLADE[keyblade]
    return party ~= nil and countCodes(party) > 0
end

-- Mixed portals: MIXED_PARTY_PORTALS comes from slot_data; offline either one opens the world.
local function portalOpen(keyblade)
    if hasCode("portal_party") then return partyOpens(keyblade) end
    if hasCode("portal_mixed") then
        if next(MIXED_PARTY_PORTALS or {}) == nil then
            return hasCode(keyblade) or partyOpens(keyblade)
        end
        if MIXED_PARTY_PORTALS[keyblade] then return partyOpens(keyblade) end
    end
    return hasCode(keyblade)
end

-- $portal|<keyblade>
function portal(keyblade)
    if portalOpen(keyblade) then return 1 end
    return 0
end

-- $any_portal|<keyblade>|...
function any_portal(...)
    for _, keyblade in ipairs({...}) do
        if portalOpen(keyblade) then return 1 end
    end
    return 0
end

-- Before apworld 2.3.0 the Data Battles were a world: a portal and three of these worlds open.
local TIER_ONE_KEYBLADES = {
    "kb_heros_origin", "kb_favorite_deputy", "kb_happy_gear", "kb_ever_after",
    "kb_wheel_of_fate", "kb_crystal_snow", "kb_nano_gear",
}
local TIER_ONE_WORLDS_REQUIRED = 3

-- $data_battles_world_open
function data_battles_world_open()
    if hasCode("apworld_2_3_0") then return 1 end
    if not portalOpen("kb_oathkeeper") then return 0 end
    local open = 0
    for _, keyblade in ipairs(TIER_ONE_KEYBLADES) do
        if portalOpen(keyblade) then open = open + 1 end
    end
    return open >= TIER_ONE_WORLDS_REQUIRED and 1 or 0
end

-- Twilight Town also needs Block, Air Slide or Dodge Roll.
DEFENSIVE_CODES = {"ability_block", "ability_air_slide", "ability_dodge_roll"}

-- ^$has_twilight_town_combat
function has_twilight_town_combat()
    return combatLevel(countCodes(DEFENSIVE_CODES) >= 1)
end

-- The Caribbean also needs Air Slide, Dodge Roll, Glide or Blizzard (+ Magic).
CARIBBEAN_SAFETY_TOOL_CODES = {"ability_air_slide", "ability_dodge_roll", "ability_glide"}

local function hasCaribbeanSafetyTool()
    if countCodes(CARIBBEAN_SAFETY_TOOL_CODES) >= 1 then return true end
    return hasCode("blizzard") and hasCode("unlock_magic")
end

function has_caribbean_safety_tool()
    if hasCaribbeanSafetyTool() then return 1 end
    return 0
end

-- ============================================================
-- World reachability
-- ============================================================

function worldLevel(world, keyblade)
    if keyblade and not portalOpen(keyblade) then return LEVEL_NONE end
    if world == "Keyblade Graveyard" and not hasCode("unlock_attraction_flow") then
        return LEVEL_NONE
    end
    if world == "The Caribbean" and not hasCaribbeanSafetyTool() then
        return LEVEL_NONE
    end
    if world == "Twilight Town" then
        return combatLevel(countCodes(DEFENSIVE_CODES) >= 1)
    end
    return LEVEL_NORMAL
end

WORLD_PORTAL_KEYBLADES = {
    ["Olympus"]            = "kb_heros_origin",
    ["Twilight Town"]      = "kb_shooting_star",
    ["Toy Box"]            = "kb_favorite_deputy",
    ["Kingdom of Corona"]  = "kb_ever_after",
    ["Monstropolis"]       = "kb_happy_gear",
    ["Arendelle"]          = "kb_crystal_snow",
    ["San Fransokyo"]      = "kb_nano_gear",
    ["The Caribbean"]      = "kb_wheel_of_fate",
    ["Keyblade Graveyard"] = "kb_starlight",
    ["Re Mind"]            = "kingdom_key",
    ["Dark World"]         = "kb_oblivion",
}

-- ^$can_reach_any_world|<World>|...
function can_reach_any_world(...)
    local best = LEVEL_NONE
    for _, world in ipairs({...}) do
        best = math.max(best, worldLevel(world, WORLD_PORTAL_KEYBLADES[world]))
    end
    return best
end

-- $ingredient_portal|<keyblade>: from apworld 2.3.0, pickups in a junk world do not count.
function ingredient_portal(keyblade)
    if not hasCode("apworld_2_3_0") then return portal(keyblade) end
    for world, world_keyblade in pairs(WORLD_PORTAL_KEYBLADES) do
        if world_keyblade == keyblade and JUNK_WORLD_POOLS[world] then return 0 end
    end
    return portal(keyblade)
end

-- ============================================================
-- Level Ups
-- ============================================================

-- Worlds with an XP farm the apworld counts for Level Ups.
XP_SOURCE_WORLDS = {
    {world = "The Caribbean",     keyblade = "kb_wheel_of_fate"},
    {world = "Arendelle",         keyblade = "kb_crystal_snow"},
    {world = "Kingdom of Corona", keyblade = "kb_ever_after"},
    {world = "San Fransokyo",     keyblade = "kb_nano_gear"},
    {world = "Monstropolis",      keyblade = "kb_happy_gear"},
    {world = "Toy Box",           keyblade = "kb_favorite_deputy"},
}

function count_reachable_xp_sources(min_level)
    min_level = min_level or LEVEL_NORMAL
    local count = 0
    for _, entry in ipairs(XP_SOURCE_WORLDS) do
        if worldLevel(entry.world, entry.keyblade) >= min_level then
            count = count + 1
        end
    end
    return count
end

-- Level Lock: each XP world raises the level cap by this many levels.
LEVELS_PER_XP_WORLD = 7

function required_xp_sources_for_level(level)
    if not hasCode("active_level_lock") then return 1 end
    return math.min((level - 2) // LEVELS_PER_XP_WORLD + 1, #XP_SOURCE_WORLDS)
end

-- $can_reach_level|N
function can_reach_level(level)
    level = tonumber(level) or 0
    if count_reachable_xp_sources() >= required_xp_sources_for_level(level) then
        return 1
    end
    return 0
end

-- $can_reach_level_gate|N: yellow when a world is only open through a combat sequence break.
function can_reach_level_gate(level)
    level = tonumber(level) or 0
    if count_reachable_xp_sources(LEVEL_SEQUENCE_BREAK) >= required_xp_sources_for_level(level) then
        return 1
    end
    return 0
end

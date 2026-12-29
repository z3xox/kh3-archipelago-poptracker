-- Moogle Workshop upgrades, Classic Kingdom and Gummi space

-- $keyblade_upgrade|<keyblade code>|<level>
function keyblade_upgrade(keyblade_code, level)
    if not hasCode(keyblade_code) then return 0 end
    local mode = keyblade_levels_mode()
    if mode == 0 then return 1 end
    local counter = (mode == KEYBLADE_LEVELS_SHUFFLED) and "lvl_shared" or keyblade_level_counter(keyblade_code)
    if Tracker:ProviderCountForCode(counter) >= (tonumber(level) or 1) then return 1 end
    return 0
end

-- ============================================================
-- Classic Kingdom
-- ============================================================

CLASSIC_KINGDOM_GAME_CODES = {
    "ck_giantland", "ck_mickey_the_mail_pilot", "ck_the_musical_farmer",
    "ck_building_a_building", "ck_the_mad_doctor", "ck_mickeys_kitten_catch",
    "ck_the_klondike_kid", "ck_fishin_frenzy", "ck_the_karnival_kid",
    "ck_mickey_cuts_up", "ck_mickeys_prison_escape", "ck_how_to_play_baseball",
    "ck_how_to_play_golf", "ck_mickeys_circus", "ck_camping_out",
    "ck_taxi_troubles", "ck_beach_party", "ck_the_wayward_canary",
    "ck_mickeys_mechanical_man", "ck_the_barnyard_battle", "ck_cast_out_to_sea",
    "ck_backyard_sports", "ck_mickey_steps_out",
}

-- $has_all_classic_kingdom_games
function has_all_classic_kingdom_games()
    if countCodes(CLASSIC_KINGDOM_GAME_CODES) >= #CLASSIC_KINGDOM_GAME_CODES then
        return 1
    end
    return 0
end

-- ============================================================
-- Gummi space (include_space)
-- ============================================================

-- Worlds a Gummi ship can land on
local LANDING_WORLDS = {
    ["Olympus"]            = "kb_heros_origin",
    ["Twilight Town"]      = "kb_shooting_star",
    ["Toy Box"]            = "kb_favorite_deputy",
    ["Kingdom of Corona"]  = "kb_ever_after",
    ["Arendelle"]          = "kb_crystal_snow",
    ["Monstropolis"]       = "kb_happy_gear",
    ["San Fransokyo"]      = "kb_nano_gear",
    ["The Caribbean"]      = "kb_wheel_of_fate",
    ["Keyblade Graveyard"] = "kb_starlight",
}

-- ^$space_all_worlds
function space_all_worlds()
    local level = LEVEL_NORMAL
    for world, keyblade in pairs(LANDING_WORLDS) do
        level = math.min(level, worldLevel(world, keyblade))
    end
    return level
end

-- Completed worlds a zone needs, on top of its blueprint
local SPACE_ZONE_COMPLETIONS = {
    space_starlight_way = 1,
    space_misty_stream  = 2,
    space_eclipse       = 3,
}

local function completedMainWorlds(min_level)
    local count = 0
    for world, _ in pairs(COLISEUM_WORLD_COMPLETION) do
        if completedWorldLevel(world) >= min_level then count = count + 1 end
    end
    return count
end

local function spaceZoneLevel(zone_code)
    local needed = SPACE_ZONE_COMPLETIONS[zone_code]
    if needed == nil or not hasCode(zone_code) then return LEVEL_NONE end
    return countLevel(completedMainWorlds, needed)
end

-- ^$space_zone_open|<zone code>
function space_zone_open(zone_code)
    return spaceZoneLevel(zone_code)
end

-- ^$space_open_zones|N
function space_open_zones(needed)
    return countLevel(function(min_level)
        local count = 0
        for zone_code, _ in pairs(SPACE_ZONE_COMPLETIONS) do
            if spaceZoneLevel(zone_code) >= min_level then count = count + 1 end
        end
        return count
    end, tonumber(needed) or 0)
end

-- ^$space_special_weapons|N (the shop adds Trinity Fire and Decoy Duckies)
function space_special_weapons(needed)
    return countLevel(function(min_level)
        local count = Tracker:ProviderCountForCode("space_special_weapon")
        if worldLevel("Twilight Town", LANDING_WORLDS["Twilight Town"]) >= min_level then
            count = count + 1
        end
        if completedWorldLevel("Monstropolis") >= min_level then count = count + 1 end
        return count
    end, tonumber(needed) or 0)
end

-- ============================================================
-- World completion (Olympus Coliseum, photo missions, Gummi zones)
-- ============================================================

-- A world is completed once its final fight is in logic.
COLISEUM_WORLD_COMPLETION = {
    ["Olympus"]           = {keyblade="kb_heros_origin", routes={{{codes={"wr_olympus"},count=1}}}},
    ["Twilight Town"]     = {keyblade="kb_shooting_star", routes={}},
    ["Toy Box"]           = {keyblade="kb_favorite_deputy", routes={{{codes={"wr_toy_box"},count=1}}}},
    ["Kingdom of Corona"] = {keyblade="kb_ever_after", routes={{{codes={"wr_kingdom_of_corona"},count=1},{codes={"ability_air_slide","ability_block","ability_dodge_roll"},count=2,combat=true}}}},
    ["Monstropolis"]      = {keyblade="kb_happy_gear", routes={{{codes={"ability_air_slide"},count=1},{codes={"ability_doubleflight"},count=1},{codes={"ability_superjump"},count=1},{codes={"ability_wall_kick"},count=1},{codes={"unlock_magic"},count=1,combat=true},{codes={"ability_block","ability_dodge_roll"},count=1,combat=true}},{{codes={"unlock_magic"},count=1,combat=true},{codes={"wr_monstropolis"},count=1},{codes={"ability_air_slide","ability_block","ability_dodge_roll"},count=2,combat=true}}}},
    ["Arendelle"]         = {keyblade="kb_crystal_snow", routes={{{codes={"ability_air_slide"},count=1},{codes={"ability_pole_spin"},count=1},{codes={"wr_arendelle"},count=1}}}},
    ["The Caribbean"]     = {keyblade="kb_wheel_of_fate", routes={}},
    ["San Fransokyo"]     = {keyblade="kb_nano_gear", routes={{{codes={"ability_pole_spin"},count=1},{codes={"fire"},count=1},{codes={"thunder"},count=1},{codes={"unlock_magic"},count=1},{codes={"blizzard","water"},count=1}}}},
}

-- Same for the worlds that only the goal or the Data Battles count.
local COMMON_COMBAT = {codes={"ability_block","ability_air_slide","ability_dodge_roll","cure","unlock_magic"},count=5,combat=true}
EXTRA_WORLD_COMPLETION = {
    ["Dark World"]         = {keyblade="kb_oblivion", routes={{COMMON_COMBAT}}},
    ["Keyblade Graveyard"] = {keyblade="kb_starlight", routes={{{codes={"wr_keyblade_graveyard"},count=1},COMMON_COMBAT}}},
    ["Re Mind"]            = {keyblade="kingdom_key", routes={{{codes={"wr_re_mind"},count=1},COMMON_COMBAT}}},
}

function completedWorldLevel(world)
    local entry = COLISEUM_WORLD_COMPLETION[world] or EXTRA_WORLD_COMPLETION[world]
    if entry == nil then return LEVEL_NONE end
    return math.min(worldLevel(world, entry.keyblade), anyRouteLevel(entry.routes))
end

-- ^$can_complete_coliseum_worlds|<World>|... (all of them)
function can_complete_coliseum_worlds(...)
    local level = LEVEL_NORMAL
    for _, world in ipairs({...}) do
        level = math.min(level, completedWorldLevel(world))
    end
    return level
end

-- Worlds Required counts the main worlds and Dark World.
local function goalWorldsLevel(required)
    return countLevel(function(min_level)
        local count = completedWorldLevel("Dark World") >= min_level and 1 or 0
        for world, _ in pairs(COLISEUM_WORLD_COMPLETION) do
            if completedWorldLevel(world) >= min_level then count = count + 1 end
        end
        return count
    end, required)
end

-- ^$can_reach_final_boss: enough Heart Pieces and enough worlds completed
function can_reach_final_boss()
    if Tracker:ProviderCountForCode("heart_piece") < Tracker:ProviderCountForCode("heart_piece_goal") then
        return LEVEL_NONE
    end
    return goalWorldsLevel(Tracker:ProviderCountForCode("worlds_required"))
end

-- ============================================================
-- Data Battles
-- ============================================================

-- World each battle's portal waits for; Data Saix (8) and Data Xion (13) have their own rule.
DATA_BATTLE_WORLDS = {
    [1] = "Re Mind", [2] = "Dark World", [3] = "Twilight Town", [4] = "Olympus",
    [5] = "The Caribbean", [6] = "Arendelle", [7] = "Kingdom of Corona",
    [9] = "Keyblade Graveyard", [10] = "San Fransokyo", [11] = "Monstropolis", [12] = "Toy Box",
}
DATA_SAIX_WORLDS_REQUIRED = 3

local function completedDataWorlds(min_level)
    local count = 0
    for _, world in pairs(DATA_BATTLE_WORLDS) do
        if completedWorldLevel(world) >= min_level then count = count + 1 end
    end
    return count
end

-- ^$data_battle_open|<battle number> (always open before apworld 2.3.0)
function data_battle_open(battle)
    if not hasCode("apworld_2_3_0") then return LEVEL_NORMAL end
    battle = tonumber(battle)
    if battle == 8 then return countLevel(completedDataWorlds, DATA_SAIX_WORLDS_REQUIRED) end
    if battle == 13 then
        return hasCode("kb_oathkeeper") and hasCode("kb_oblivion") and LEVEL_NORMAL or LEVEL_NONE
    end
    return completedWorldLevel(DATA_BATTLE_WORLDS[battle])
end

-- ^$all_data_battles_open
function all_data_battles_open()
    local level = LEVEL_NORMAL
    for battle = 1, 13 do
        level = math.min(level, data_battle_open(battle))
    end
    return level
end

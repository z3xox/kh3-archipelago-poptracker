-- Melody of Memory song ids, taken from LOCATION_MAPPING
local MOM_LOCATION_ID_BASE = 1263153920
-- Song ids stay below 256; the 8 authored Melody Chests follow at base + 257..264.
local MOM_SONG_ID_SPAN = 256
local MUSIC_CHEST_PLACEMENT_BY_ID = {
    [1263154177] = "MOM_CHEST_001", [1263154178] = "MOM_CHEST_002",
    [1263154179] = "MOM_CHEST_003", [1263154180] = "MOM_CHEST_004",
    [1263154181] = "MOM_CHEST_005", [1263154182] = "MOM_CHEST_006",
    [1263154183] = "MOM_CHEST_007", [1263154184] = "MOM_CHEST_008",
}
local _mom_song_ids = nil
local function momSongIds()
    if _mom_song_ids == nil then
        _mom_song_ids = {}
        for ap_id, _ in pairs(LOCATION_MAPPING) do
            if ap_id >= MOM_LOCATION_ID_BASE and ap_id < MOM_LOCATION_ID_BASE + MOM_SONG_ID_SPAN then
                _mom_song_ids[#_mom_song_ids + 1] = ap_id - MOM_LOCATION_ID_BASE
            end
        end
        table.sort(_mom_song_ids)
    end
    return _mom_song_ids
end

-- Kept to reapply the pool settings when Hide Junk Checks changes
POOL_SLOT_DATA = nil

-- Pool modes: vanilla adds no checks, junk gives local consumables
local VANILLA_POOL_MODE = 1
local JUNK_POOL_MODE = 3

-- Pool settings. With Hide Junk Checks on, junk pools are hidden too.
function ApplyPoolSettings()
    local slot_data = POOL_SLOT_DATA
    if not slot_data then return end
    local hide_junk = Tracker:ProviderCountForCode("hide_junk_checks") > 0

    local function setStage(code, stage)
        local obj = Tracker:FindObjectForCode(code)
        if obj then obj.CurrentStage = stage end
    end
    -- mode: the pool's value, or nil when the seed does not send it.
    local function shown(mode, default)
        mode = mode or default
        if mode == VANILLA_POOL_MODE then return 0 end
        if hide_junk and mode == JUNK_POOL_MODE then return 0 end
        return 1
    end

    local pools = (slot_data["kh3_randomizer"] and slot_data["kh3_randomizer"]["pools"]) or {}
    -- Pools by display name; a missing one defaults to randomize.
    local RANDOMIZER_POOL_SETTINGS = {
        {"battlegates_setting",        "Battlegates"},
        {"remind_setting",             "Re+Mind"},
        {"lucky_emblems_setting",      "Lucky Emblems"},
        {"flantastic_flans_setting",   "Flantastic Flans"},
        {"keyblade_graveyard_setting", "Keyblade Graveyard"},
        {"radiant_garden_setting",     "Data Battle Rewards"},
        {"olympus_setting",            "Olympus"},
        {"twilight_town_setting",      "Twilight Town"},
        {"toy_box_setting",            "Toy Box"},
        {"kingdom_of_corona_setting",  "Kingdom of Corona"},
        {"monstropolis_setting",       "Monstropolis"},
        {"arendelle_setting",          "Arendelle"},
        {"the_caribbean_setting",      "The Caribbean"},
        {"san_fransokyo_setting",      "San Fransokyo"},
        {"hundred_acre_wood_setting",  "100 Acre Wood"},
        {"dark_world_setting",         "Dark World"},
        {"unreality_setting",          "Unreality"},
        -- Level Ups are the "Sora" pool in the randomizer's naming.
        {"level_ups_setting",          "Sora"},
    }
    for _, entry in ipairs(RANDOMIZER_POOL_SETTINGS) do
        setStage(entry[1], shown(pools[entry[2]], 2))
    end
    -- Yozora is an optional superboss: a junk Unreality stays hidden, junk checks shown or not.
    if pools["Unreality"] == JUNK_POOL_MODE then
        setStage("unreality_setting", 0)
    end

    -- Olympus Coliseum is a top-level key.
    setStage("olympus_coliseum_setting", shown(slot_data["olympus_coliseum_pool"], 2))

    -- Moogle Workshop pools default to vanilla (no checks).
    setStage("synthesis_setting", shown(slot_data["synthesis_pool"], VANILLA_POOL_MODE))
    setStage("photo_missions_setting", shown(slot_data["photo_missions_pool"], VANILLA_POOL_MODE))
    setStage("keyblade_upgrades_setting", shown(slot_data["keyblade_upgrade_rewards_pool"], VANILLA_POOL_MODE))
end

function autoFill(slot_data)
    if not slot_data then return end

    -- Helper: set a toggle item active state
    local function setToggle(code, active)
        local obj = Tracker:FindObjectForCode(code)
        if obj then obj.Active = active end
    end

    -- Helper: set a progressive settings item's stage (0-based)
    local function setStage(code, stage)
        local obj = Tracker:FindObjectForCode(code)
        if obj then obj.CurrentStage = stage end
    end

    -- Helper: set a consumable settings item's current amount
    local function setAmount(code, amount)
        local obj = Tracker:FindObjectForCode(code)
        if obj then obj.AcquiredCount = amount end
    end

    -- Controller unlocks granted at start
    local function startsWith(key)
        local value = slot_data[key]
        return value ~= nil and value ~= false and value ~= 0
    end
    setToggle("unlock_wall_run",        startsWith("start_with_wall_run"))
    -- Wall Run mode (0 starting, 1 shared, 2 split); setting stages: shared, split, starting
    local WALL_RUN_STAGES = {[0] = 2, [1] = 0, [2] = 1}
    setStage("wall_run_mode_setting", WALL_RUN_STAGES[tonumber(slot_data["wall_run_mode"]) or 1] or 0)
    setToggle("unlock_magic",           startsWith("start_with_magic"))
    setToggle("unlock_attraction_flow", startsWith("start_with_attraction_flow"))
    -- Airstep is always available; Air Slide is its own item.
    setToggle("unlock_airstep",         startsWith("start_with_airstep"))
    -- Links only gates the Heartbinder routes.
    setToggle("unlock_links",           startsWith("start_with_links"))

    -- Default Base Abilities: Sora starts with them instead of receiving them.
    local exceptions = (slot_data["kh3_randomizer"] and slot_data["kh3_randomizer"]["exceptions"]) or {}
    local default_base_abilities = exceptions["Default Base Abilities"] == true
    if default_base_abilities then
        setToggle("ability_block", true)
        setToggle("ability_dodge_roll", true)
        setToggle("ability_pole_spin", true)
        setToggle("ability_air_slide", true)
        setToggle("ability_wall_kick", true)
    end

    -- Stylesanity off: Sora starts with Style Change.
    local stylesanity = slot_data["stylesanity"]
    if stylesanity == nil then stylesanity = 1 end
    stylesanity = (stylesanity ~= false and stylesanity ~= 0) and 1 or 0
    setToggle("unlock_style_change", stylesanity == 0)
    setStage("style_change_setting", stylesanity)

    -- Keyblade Levels (0 = start at max, 1 = shuffled, 2 = keyblade upgrade sanity)
    setStage("keyblade_levels_setting", slot_data["keyblade_levels"] or 1)
    -- Junk world pools (their photo missions are not checks)
    JUNK_WORLD_POOLS = {}
    local pools = (slot_data["kh3_randomizer"] and slot_data["kh3_randomizer"]["pools"]) or {}
    for name, mode in pairs(pools) do
        if mode == JUNK_POOL_MODE then JUNK_WORLD_POOLS[name] = true end
    end
    -- Pool on/off flags, which "Hide Junk Checks" can later turn off again.
    POOL_SLOT_DATA = slot_data
    ApplyPoolSettings()

    -- Gummi space (off by default)
    setStage("space_setting", (slot_data["include_space"] or 0) == 1 and 1 or 0)
    -- Portal Unlocks (0 = keyblades, 1 = party members, 2 = mixed)
    local portal_mode = tonumber(slot_data["portal_unlocks"]) or 0
    setStage("portal_unlocks_setting", (portal_mode == 1 or portal_mode == 2) and portal_mode or 0)
    -- Chestsanity (the chests' keyblades come from LoadChestKeyblades)
    setStage("chestsanity_setting", (slot_data["chestsanity"] or 0) == 1 and 1 or 0)
    -- Optional space checks
    setStage("space_grindy_setting", (slot_data["include_grindy_space_missions"] or 0) == 1 and 1 or 0)
    setStage("space_superbosses_setting", (slot_data["include_space_superbosses"] or 0) == 1 and 1 or 0)

    -- Classic Kingdom Checks (0 = off, 1 = high score)
    setStage("classic_kingdom_setting", (slot_data["classic_kingdom_checks"] or 0) ~= 0 and 1 or 0)

    -- Ingredients (0 = off, 1 = ingredientsanity, 2 = ingredientsanity+)
    setStage("ingredients_setting", slot_data["ingredients"] or 0)
    local exclude_caribbean = slot_data["exclude_caribbean_ingredients"]
    setStage("caribbean_ingredients_setting", (exclude_caribbean == true or exclude_caribbean == 1) and 1 or 0)

    -- Adversary Checks
    setStage("adversaries_setting", (slot_data["adversary_checks"] or 0) ~= 0 and 1 or 0)

    -- Kingdom Hearts 0.2 checks
    setStage("kh02_enabled_setting", (slot_data["kh02_enabled"] or 0) ~= 0 and 1 or 0)
    setStage("kh02_challenges_setting", (slot_data["kh02_challenges"] or 0) ~= 0 and 1 or 0)
    -- Ally Characters (seeds before this option always had the unlock checks)
    setStage("ally_characters_setting", (slot_data["ally_characters"] or 1) ~= 0 and 1 or 0)


    -- Minigame max AP rank (0 = junk, 1..4 = D..A)
    local MINIGAME_RANK_KEYS = {
        {"verum_rex_rank",      "verum_rex_max_rank"},
        {"festival_dance_rank", "festival_dance_max_rank"},
        {"frozen_slider_rank",  "frozen_slider_max_rank"},
        {"flash_tracer_a_rank", "flash_tracer_course_a_max_rank"},
        {"flash_tracer_b_rank", "flash_tracer_course_b_max_rank"},
    }
    for _, entry in ipairs(MINIGAME_RANK_KEYS) do
        setStage(entry[1], slot_data[entry[2]] or 0)
    end

    -- Melody of Memory
    setAmount("mc_limit", slot_data["music_chest_count"] or 0)

    -- Authored Melody Chests
    local MUSIC_CHEST_PLACEMENT_CODES = {
        MOM_CHEST_001 = "mc_chest_olympus",
        MOM_CHEST_002 = "mc_chest_twilight_town",
        MOM_CHEST_003 = "mc_chest_monstropolis",
        MOM_CHEST_004 = "mc_chest_kingdom_of_corona",
        MOM_CHEST_005 = "mc_chest_the_caribbean",
        MOM_CHEST_006 = "mc_chest_toy_box",
        MOM_CHEST_007 = "mc_chest_san_fransokyo",
        MOM_CHEST_008 = "mc_chest_arendelle",
    }
    local mom_active = {}
    local chest_active = {}
    -- Songs and Melody Chests of the seed (location_catalog.entries)
    local catalog = slot_data["location_catalog"]
    for _, entry in ipairs((type(catalog) == "table" and catalog["entries"]) or {}) do
        local ap_id = type(entry) == "table" and tonumber(entry[1])
        if ap_id and LOCAL_JUNK[ap_id] then ap_id = nil end
        if ap_id and ap_id >= MOM_LOCATION_ID_BASE and ap_id < MOM_LOCATION_ID_BASE + MOM_SONG_ID_SPAN then
            mom_active[tostring(ap_id - MOM_LOCATION_ID_BASE)] = true
        elseif ap_id and MUSIC_CHEST_PLACEMENT_BY_ID[ap_id] then
            chest_active[MUSIC_CHEST_PLACEMENT_BY_ID[ap_id]] = true
        end
    end
    -- Songs that open a music chest
    for song_id, _ in pairs(MOM_SONG_CHEST) do
        mom_active[tostring(song_id)] = true
    end
    -- Offline only: show every possible Song Bonus
    setStage("song_bonus_setting", 0)
    -- Older apworlds: expanded slot_data
    local bridge = slot_data["bridge"]
    for _, row in ipairs((bridge and bridge["locations"]) or {}) do
        if row["type"] == "melody_of_memory" then
            if row["music_chest_kind"] == "additional" then
                if row["music_chest_placement_id"] then
                    chest_active[row["music_chest_placement_id"]] = true
                end
            elseif row["mom_song_id"] then
                mom_active[tostring(math.floor(row["mom_song_id"]))] = true
            end
        end
    end
    for _, song_id in ipairs(momSongIds()) do
        setToggle("mom_song_" .. song_id, mom_active[tostring(song_id)] == true)
    end
    for placement_id, code in pairs(MUSIC_CHEST_PLACEMENT_CODES) do
        setToggle(code, chest_active[placement_id] == true)
    end

    setAmount("heart_piece_goal", slot_data["heart_piece_count"] or 7)
    setAmount("worlds_required", slot_data["worlds_required"] or 0)
    -- Ultima Weapon shards needed (shards mode); the other modes send the keyblade itself.
    local shard_mode = (slot_data["ultima_weapon_mode"] or 0) == 0
    local shards = Tracker:FindObjectForCode("ultima_weapon_shard")
    if shards then
        pcall(function() shards.MaxCount = shard_mode and slot_data["ultima_weapon_shard_count"] or 13 end)
    end

    -- Lucky Emblem milestone limit
    local le_limit = 50  -- the apworld default
    if slot_data["kh3_randomizer"] and slot_data["kh3_randomizer"]["limiters"] then
        le_limit = slot_data["kh3_randomizer"]["limiters"]["Lucky Emblem Limit"] or 50
    end
    setAmount("le_limit", le_limit)

    -- Lucky Emblems Per Check (0 = vanilla milestones)
    local lep_check = slot_data["lucky_emblems_per_check"] or 0
    setAmount("lep_check", lep_check)

    -- Level up limit
    local lu_limit = 35  -- default
    if slot_data["kh3_randomizer"] and slot_data["kh3_randomizer"]["limiters"] then
        lu_limit = slot_data["kh3_randomizer"]["limiters"]["Level Up Limit"] or 35
    end
    setAmount("lu_limit", lu_limit)
    -- Seeds before apworld 2.1 have no Level Lock.
    setStage("level_lock_setting", (slot_data["level_lock"] or 0) ~= 0 and 1 or 0)

    -- Moogle Shop Checks
    local ms_limit = slot_data["moogle_shop_checks"] or 0
    setAmount("ms_limit", ms_limit)

    local pools = (slot_data["kh3_randomizer"] and slot_data["kh3_randomizer"]["pools"]) or {}
    print(string.format("autoFill: battlegates=%s remind=%s lucky_emblems=%s kg=%s rg=%s le_limit=%d lep_check=%d lu_limit=%d ms_limit=%d default_base_abilities=%s",
        tostring(pools["Battlegates"]),
        tostring(pools["Re+Mind"]),
        tostring(pools["Lucky Emblems"]),
        tostring(pools["Keyblade Graveyard"]),
        tostring(pools["Data Battle Rewards"]),
        le_limit, lep_check, lu_limit, ms_limit,
        tostring(default_base_abilities)))
end

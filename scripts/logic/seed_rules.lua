-- Rules fed by the slot_data of the seed

-- Chestsanity: AP location id -> keyblade code, from slot_data.
CHEST_KEYBLADE = {}
-- Roxas Chestsanity: playing as Roxas opens these chests without their keyblade.
ROXAS_CHESTSANITY = false
local ROXAS_CHEST_KEYBLADES = { kb_oblivion = true, kb_oathkeeper = true }

-- $chest_keyblade|<AP location id>
function chest_keyblade(location_id)
    local keyblade = CHEST_KEYBLADE[tonumber(location_id)]
    if keyblade == nil or hasCode(keyblade) then return 1 end
    if ROXAS_CHESTSANITY and ROXAS_CHEST_KEYBLADES[keyblade] and hasCode("pc_roxas") then return 1 end
    return 0
end

-- Song Bonuses of the seed: AP location id -> true, from slot_data.
SONG_BONUS = {}

-- $song_bonus|<AP location id> (visibility; "Show All" setting when offline)
function song_bonus(location_id)
    if SONG_BONUS[tonumber(location_id)] or hasCode("song_bonus_all") then return 1 end
    return 0
end

-- Local junk of the seed: AP location id -> true, from slot_data. They are not multiworld checks.
LOCAL_JUNK = {}

-- $not_local_junk|<AP location id> (visibility; Hide Junk Checks off shows them anyway)
function not_local_junk(location_id)
    if LOCAL_JUNK[tonumber(location_id)] and hasCode("hide_junk_checks") then return 0 end
    return 1
end

-- World pools set to junk: pool name -> true, from slot_data.
JUNK_WORLD_POOLS = {}

-- $photo_mission_shown|<World>|... (visibility: no photo mission for a junk world)
function photo_mission_shown(...)
    for _, world in ipairs({...}) do
        if JUNK_WORLD_POOLS[world] then return 0 end
    end
    return 1
end

-- Melody of Memory: song id -> codes of the music chests left to open, from slot_data.
MOM_SONG_CHEST = {}

-- ^$mom_song_open|<song id>: same color as the best music chest it still opens.
function mom_song_open(song_id)
    local best = LEVEL_NONE
    for _, code in ipairs(MOM_SONG_CHEST[tonumber(song_id)] or {}) do
        local chest = Tracker:FindObjectForCode(code)
        local level = chest and chest.AccessibilityLevel or LEVEL_NONE
        if level >= LEVEL_NORMAL then return LEVEL_NORMAL end
        if level == LEVEL_SEQUENCE_BREAK then best = level end
    end
    return best
end

-- $any_mom_song (visibility): the seed has a Melody of Memory song (ids stay below 256).
function any_mom_song()
    for song_id = 0, 255 do
        if hasCode("mom_song_" .. song_id) then return 1 end
    end
    return 0
end

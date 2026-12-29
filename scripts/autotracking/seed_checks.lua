-- Chestsanity: the keyblade each chest needs, from location_catalog.entries
function LoadChestKeyblades(slot_data)
    CHEST_KEYBLADE = {}
    local roxas = type(slot_data) == "table" and slot_data["roxas_chestsanity"]
    ROXAS_CHESTSANITY = roxas == true or roxas == 1
    local catalog = type(slot_data) == "table" and slot_data["location_catalog"]
    local entries = type(catalog) == "table" and catalog["entries"] or {}
    local count = 0
    for _, entry in ipairs(entries) do
        local changes = type(entry) == "table" and entry[3]
        local blade = type(changes) == "table" and changes["keyblade_chest_keyblade"]
        if blade and changes["keyblade_chest_native"] ~= true then
            local mapping = ITEM_MAPPING_BY_NAME[blade]
            if mapping then
                CHEST_KEYBLADE[tonumber(entry[1])] = mapping.code
                count = count + 1
            else
                print(string.format("LoadChestKeyblades: no item code for %s", tostring(blade)))
            end
        end
    end
    print(string.format("LoadChestKeyblades: %d chests need a foreign keyblade", count))
end

-- Song Bonuses of the seed, from location_catalog.entries
local SONG_BONUS_ID_MIN = 1263022848 + 0x100000
local SONG_BONUS_ID_MAX = 1263022848 + 0x200000
function LoadSongBonuses(slot_data)
    SONG_BONUS = {}
    local catalog = type(slot_data) == "table" and slot_data["location_catalog"]
    local count = 0
    for _, entry in ipairs((type(catalog) == "table" and catalog["entries"]) or {}) do
        local ap_id = type(entry) == "table" and tonumber(entry[1])
        if ap_id and not LOCAL_JUNK[ap_id] and ap_id >= SONG_BONUS_ID_MIN and ap_id < SONG_BONUS_ID_MAX then
            SONG_BONUS[ap_id] = true
            count = count + 1
        end
    end
    print(string.format("LoadSongBonuses: %d music chest Song Bonuses", count))
end

-- Melody of Memory: each song opens a music chest, and its section follows it
MOM_SONG_BY_CHECK = {}
MOM_SONG_LOCATION_BASE = 1263153920
function LoadMusicChests(slot_data)
    MOM_SONG_CHEST = {}
    MOM_SONG_BY_CHECK = {}
    local catalog = type(slot_data) == "table" and slot_data["location_catalog"]
    local count = 0
    for _, entry in ipairs((type(catalog) == "table" and catalog["entries"]) or {}) do
        local changes = type(entry) == "table" and entry[3]
        local song = type(changes) == "table" and changes["music_chest_kind"] and tonumber(changes["mom_song_id"])
        local chest_id = song and tonumber(entry[1])
        local mapping = chest_id and not LOCAL_JUNK[chest_id] and LOCATION_MAPPING[chest_id]
        if mapping then
            song = math.floor(song)
            -- A short song list makes a song open several chests (apworld 2.0).
            MOM_SONG_CHEST[song] = MOM_SONG_CHEST[song] or {}
            table.insert(MOM_SONG_CHEST[song], mapping.code)
            local bonus_id = chest_id + 0x100000
            MOM_SONG_BY_CHECK[SONG_BONUS[bonus_id] and bonus_id or chest_id] = {song = song, chest = mapping.code}
            count = count + 1
        end
    end
    print(string.format("LoadMusicChests: %d songs open a music chest", count))
end

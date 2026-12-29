-- Auto-follow: the KH3 client sends the current world code on each map change.
-- Unknown codes leave the tab alone; the _DLC codes are Re Mind's.
KH3_WORLD_CODE_TO_TAB = {
    ["he"]     = "Olympus",
    ["he_DLC"] = "Re:Mind",
    ["tt"]     = "TT",
    ["ts"]     = "Toy Box",
    ["ra"]     = "Corona",
    ["mi"]     = "Monstropolis",
    ["fz"]     = "Arendelle",
    ["ca"]     = "Caribbean",
    ["bx"]     = "SanFran",
    ["kg"]     = "KG",
    ["kg_DLC"] = "Re:Mind",
    ["bt"]     = "Re:Mind",
    ["bt_DLC"] = "Re:Mind",
    ["rg"]     = "Radiant Garden",
    ["rg_DLC"] = "Radiant Garden",
    ["GardenOfAssemblage"] = "Overworld",
    ["po"]     = "100 Acre Woods",
    -- No tab of their own: these open the map that holds their pins
    ["ew"]     = "KG",
    ["dw"]     = "Overworld",
    -- Gummi zones (gm_50 is a cutscene)
    ["gm"]     = "Gummi Space",
    -- Kingdom Hearts 0.2 inside KH3 (/Game/Maps/APKH02*)
    ["APKH02CastleTown"]  = "0.2",
    ["APKH02WorldWithin"] = "0.2",
    ["APKH02Mirrors"]     = "0.2",
}

-- Nested tabs by room id, only where a room maps to a single tab
KH3_ROOM_ID_TO_SUBTAB = {
    ["he_01"] = "Realm Of The Gods",
    ["he_03"] = "Thebes",
    ["he_04"] = "Thebes",
    ["ts_01"] = "Andy's House",
    ["ra_02"] = "The Kingdom",
    ["mi_01"] = "Monsters Inc.",
    ["mi_02"] = "The Factory",
    ["mi_03"] = "Power Plant",
    ["mi_04"] = "Door Vault",
    ["ca_01"] = "Port Royal",
    -- Gummi zones 1 to 3
    ["gm_01"] = "Starlight Way",
    ["gm_02"] = "Misty Stream",
    ["gm_03"] = "The Eclipse",
    -- 0.2 maps; stairs, corridor, tunnel and Phantom Aqua arenas are behind World Within mirrors
    ["APKH02CastleTown"]      = "Castle Town",
    ["APKH02WorldWithin"]     = "World Within",
    ["APKH02Stairs"]          = "World Within",
    ["APKH02Corridor"]        = "World Within",
    ["APKH02Tunnel"]          = "World Within",
    ["APKH02Phantom"]         = "World Within",
    ["APKH02MirrorChallenge"] = "World Within",
    ["APKH02Forest"]          = "Forest of Thorns",
    ["APKH02Depths"]          = "Depths of Darkness",
}

-- Nested tabs by minimap id (tells the Galaxy Toys floors and the Caribbean islands apart)
KH3_MINIMAP_ID_TO_SUBTAB = {
    -- Galaxy Toys: U is the top floor, d01 to d03 the vents
    ["ts02_1"]          = "Galaxy 1F+Top",
    ["ts02_U"]          = "Galaxy 1F+Top",
    ["ts02_2"]          = "Galaxy 2F+Vents",
    ["ts02_d01"]        = "Galaxy 2F+Vents",
    ["ts02_d02"]        = "Galaxy 2F+Vents",
    ["ts02_d03"]        = "Galaxy 2F+Vents",
    ["ts02_3"]          = "Galaxy 3F",
    ["ts02_3a"]         = "Galaxy 3F",
    ["ts02_3b"]         = "Galaxy 3F",
    ["ts02_3c"]         = "Galaxy 3F",
    ["ra01_01"]         = "Hills A+Tower",  -- Kingdom of Corona: The Forest / Tower
    ["ca02_Center"]     = "Horseshoe",      -- Horseshoe Island
    ["ca02_Forest"]     = "Exile Island",
    ["ca02_Lagoon"]     = "Sandbar Isle",
    ["ca02_Monkey"]     = "Verdemontaña",   -- Isla Verdemontaña
    ["ca02_Pirates_01"] = "Huddled Isles",
    ["ca02_Pirates_02"] = "Huddled Isles",  -- Undersea Cavern: same map pins as Huddled Isles
    ["ca02_Pirates_03"] = "Huddled Isles",
    ["ca02_Pirates_04"] = "Huddled Isles",
    ["ca02_Rock"]       = "Confinement",    -- Confinement Island
    ["ca02_SunkenShip_01"] = "Ship's End",
    ["ca02_SunkenShip_02"] = "Ship's End",
    ["ca02_Twoway_01"]  = "Isla Mastiles",  -- Isla de los Mástiles
    ["ca02_Twoway_02"]  = "Isla Mastiles",
    ["ca02_west"]       = "Isle of Luck",
    -- ca02 variants are the open High Seas: no single island.
}

-- The client sends "" for a field it does not know.
local function bounceField(data, key)
    local value = data[key]
    if value == nil or value == "" then return nil end
    return value
end

function onKH3MapChanged(message)
    local data = message and message.data
    if type(data) ~= "table" then return end
    if data["kh3_tracker_event"] ~= "map_changed" then return end

    local world_code = bounceField(data, "kh3_world_code")
    local tab = world_code and KH3_WORLD_CODE_TO_TAB[world_code]
    if not tab then
        print(string.format("onKH3MapChanged: no tab mapping for world_code=%s (level_path=%s)",
            tostring(world_code), tostring(data["kh3_level_path"])))
        return
    end

    print(string.format("onKH3MapChanged: world_code=%s -> ActivateTab '%s'", world_code, tab))
    Tracker:UiHint("ActivateTab", tab)

    local minimap_id = bounceField(data, "kh3_minimap_id")
    local subtab = minimap_id and KH3_MINIMAP_ID_TO_SUBTAB[minimap_id]
    local room_id = bounceField(data, "kh3_room_id") or bounceField(data, "kh3_level_id")
    if not subtab then
        subtab = room_id and KH3_ROOM_ID_TO_SUBTAB[room_id]
    end
    if subtab then
        print(string.format("onKH3MapChanged: minimap_id=%s room_id=%s -> ActivateTab '%s'",
            tostring(minimap_id), tostring(room_id), subtab))
        Tracker:UiHint("ActivateTab", subtab)
    else
        print(string.format("onKH3MapChanged: no nested tab for minimap_id=%s room_id=%s",
            tostring(minimap_id), tostring(room_id)))
    end
end

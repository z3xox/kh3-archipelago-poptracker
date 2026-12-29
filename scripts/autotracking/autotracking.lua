-- KH3 Archipelago Auto-Tracking
ScriptHost:LoadScript("scripts/autotracking/item_mapping.lua")
ScriptHost:LoadScript("scripts/autotracking/location_mapping.lua")
ScriptHost:LoadScript("scripts/autotracking/overworld_map.lua")
ScriptHost:LoadScript("scripts/autotracking/seed_checks.lua")
ScriptHost:LoadScript("scripts/autotracking/seed_settings.lua")
ScriptHost:LoadScript("scripts/autotracking/hints.lua")
ScriptHost:LoadScript("scripts/autotracking/map_follow.lua")

PLAYER_ID = -1
TEAM_NUMBER = 0
CUR_INDEX = -1

function onItem(index, item_id, item_name, player_id)
    if index <= CUR_INDEX then
        return
    end
    CUR_INDEX = index

    if not item_name then
        print(string.format("onItem: nil item_name for id %s", item_id))
        return
    end

    local mapping = ITEM_MAPPING_BY_NAME[item_name]
    if not mapping then
        return
    end

    local obj = Tracker:FindObjectForCode(mapping.code)
    if not obj then
        return
    end

    if mapping.type == "toggle" then
        obj.Active = true
    elseif mapping.type == "progressive" then
        if obj.CurrentStage then
            obj.CurrentStage = obj.CurrentStage + 1
        end
    elseif mapping.type == "consumable" then
        obj.AcquiredCount = (obj.AcquiredCount or 0) + 1
    elseif mapping.type == "consumable_max" then
        obj.AcquiredCount = mapping.max or obj.AcquiredCount
    end
    -- Some items also switch on a second toggle (Endymion).
    if mapping.also then
        local also = Tracker:FindObjectForCode(mapping.also)
        if also then also.Active = true end
    end
    print(string.format("onItem: tracked '%s' -> %s", item_name, mapping.code))
end

function onLocation(location_id, location_name)
    local mapping = LOCATION_MAPPING[location_id]
    if not mapping then return end

    local section = Tracker:FindObjectForCode(mapping.code)
    if section then
        section.AvailableChestCount = 0
    end

    local section_name = mapping.code:match("^@[^/]+/(.+)$")
    forEachOverworldMirror(section_name, function(ow_section)
        ow_section.AvailableChestCount = 0
    end)

    -- The Melody of Memory song clears with the last music chest it opens.
    local entry = MOM_SONG_BY_CHECK[location_id]
    if entry then
        MOM_SONG_BY_CHECK[location_id] = nil
        local chests = MOM_SONG_CHEST[entry.song]
        for i, code in ipairs(chests) do
            if code == entry.chest then
                table.remove(chests, i)
                break
            end
        end
        if #chests == 0 and LOCATION_MAPPING[MOM_SONG_LOCATION_BASE + entry.song] then
            onLocation(MOM_SONG_LOCATION_BASE + entry.song, nil)
        end
    end
end

-- Without this, checks cleared on another seed would stay gray.
local function resetLocations()
    local function restore(section)
        section.AvailableChestCount = section.ChestCount
    end
    Tracker.BulkUpdate = true
    for _, mapping in pairs(LOCATION_MAPPING) do
        local section = Tracker:FindObjectForCode(mapping.code)
        if section then restore(section) end
        forEachOverworldMirror(mapping.code:match("^@[^/]+/(.+)$"), restore)
    end
    Tracker.BulkUpdate = false
end

function onClear(slot_data)
    CUR_INDEX = -1
    resetLocations()
    DetectApworldVersion(slot_data)
    ExpandSlotData(slot_data)
    ApplyLuckyEmblems(nil)
    LoadChestKeyblades(slot_data)
    LoadSongBonuses(slot_data)
    LoadMusicChests(slot_data)

    for name, mapping in pairs(ITEM_MAPPING_BY_NAME) do
        local obj = Tracker:FindObjectForCode(mapping.code)
        if obj then
            if mapping.type == "toggle" then
                obj.Active = false
            elseif mapping.type == "progressive" then
                obj.CurrentStage = 0
            elseif mapping.type == "consumable" or mapping.type == "consumable_max" then
                obj.AcquiredCount = 0
            end
        end
        if mapping.also then
            local also = Tracker:FindObjectForCode(mapping.also)
            if also then also.Active = false end
        end
    end

    autoFill(slot_data)

    PLAYER_ID = Archipelago.PlayerNumber or -1
    TEAM_NUMBER = Archipelago.TeamNumber or 0

    if PLAYER_ID > -1 then
        HINTS_ID = "_read_hints_" .. TEAM_NUMBER .. "_" .. PLAYER_ID
        LUCKY_EMBLEMS_ID = "kh3_lucky_emblems_" .. TEAM_NUMBER .. "_" .. PLAYER_ID
        Archipelago:SetNotify({HINTS_ID, LUCKY_EMBLEMS_ID})
        Archipelago:Get({HINTS_ID, LUCKY_EMBLEMS_ID})
    end
end

-- Re-applies the pool flags of the connected seed when "Hide Junk Checks" changes.
ScriptHost:AddWatchForCode("hide junk watch", "hide_junk_setting", ApplyPoolSettings)

Archipelago:AddClearHandler("clear handler", onClear)
Archipelago:AddItemHandler("item handler", onItem)
Archipelago:AddLocationHandler("location handler", onLocation)
Archipelago:AddSetReplyHandler("notify handler", OnNotify)
Archipelago:AddRetrievedHandler("notify launch handler", OnNotifyLaunch)
Archipelago:AddBouncedHandler("kh3 poptracker context bounce handler", onKH3MapChanged)

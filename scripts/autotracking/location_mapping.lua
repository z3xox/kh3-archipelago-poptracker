-- AP location id -> tracker section
LOCATION_MAPPING = {}

function AddLocationIds(ids)
    for id, mapping in pairs(ids) do
        LOCATION_MAPPING[id] = mapping
    end
end

ScriptHost:LoadScript("scripts/autotracking/location_ids/worlds.lua")
ScriptHost:LoadScript("scripts/autotracking/location_ids/optional_checks.lua")
ScriptHost:LoadScript("scripts/autotracking/location_ids/ingredients.lua")
ScriptHost:LoadScript("scripts/autotracking/location_ids/side_content.lua")
ScriptHost:LoadScript("scripts/autotracking/location_ids/extra_rewards.lua")
ScriptHost:LoadScript("scripts/autotracking/location_ids/song_bonuses.lua")
ScriptHost:LoadScript("scripts/autotracking/location_ids/kh02.lua")

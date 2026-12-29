-- Overworld mirrors: section name -> code(s) on the Overworld map.
OVERWORLD_SECTION_MAP = {}

function AddOverworldSections(sections)
    for name, codes in pairs(sections) do
        OVERWORLD_SECTION_MAP[name] = codes
    end
end

ScriptHost:LoadScript("scripts/autotracking/overworld_sections/generated.lua")
ScriptHost:LoadScript("scripts/autotracking/overworld_sections/child_checks.lua")
ScriptHost:LoadScript("scripts/autotracking/overworld_sections/worlds.lua")
ScriptHost:LoadScript("scripts/autotracking/overworld_sections/ingredients.lua")
ScriptHost:LoadScript("scripts/autotracking/overworld_sections/optional_checks.lua")

-- A section can have several Overworld mirrors.
function forEachOverworldMirror(section_name, apply)
    if not section_name then return end
    local codes = OVERWORLD_SECTION_MAP[section_name]
    if not codes then return end
    if type(codes) == "string" then codes = {codes} end
    for _, code in ipairs(codes) do
        local obj = Tracker:FindObjectForCode(code)
        if obj then apply(obj) end
    end
end

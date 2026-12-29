-- Apworld version: some rules depend on the version that generated the seed

-- One entry per stage of the setting: the first version with these rules, and the overlay offline.
APWORLD_VERSIONS = {
    {since = {2, 1, 3}, label = "2.1.3+"},
    {since = {2, 1, 7}, label = "2.1.7+"},
    {since = {2, 3, 0}, label = "2.3"},
}
-- Last version whose rules were checked; a newer seed gets a red overlay.
APWORLD_LAST_KNOWN = {2, 3, 0}

local OVERLAY_NORMAL = "#ffffff"
local OVERLAY_WARNING = "#ff5050"

-- Version of the connected seed: {text, stage, supported}; nil when offline.
SEED_APWORLD = nil

-- "2.3.0-beta.1" -> {2, 3, 0}
local function parseVersion(text)
    local major, minor, patch = tostring(text or ""):match("^v?(%d+)%.(%d+)%.?(%d*)")
    if not major then return nil end
    return {tonumber(major), tonumber(minor), tonumber(patch) or 0}
end

local function atLeast(version, other)
    for i = 1, 3 do
        if version[i] ~= other[i] then return version[i] > other[i] end
    end
    return true
end

-- Seeds that are too old, or name no version, get the oldest rules and the warning color.
function DetectApworldVersion(slot_data)
    local seed = type(slot_data) == "table" and slot_data["kh3_seed"]
    local text = type(seed) == "table" and seed["seed_creation_version"] or nil
    local version = parseVersion(text)
    local stage = 0
    for index, entry in ipairs(APWORLD_VERSIONS) do
        if version and atLeast(version, entry.since) then stage = index - 1 end
    end
    local supported = version ~= nil and atLeast(version, APWORLD_VERSIONS[1].since)
        and atLeast(APWORLD_LAST_KNOWN, version)
    SEED_APWORLD = {text = version and table.concat(version, ".") or "?", stage = stage, supported = supported}
    if not supported then
        print("apworld " .. tostring(text) .. " is not supported by this pack version: the logic may be wrong")
    end
    local setting = Tracker:FindObjectForCode("apworld_version_setting")
    if setting then setting.CurrentStage = stage end
    update_apworld_version_overlay()
end

-- The seed's exact version, or the stage's when offline or changed by hand.
function update_apworld_version_overlay()
    local setting = Tracker:FindObjectForCode("apworld_version_setting")
    if not setting then return end
    local detected = SEED_APWORLD and SEED_APWORLD.stage == setting.CurrentStage and SEED_APWORLD
    local entry = APWORLD_VERSIONS[setting.CurrentStage + 1]
    setting:SetOverlay(detected and detected.text or (entry and entry.label or ""))
    setting:SetOverlayColor((detected and not detected.supported) and OVERLAY_WARNING or OVERLAY_NORMAL)
    setting:SetOverlayFontSize(11)
end

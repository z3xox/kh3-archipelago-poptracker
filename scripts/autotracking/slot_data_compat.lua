-- Expands the compact slot_data of apworld 2.0.5+ into the keys the pack reads.

-- Mixed portals: keyblade code -> true when its world opens with the party member instead.
MIXED_PARTY_PORTALS = {}

local MIXED_PORTAL_KEYBLADES = {
    ["Re Mind"] = "kingdom_key",
    ["Keyblade Graveyard"] = "kb_starlight",
    ["Olympus"] = "kb_heros_origin",
    ["The Caribbean"] = "kb_wheel_of_fate",
    ["Arendelle"] = "kb_crystal_snow",
    ["Kingdom of Corona"] = "kb_ever_after",
    ["Dark World"] = "kb_oblivion",
    ["San Fransokyo"] = "kb_nano_gear",
    ["Monstropolis"] = "kb_happy_gear",
    ["Toy Box"] = "kb_favorite_deputy",
    ["Twilight Town"] = "kb_shooting_star",
    ["Radiant Garden"] = "kb_oathkeeper",
}

-- Before apworld 2.3.0 the Data Battles had a bit too, right after Dark World.
local RADIANT_GARDEN_BIT = 8

local function mixedPortalBits()
    local bits = {table.unpack(APWORLD_MIXED_PORTAL_BITS or {})}
    if Tracker:ProviderCountForCode("apworld_2_3_0") == 0 then
        table.insert(bits, RADIANT_GARDEN_BIT, "Radiant Garden")
    end
    return bits
end

local POOL_RANDOMIZE = 2
local POOL_VANILLA = 1

-- Runs are an index or {first index, count}.
local function expandRuns(runs)
    local out = {}
    for _, run in ipairs(runs or {}) do
        if type(run) == "table" then
            for i = 0, (tonumber(run[2]) or 0) - 1 do out[#out + 1] = run[1] + i end
        else
            out[#out + 1] = run
        end
    end
    return out
end

local function catalogIds(sha)
    local runs = APWORLD_CATALOGS and APWORLD_CATALOGS[sha]
    if not runs then return nil end
    local ids = {}
    for _, run in ipairs(runs) do
        for i = 0, run[2] - 1 do ids[#ids + 1] = run[1] + i end
    end
    return ids
end

-- location_catalog.active -> entries {ap id, nil, changes}, as older apworlds sent them.
local function expandCatalog(catalog)
    if type(catalog) ~= "table" or catalog["entries"] or not catalog["active"] then return end
    local ids = catalogIds(catalog["sha256"])
    if not ids then
        print("slot_data: unknown location catalog " .. tostring(catalog["sha256"]) .. ", update the pack")
        catalog["entries"] = {}
        return
    end
    local entries = {}
    for _, index in ipairs(expandRuns(catalog["active"])) do
        entries[#entries + 1] = {ids[index + 1], nil, {}}
    end
    for field, groups in pairs(catalog["changes"] or {}) do
        for _, group in ipairs(groups) do
            for _, offset in ipairs(expandRuns(group[2])) do
                local entry = entries[offset + 1]
                if entry then entry[3][field] = group[1] end
            end
        end
    end
    catalog["entries"] = entries
end

-- Apworld 2.3.0+: junk checks stay in the catalog but give a local consumable.
local function loadLocalJunk(catalog)
    LOCAL_JUNK = {}
    for _, entry in ipairs(type(catalog) == "table" and catalog["entries"] or {}) do
        local changes = type(entry) == "table" and entry[3]
        if type(changes) == "table" and changes["local_junk"] then
            LOCAL_JUNK[tonumber(entry[1])] = true
        end
    end
end

local function decodeMixedPortals(mask)
    MIXED_PARTY_PORTALS = {}
    mask = tonumber(mask) or 0
    for bit, region in ipairs(mixedPortalBits()) do
        if (mask >> (bit - 1)) & 1 == 1 then
            MIXED_PARTY_PORTALS[MIXED_PORTAL_KEYBLADES[region]] = true
        end
    end
end

-- Options = defaults of the generating apworld + the non-default values the seed sent.
local function expandOptions(slot_data, tracker)
    local defaults = APWORLD_OPTION_DEFAULTS and APWORLD_OPTION_DEFAULTS[tracker["defaults_sha256"]]
    if not defaults then
        print("slot_data: unknown option defaults " .. tostring(tracker["defaults_sha256"]) .. ", update the pack")
        defaults = {}
    end
    local options = {}
    for key, value in pairs(defaults) do options[key] = value end
    for key, value in pairs(tracker["options"] or {}) do options[key] = value end
    for key, value in pairs(options) do
        if slot_data[key] == nil then slot_data[key] = value end
    end
    -- Wall Run "starting" replaced Start With Wall Run.
    if slot_data["start_with_wall_run"] == nil then
        slot_data["start_with_wall_run"] = options["wall_run_mode"] == 0
    end
    if slot_data["kh3_randomizer"] == nil then
        local pools, exceptions, limiters = {}, {}, {}
        for option, name in pairs(APWORLD_POOL_NAMES or {}) do pools[name] = options[option] end
        pools["Sora"] = POOL_RANDOMIZE
        pools["Minigames"] = POOL_RANDOMIZE
        pools["Moogle Workshop"] = POOL_VANILLA
        for option, name in pairs(APWORLD_EXCEPTION_NAMES or {}) do exceptions[name] = options[option] == 1 end
        for option, name in pairs(APWORLD_LIMITER_NAMES or {}) do limiters[name] = options[option] end
        slot_data["kh3_randomizer"] = {pools = pools, exceptions = exceptions, limiters = limiters,
                                       lucky_emblems_per_check = options["lucky_emblems_per_check"]}
    end
end

function ExpandSlotData(slot_data)
    MIXED_PARTY_PORTALS = {}
    if type(slot_data) ~= "table" then return end
    local tracker = slot_data["universal_tracker"]
    if type(tracker) == "table" and tracker["defaults_sha256"] then
        expandOptions(slot_data, tracker)
    end
    expandCatalog(slot_data["location_catalog"])
    loadLocalJunk(slot_data["location_catalog"])
    if slot_data["portal_unlocks"] == 2 then
        decodeMixedPortals(slot_data["mixed_portal_unlocks"])
    end
end

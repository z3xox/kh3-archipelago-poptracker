-- Hint highlight: the hint status, or 100 + item flags when it has none
HIGHLIGHT_LEVEL = nil
if Highlight then
    HIGHLIGHT_LEVEL = {
        [10]  = Highlight.NoPriority,
        [20]  = Highlight.Avoid,
        [30]  = Highlight.Priority,
        [40]  = Highlight.None,
        [100] = Highlight.Unspecified,  -- Filler
        [101] = Highlight.Priority,     -- Progression
        [102] = Highlight.NoPriority,   -- Useful
        [103] = Highlight.Priority,     -- Progression + Useful
        [104] = Highlight.Avoid,        -- Trap
        [105] = Highlight.Priority,     -- Progression + Trap
        [106] = Highlight.NoPriority,   -- Useful + Trap
        [107] = Highlight.Priority,     -- Progression + Useful + Trap
    }
end

HINTS_ID = nil

-- Photographed Lucky Emblems, kept by the KH3 client in this DataStorage key
LUCKY_EMBLEMS_ID = nil
LUCKY_EMBLEM_SPOT_COUNT = 90

function ApplyLuckyEmblems(value)
    local captured = type(value) == "table" and value or {}
    for global_id = 1, LUCKY_EMBLEM_SPOT_COUNT do
        local obj = Tracker:FindObjectForCode(string.format("lucky_emblem_spot_%03d", global_id))
        if obj then
            obj.Active = captured[tostring(global_id)] == true
        end
    end
end

-- Apply highlight to every location section that maps to this AP location ID
function UpdateHints(locationID, hint)
    if not Highlight then return end

    local highlight
    if hint.status ~= 0 then
        -- player has manually set a priority in the AP client
        highlight = HIGHLIGHT_LEVEL[hint.status] or Highlight.Unspecified
    elseif (hint.item_flags & 1) == 1 then
        highlight = Highlight.Priority      -- Progression -> blue
    elseif hint.item_flags == 4 then
        highlight = Highlight.Avoid         -- Trap -> red
    else
        highlight = Highlight.NoPriority    -- Useful/Filler -> yellow
    end

    local mapping = LOCATION_MAPPING[locationID]
    if mapping then
        local obj = Tracker:FindObjectForCode(mapping.code)
        if obj then
            obj.Highlight = highlight
        else
            print(string.format("UpdateHints: no object for code %s", mapping.code))
        end
        local section_name = mapping.code:match("^@[^/]+/(.+)$")
        forEachOverworldMirror(section_name, function(ow_obj)
            ow_obj.Highlight = highlight
        end)
    else
        print(string.format("UpdateHints: location %s not in LOCATION_MAPPING", locationID))
    end
end

function OnNotify(key, value, old_value)
    if key == LUCKY_EMBLEMS_ID then
        ApplyLuckyEmblems(value)
    elseif value ~= old_value and key == HINTS_ID then
        Tracker.BulkUpdate = true
        for _, hint in ipairs(value) do
            if hint.finding_player == Archipelago.PlayerNumber then
                UpdateHints(hint.location, hint)
            end
        end
        Tracker.BulkUpdate = false
    end
end

function OnNotifyLaunch(key, value)
    if key == LUCKY_EMBLEMS_ID then
        ApplyLuckyEmblems(value)
    elseif key == HINTS_ID then
        Tracker.BulkUpdate = true
        for _, hint in ipairs(value) do
            if hint.finding_player == Archipelago.PlayerNumber then
                UpdateHints(hint.location, hint)
            end
        end
        Tracker.BulkUpdate = false
    end
end

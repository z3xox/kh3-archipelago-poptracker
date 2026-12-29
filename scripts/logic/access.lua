-- Item counts, combat levels and requirement routes

function hasCode(code)
    if not code then return false end
    return Tracker:ProviderCountForCode(code) > 0
end

function countCodes(codes)
    local count = 0
    for _, code in ipairs(codes) do
        if hasCode(code) then count = count + 1 end
    end
    return count
end

-- Levels returned by ^$ rules (fallbacks for the headless simulators).
LEVEL_NONE = AccessibilityLevel and AccessibilityLevel.None or 0
LEVEL_SEQUENCE_BREAK = AccessibilityLevel and AccessibilityLevel.SequenceBreak or 5
LEVEL_NORMAL = AccessibilityLevel and AccessibilityLevel.Normal or 6

-- Missing combat abilities turn a check yellow instead of red, unless the setting says Required.
function combatLevel(ok)
    if ok then return LEVEL_NORMAL end
    if hasCode("combat_sequence_break") then return LEVEL_SEQUENCE_BREAK end
    return LEVEL_NONE
end

-- ^$combat|code|... (all of them)
function combat(...)
    local codes = {...}
    return combatLevel(countCodes(codes) >= #codes)
end

-- ^$combat_any|code|...
function combat_any(...)
    return combatLevel(countCodes({...}) >= 1)
end

-- ^$combat_at_least|N|code|...
function combat_at_least(needed, ...)
    return combatLevel(countCodes({...}) >= (tonumber(needed) or 1))
end

-- Normal when enough entries are in logic, yellow when enough are at least sequence breaks.
function countLevel(counter, needed)
    if counter(LEVEL_NORMAL) >= needed then return LEVEL_NORMAL end
    if counter(LEVEL_SEQUENCE_BREAK) >= needed then return LEVEL_SEQUENCE_BREAK end
    return LEVEL_NONE
end

-- $has_any|code|...
function has_any(...)
    local codes = {...}
    for _, code in ipairs(codes) do
        if hasCode(code) then return 1 end
    end
    return 0
end

-- $has_at_least|N|code|...
function has_at_least(...)
    local args = {...}
    local needed = tonumber(args[1]) or 1
    local count = 0
    for i = 2, #args do
        if hasCode(args[i]) then count = count + 1 end
    end
    if count >= needed then return 1 end
    return 0
end

-- ============================================================
-- Requirement route evaluation
-- ============================================================

-- A route is a list of clauses {codes={...}, count=N, combat=true?}, all required.
local function routeLevel(route)
    local level = LEVEL_NORMAL
    for _, clause in ipairs(route) do
        if countCodes(clause.codes) < clause.count then
            if not clause.combat then return LEVEL_NONE end
            level = math.min(level, combatLevel(false))
        end
    end
    return level
end

-- Any one route is enough; no route means no requirement.
function anyRouteLevel(routes)
    if routes == nil or #routes == 0 then return LEVEL_NORMAL end
    local best = LEVEL_NONE
    for _, route in ipairs(routes) do
        best = math.max(best, routeLevel(route))
    end
    return best
end

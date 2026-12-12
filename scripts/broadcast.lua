-- Broadcast keyblade cells: the keyblade, its level as a number and a badge for its owned style.
-- Left click toggles the keyblade, right click toggles its style.

local STYLE_BADGE = "overlay|images/items/style_badge.png"
local BROADCAST_CELLS = {}

local function setting_stage(code)
    local obj = Tracker:FindObjectForCode(code)
    return obj and obj.CurrentStage or 0
end

local function toggle(code)
    local obj = code and Tracker:FindObjectForCode(code)
    if obj then obj.Active = not obj.Active end
end

local function counter_full(code)
    local obj = Tracker:FindObjectForCode(code)
    return obj ~= nil and obj.MaxCount > 0 and obj.AcquiredCount >= obj.MaxCount
end

-- Without a keyblade item, Ultima Weapon is owned with all its shards or a level.
local function is_owned(cell, level)
    if cell.keyblade then
        return Tracker:ProviderCountForCode(cell.keyblade) > 0
    end
    if ALWAYS_OWNED_KEYBLADES[cell.suffix] then
        return true
    end
    return level > 0 or (cell.shards ~= nil and counter_full(cell.shards))
end

local function toggle_owned(cell)
    if cell.keyblade then
        toggle(cell.keyblade)
        return
    end
    local obj = cell.shards and Tracker:FindObjectForCode(cell.shards)
    if obj then
        obj.AcquiredCount = counter_full(cell.shards) and 0 or obj.MaxCount
    end
end

local function refresh_cell(cell)
    local stylesanity = setting_stage("style_change_setting") == STYLE_CHANGE_KEYBLADE_SANITY
    local per_keyblade = setting_stage("keyblade_levels_setting") == KEYBLADE_LEVELS_PER_KEYBLADE
    local level = Tracker:ProviderCountForCode(cell.counter)
    local style = stylesanity and Tracker:ProviderCountForCode(cell.style) > 0
    local owned = is_owned(cell, level)
    -- A style only shows once its keyblade is owned.
    if not owned then
        cell.item.IconMods = "@disabled"
    else
        cell.item.IconMods = style and STYLE_BADGE or ""
    end
    cell.item:SetOverlay((owned and per_keyblade) and tostring(keyblade_display_level(level)) or "")
    cell.item:SetOverlayFontSize(11)
end

function refresh_broadcast_cells()
    for _, cell in ipairs(BROADCAST_CELLS) do
        refresh_cell(cell)
    end
end

-- keyblade_code is nil for Pandora's Power and Ultima Weapon; shards_code tracks Ultima Weapon.
local function make_cell(suffix, keyblade_code, name, shards_code)
    local cell = {
        suffix = suffix,
        keyblade = keyblade_code,
        shards = shards_code,
        counter = "lvl_" .. suffix,
        style = "style_" .. suffix,
        code = "bc_" .. suffix,
    }
    local item = ScriptHost:CreateLuaItem()
    item.Name = name
    item.Icon = ImageReference:FromPackRelativePath(KEYBLADE_ICONS[keyblade_code or suffix])
    item.CanProvideCodeFunc = function(self, code) return code == cell.code end
    item.ProvidesCodeFunc = function(self, code) return false end
    item.OnLeftClickFunc = function(self) toggle_owned(cell) end
    item.OnRightClickFunc = function(self) toggle(cell.style) end
    item.SaveFunc = function(self) return {} end
    item.LoadFunc = function(self, data) end
    cell.item = item
    for _, code in ipairs({cell.counter, cell.style, keyblade_code or shards_code}) do
        ScriptHost:AddWatchForCode("broadcast_" .. suffix .. "_" .. code, code, function() refresh_cell(cell) end)
    end
    table.insert(BROADCAST_CELLS, cell)
end

for _, keyblade_code in ipairs(KEYBLADE_LEVEL_KEYBLADES) do
    -- "images/items/keyblades/Kingdom Key.png" -> "Kingdom Key"
    local name = KEYBLADE_ICONS[keyblade_code]:match("([^/]+)%.png$")
    make_cell((keyblade_code:gsub("^kb_", "")), keyblade_code, name)
end
make_cell("pandoras_power", nil, "Pandora's Power")
make_cell("ultima_weapon", nil, "Ultima Weapon", "ultima_weapon_shard")

-- Pandora's Power is always owned, so it only shows with Stylesanity or per-keyblade levels.
function update_broadcast_layout()
    local stylesanity = setting_stage("style_change_setting") == STYLE_CHANGE_KEYBLADE_SANITY
    local per_keyblade = setting_stage("keyblade_levels_setting") == KEYBLADE_LEVELS_PER_KEYBLADE
    local extra = stylesanity or per_keyblade
    Tracker:AddLayouts(extra and "layouts/broadcast_keyblades_extra.json" or "layouts/broadcast_keyblades.json")
    refresh_broadcast_cells()
end

-- The Heart Piece counter tops out at the seed's goal, so it lights up once the goal is met.
function update_heart_piece_max()
    local counter = Tracker:FindObjectForCode("heart_piece")
    local goal = Tracker:ProviderCountForCode("heart_piece_goal")
    if counter and goal > 0 then
        pcall(function() counter.MaxCount = goal end)
    end
end

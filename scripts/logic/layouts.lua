-- Layouts and overlays that follow the settings

-- Stylesanity on: per-keyblade Style Change unlocks instead of the shared one.
STYLE_CHANGE_KEYBLADE_SANITY = 1

-- Keyblade Levels: 0 = start at max, 1 = shuffled (shared counter),
-- 2 = keyblade upgrade sanity (one counter per keyblade).
KEYBLADE_LEVELS_SHUFFLED = 1
KEYBLADE_LEVELS_PER_KEYBLADE = 2

function keyblade_levels_mode()
    local obj = Tracker:FindObjectForCode("keyblade_levels_setting")
    return obj and obj.CurrentStage or 0
end

function update_gimmick_layout()
    local obj = Tracker:FindObjectForCode("style_change_setting")
    local style_sanity = obj and obj.CurrentStage == STYLE_CHANGE_KEYBLADE_SANITY
    local with_level_counter = keyblade_levels_mode() == KEYBLADE_LEVELS_SHUFFLED
    if style_sanity then
        Tracker:AddLayouts(with_level_counter and "layouts/gimmick_stylesanity_levels.json"
                           or "layouts/gimmick_stylesanity.json")
    else
        Tracker:AddLayouts(with_level_counter and "layouts/gimmick_shared_levels.json"
                           or "layouts/gimmick_shared.json")
    end
end

-- Groups hidden when their setting is off: {layout key, setting, code}.
OPTION_GROUPS = {
    {"group_party_members", "portal_unlocks_setting", "party_portals_shown"},
    {"group_gummi_space", "space_setting", "active_space"},
    {"group_wall_runs", "wall_run_mode_setting", "wall_run_split"},
    {"group_playable_characters", "ally_characters_setting", "active_ally_characters"},
}

function update_option_groups()
    for _, group in ipairs(OPTION_GROUPS) do
        local shown = Tracker:ProviderCountForCode(group[3]) > 0
        Tracker:AddLayouts("layouts/" .. group[1] .. (shown and ".json" or "_hidden.json"))
    end
end

-- Keyblade upgrade sanity adds a row for Pandora's Power and Ultima Weapon levels.
function update_keyblades_layout()
    if keyblade_levels_mode() == KEYBLADE_LEVELS_PER_KEYBLADE then
        Tracker:AddLayouts("layouts/keyblades_levels.json")
    else
        Tracker:AddLayouts("layouts/keyblades.json")
    end
end

-- Keyblades with a Moogle Workshop upgrade check.
KEYBLADE_LEVEL_KEYBLADES = {
    "kingdom_key", "kb_shooting_star", "kb_heros_origin", "kb_favorite_deputy", "kb_ever_after",
    "kb_wheel_of_fate", "kb_crystal_snow", "kb_hunny_spout", "kb_nano_gear", "kb_happy_gear",
    "kb_classic_tone", "kb_grand_chef", "kb_starlight", "kb_oathkeeper", "kb_oblivion",
}

-- A keyblade starts at level 0 and gains one level per level item.
function keyblade_display_level(items)
    return items or 0
end

-- "kb_ever_after" -> "lvl_ever_after", "kingdom_key" -> "lvl_kingdom_key"
function keyblade_level_counter(keyblade_code)
    return "lvl_" .. (keyblade_code:gsub("^kb_", ""))
end

function update_keyblade_level_overlays()
    local per_keyblade = keyblade_levels_mode() == KEYBLADE_LEVELS_PER_KEYBLADE
    for _, code in ipairs(KEYBLADE_LEVEL_KEYBLADES) do
        local keyblade = Tracker:FindObjectForCode(code)
        if keyblade then
            if per_keyblade and keyblade.Active then
                local counter = Tracker:FindObjectForCode(keyblade_level_counter(code))
                keyblade:SetOverlay(tostring(keyblade_display_level(counter and counter.AcquiredCount)))
                keyblade:SetOverlayFontSize(11)
            else
                keyblade:SetOverlay("")
            end
        end
    end
end

-- Minigame rank settings share one icon: overlay "<minigame> <rank>".
MINIGAME_RANK_SETTINGS = {
    {"verum_rex_rank",      "VR"},
    {"festival_dance_rank", "FD"},
    {"frozen_slider_rank",  "FS"},
    {"flash_tracer_a_rank", "FTA"},
    {"flash_tracer_b_rank", "FTB"},
}
local MINIGAME_RANK_LETTERS = {"J", "D", "C", "B", "A"}

function update_minigame_rank_overlays()
    for _, entry in ipairs(MINIGAME_RANK_SETTINGS) do
        local obj = Tracker:FindObjectForCode(entry[1])
        if obj then
            obj:SetOverlay(entry[2] .. " " .. (MINIGAME_RANK_LETTERS[obj.CurrentStage + 1] or "?"))
            obj:SetOverlayFontSize(11)
        end
    end
end

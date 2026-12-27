-- Table-wide settings, switched from the Settings object (src/objects/settings_panel.lua).
-- Part of the Global script (loaded via require from src/global/main.lua).
--
-- To add a setting: add a line to SETTINGS_DEFS, then read it with settings_get("<key>").
-- Values are saved with the game (Global onSave) and restored on load.

SETTINGS_DEFS = {
    {key = "dice_return",      label = "Return dice after roll",  default = true},
    {key = "flat_out_seconds", label = "Flat Out seconds button", default = true},
    {key = "auto_time",        label = "Auto time update",        default = true},
    {key = "roof_gear",        label = "Gear on roof (painted cars)", default = true},
    {key = "soft_tires",       label = "Soft tires wear marker",  default = true},
}

local settings_values = {}

local function settings_def(key)
    for _, def in ipairs(SETTINGS_DEFS) do
        if def.key == key then return def end
    end
    return nil
end

function settings_get(key)
    if not settings_def(key) then return nil end
    return settings_values[key]
end

-- params = {key = string, value = boolean, color = player colour or nil}
function settings_set(params)
    local def = settings_def(params.key)
    if def == nil or type(params.value) ~= "boolean" then return false end
    if settings_values[def.key] == params.value then return true end
    settings_values[def.key] = params.value
    broadcastToAll((params.color or "Someone") .. ' turned "' .. def.label .. '" ' .. (params.value and "ON" or "OFF"),
        broadcast_tint)
    return true
end

-- Array of {key, label, value} in SETTINGS_DEFS order.
function settings_list()
    local list = {}
    for _, def in ipairs(SETTINGS_DEFS) do
        list[#list + 1] = {key = def.key, label = def.label, value = settings_values[def.key]}
    end
    return list
end

-- Restores settings from the saved table (missing or malformed values use the defaults).
function settings_load_table(saved)
    for _, def in ipairs(SETTINGS_DEFS) do settings_values[def.key] = def.default end
    if type(saved) ~= "table" then return end
    for _, def in ipairs(SETTINGS_DEFS) do
        if type(saved[def.key]) == "boolean" then
            settings_values[def.key] = saved[def.key]
        end
    end
end

function settings_state()
    return settings_values
end

-- Whole-game state string helpers (used by tests and older code paths).
function settings_load(save_state)
    local data = game_state_decode(save_state)
    settings_load_table(data.settings)
end

function settings_save_state()
    return JSON.encode({settings = settings_values})
end

-- Decodes the onSave string; returns a table (empty if missing or corrupt).
function game_state_decode(save_state)
    if type(save_state) ~= "string" or save_state == "" then return {} end
    local okay, data = pcall(JSON.decode, save_state)
    if not okay or type(data) ~= "table" then return {} end
    return data
end

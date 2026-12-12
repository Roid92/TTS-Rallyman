-- Automatic time update: every colour's time display follows its two hands by itself.
-- Part of the Global script (loaded via require from src/global/main.lua).
--
-- TTS has no "hand changed" event (and does not document whether zone/rotate events fire for
-- hand zones), so the hands are checked every AUTO_TIME_INTERVAL seconds: a signature of both
-- hands (objects, side, quantity) is compared with the last one. When it changed and the time
-- differs from the display, the display is updated and everyone is told.
-- Setting "auto_time" (default ON). The Update Time button keeps working either way.

local AUTO_TIME_INTERVAL = 1
local AUTO_TIME_COLORS = {"Red", "Yellow", "Blue", "Green", "Orange", "Purple"}

local signatures = {}      -- colour -> last hand signature
local first_check = true   -- the first check after load corrects displays silently
local was_on = true

local function hand_signature(color)
    local parts = {}
    for _, which in ipairs({"first", "second"}) do
        parts[#parts + 1] = which
        for _, obj in ipairs(hand_objects(color, which)) do
            parts[#parts + 1] = obj.getGUID() .. ":" .. (obj.is_face_down and "d" or "u") .. ":" .. tostring(obj.getQuantity())
        end
    end
    return table.concat(parts, ",")
end

local function check_color(color, force, silent)
    local sig = hand_signature(color)
    if not force and sig == signatures[color] then return end
    signatures[color] = sig
    local total, second_tokens = player_time_compute(color)
    if total < 0 then
        if not silent then
            broadcastToAll(color .. "'s time updated automatically: " .. TARDIS_TEXT, broadcast_tint)
        end
        return
    end
    local before = player_time_display_label(color)
    -- An empty hand keeps "-" rather than showing 0:00 for a player who never took anything.
    if total == 0 and before == "-" then return end
    local label = player_time_set(color, total, second_tokens)
    if label ~= before and not silent then
        broadcastToAll(color .. "'s time updated automatically: " .. label, broadcast_tint)
    end
end

function auto_time_tick()
    if not settings_get("auto_time") then
        was_on = false
        return
    end
    local force = first_check or not was_on   -- after load or after being switched back on
    local silent = first_check
    for _, color in ipairs(AUTO_TIME_COLORS) do
        if player_hands(color) ~= nil then check_color(color, force, silent) end
    end
    first_check = false
    was_on = true
end

function auto_time_onload()
    signatures = {}
    first_check = true
    was_on = true
    Wait.time(auto_time_tick, AUTO_TIME_INTERVAL, -1)
end

-- Automatic time update: every colour's time display follows its two hands by itself.
-- Part of the Global script (loaded via require from src/global/main.lua).
--
-- TTS has no "hand changed" event (and does not document whether zone/rotate events fire for
-- hand zones), so the hands are checked every AUTO_TIME_INTERVAL seconds: a signature of both
-- hands (objects, side, quantity) is compared with the last one. When it changed and the time
-- differs from the display, the display is updated and everyone is told.
-- A change is acted on only once the hands have stayed the same for two checks in a row, and not
-- while the player is dragging something or Take Gear is still moving cards, so a card passing
-- through a hand is never announced. Empty hands reset the time to 0:00 (a display that was never
-- set keeps "-"). A negative time is shown on the display; it is announced (TARDIS) only when the hands hold a Gear card.
-- Setting "auto_time" (default ON). The Update Time button keeps working either way.

local AUTO_TIME_INTERVAL = 1
local AUTO_TIME_COLORS = {"Red", "Yellow", "Blue", "Green", "Orange", "Purple"}

local seen = {}            -- colour -> hand signature at the previous check
local acted = {}           -- colour -> hand signature the display was last checked against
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

-- True while the hands may be half-way through a change: the player is dragging something or
-- Take Gear is still moving cards between the hands.
local function hands_busy(color)
    if gear_take_locked and gear_take_locked[color] then return true end
    local ok, holding = pcall(function() return Player[color].getHoldingObjects() end)
    return ok and type(holding) == "table" and #holding > 0
end

local function holds_gear_card(color)
    for _, which in ipairs({"first", "second"}) do
        for _, obj in ipairs(hand_objects(color, which)) do
            if is_gear_card(obj) then return true end
        end
    end
    return false
end

local function check_color(color, force, silent)
    if hands_busy(color) then
        seen[color] = nil
        return
    end
    local sig = hand_signature(color)
    if not force then
        if sig ~= seen[color] then
            seen[color] = sig      -- changed: wait one more check for it to settle
            return
        end
        if sig == acted[color] then return end
    end
    seen[color] = sig
    acted[color] = sig
    local total, second_tokens = player_time_compute(color)
    local before = player_time_display_label(color)
    -- Empty hands reset the time to 0:00; a display that was never set keeps "-".
    if total == 0 and before == "-" then return end
    local label = player_time_set(color, total, second_tokens)
    if label == before or silent then return end
    if total >= 0 then
        broadcastToAll(color .. "'s time updated automatically: " .. label, broadcast_tint)
    elseif holds_gear_card(color) then
        -- Seconds taken before the first Gear card of a stage are normal: only the display shows them.
        broadcastToAll(color .. "'s time updated automatically: " .. TARDIS_TEXT, broadcast_tint)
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
    seen = {}
    acted = {}
    first_check = true
    was_on = true
    Wait.time(auto_time_tick, AUTO_TIME_INTERVAL, -1)
end

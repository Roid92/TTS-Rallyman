-- Wear Markers of soft tires: the right marker lies on the soft dashboard by itself.
-- Part of the Global script (loaded via require from src/global/main.lua).
--
-- Copilot Pack rules: a car on softs starts with marker T1 on the dashed outline of its dashboard and
-- goes one step up at the end of each own turn. T1-T4 allow 4 Loss of Control symbols, T5-T6 allow 3;
-- after T6 there is no marker and the limit printed on the dashboard (2) applies.
--
-- Nothing is tracked: the number of finished turns is the number of Gear cards in both hands, plus a
-- used Spare Tire (a turn that takes no Gear card). Empty hands are T1 again.
-- The hands are read once every SOFT_TIRES_INTERVAL seconds and acted on after two equal checks, not
-- while the player drags something. Markers that are not needed go back to their places next to the
-- dashboard. The chat gets a message only when the limit changes.
-- Setting "soft_tires" (default ON); OFF leaves the markers to the players.

local SOFT_TIRES_INTERVAL = 1
local SOFT_TIRES_COLORS = {"Red", "Yellow", "Blue", "Green", "Orange", "Purple"}
local LAST_WEAR = 6             -- T6 is the last marker
local WORN_LIMIT = 2            -- printed on every soft dashboard
local PLACE_TOLERANCE = 0.15    -- a marker this close to its place is left alone
local DROP_HEIGHT = 1.2         -- markers are put down from just above the table

-- Three markers per colour: T1/T2, T3/T4, T5/T6. The odd number is the front side.
-- x and z are the marker's own place next to the dashboard.
local WEAR_MARKERS = {
    Red    = {{"70c775", -42.8385, -26.7798}, {"899f3c", -42.8385, -27.6141}, {"525903", -42.8385, -28.4484}},
    Yellow = {{"ce4b2a", -27.4615, -26.6861}, {"0e5c67", -27.4615, -27.5204}, {"3bf6d3", -27.4615, -28.3547}},
    Blue   = {{"88918b", -12.0200, -26.4300}, {"c35068", -12.0200, -27.2700}, {"1ab32d", -12.0200, -28.1000}},
    Green  = {{"e29b6d",   3.1645, -26.4300}, {"3c0139",   3.1645, -27.2700}, {"8de700",   3.1645, -28.1000}},
    Orange = {{"f9f4b7",  18.5160, -26.7762}, {"b64545",  18.5160, -27.6105}, {"7d1aff",  18.5160, -28.4448}},
    Purple = {{"2728a8",  34.0669, -26.7483}, {"deba2f",  34.0669, -27.5826}, {"b7a0ff",  34.0669, -28.4169}},
}

local seen = {}      -- colour -> what the previous check found
local limits = {}    -- colour -> limit at the last action (nil = no soft tires, or not known yet)

-- Place of the dashed outline on a soft dashboard, in the dashboard's own units.
local function outline_position(name)
    local x = 0.7                                   -- every GT, R5 and R6 Soft-Asphalt
    if name:find("^R4") then
        x = 0.05
    elseif name:find("^R%d") and name:find("Gravel", 1, true) then
        x = 0.38
    end
    return {x, 0.2, -0.38}
end

-- T number for the colour's hands: 1 before the first turn is finished.
function soft_tires_wear(color)
    local wear = 1
    for _, which in ipairs({"first", "second"}) do
        for _, obj in ipairs(hand_objects(color, which)) do
            if is_gear_card(obj) or is_used_spare_tire(obj) then wear = wear + 1 end
        end
    end
    return wear
end

function soft_tires_limit(wear)
    if wear <= 4 then return 4 end
    if wear <= LAST_WEAR then return 3 end
    return WORN_LIMIT
end

-- The colour's soft dashboard on the table (the one nearest to its markers), or nil.
local function soft_dashboard(color)
    local home = WEAR_MARKERS[color][1]
    local best, best_dist
    for _, obj in ipairs(getObjectsWithAllTags({"Dashboard", color}) or {}) do
        if obj.getName():find("Soft", 1, true) then
            local p = obj.getPosition()
            local dist = (p.x - home[2]) ^ 2 + (p.z - home[3]) ^ 2
            if best == nil or dist < best_dist then best, best_dist = obj, dist end
        end
    end
    return best
end

local function angle_diff(a, b)
    return math.abs((a - b + 180) % 360 - 180)
end

-- Puts a marker down at x, z with the given heading and side, unless it already lies there.
local function put_marker(marker, x, y, z, heading, face_down)
    local p, r = marker.getPosition(), marker.getRotation()
    local flip = face_down and 180 or 0
    if math.abs(p.x - x) <= PLACE_TOLERANCE and math.abs(p.z - z) <= PLACE_TOLERANCE
        and angle_diff(r.z, flip) < 90 and angle_diff(r.y, heading) < 10 then
        return
    end
    marker.setPosition({x, y, z})
    marker.setRotation({0, heading, flip})
end

local function place_markers(color, dashboard, wear)
    local needed = nil
    if dashboard ~= nil and wear <= LAST_WEAR then needed = math.ceil(wear / 2) end
    -- first clear the outline, then put the new marker there
    for i, def in ipairs(WEAR_MARKERS[color]) do
        local marker = getObjectFromGUID(def[1])
        if i ~= needed and marker ~= nil and marker.held_by_color == nil then
            put_marker(marker, def[2], DROP_HEIGHT, def[3], 180, false)
        end
    end
    local marker = needed and getObjectFromGUID(WEAR_MARKERS[color][needed][1])
    if marker and marker.held_by_color == nil then
        local p = dashboard.positionToWorld(outline_position(dashboard.getName()))
        put_marker(marker, p.x, p.y + 0.2, p.z, dashboard.getRotation().y, wear % 2 == 0)
    end
end

local function check_color(color)
    local dashboard = soft_dashboard(color)
    if hands_busy(color) or (dashboard ~= nil and dashboard.held_by_color ~= nil) then
        seen[color] = nil
        return
    end
    local wear = soft_tires_wear(color)
    local found = dashboard and (dashboard.getGUID() .. ":" .. wear) or "none"
    if found ~= seen[color] then
        seen[color] = found        -- changed: wait one more check for it to settle
        return
    end
    place_markers(color, dashboard, wear)
    if dashboard == nil then
        limits[color] = nil
        return
    end
    local limit = soft_tires_limit(wear)
    if limits[color] ~= nil and limits[color] ~= limit then
        broadcastToAll(color .. "'s soft tires: Loss of Control limit is now " .. limit
            .. (wear <= LAST_WEAR and " (T" .. wear .. ")" or " (worn out)"), broadcast_tint)
    end
    limits[color] = limit
end

function soft_tires_tick()
    if not settings_get("soft_tires") then
        seen, limits = {}, {}
        return
    end
    for _, color in ipairs(SOFT_TIRES_COLORS) do
        if player_hands(color) ~= nil then check_color(color) end
    end
end

function soft_tires_onload()
    seen, limits = {}, {}
    Wait.time(soft_tires_tick, SOFT_TIRES_INTERVAL, -1)
end

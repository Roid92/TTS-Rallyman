-- Player boxes: Update Time buttons (on the table) and time calculation.
-- Part of the Global script (loaded via require from src/global/main.lua).

-- Update Time buttons sit on the table surface at fixed places just above each player box (where
-- they were on the box), whether the box is there or not. They follow the table_buttons.lua rule:
-- created once on load, only edited afterwards. Any player may update or clear any colour's time.

-- Fixed places on the table (world X, Z), where the buttons used to be on each player box.
-- Y is 1.1 for all. Edit here to move them.
local TIME_BUTTONS = {
    {color = "Red",    update = {-40.86, -25.35}, display = {-38.71, -25.35}},
    {color = "Yellow", update = {-25.50, -25.43}, display = {-23.35, -25.43}},
    {color = "Blue",   update = { -9.96, -25.44}, display = { -7.81, -25.44}},
    {color = "Green",  update = {  5.24, -25.26}, display = {  7.39, -25.26}},
    {color = "Orange", update = { 20.55, -25.46}, display = { 22.70, -25.46}},
    {color = "Purple", update = { 36.16, -25.45}, display = { 38.31, -25.45}},
}
local TIME_BUTTON_Y = 1.1
local BOX_BUTTON_SCALE = 0.0206      -- = scale 2 the buttons had on the box / table surface scale 96.93

player_times = {}                    -- colour -> {label =, tooltip =}, saved with the game
local box_colors = {}                -- colours that have Update Time buttons

local function time_display_show(color)
    local t = player_times[color]
    table_button_show("box_time_display_" .. color, {
        label = t and t.label or "-",
        tooltip = t and t.tooltip or "",
    })
    stage_times_refresh()
end

function player_box_onload()
    box_colors = {}
    if getObjectFromGUID(TABLE_SURFACE_GUID) == nil then return end
    for _, place in ipairs(TIME_BUTTONS) do
        local color = place.color
        local common = {
            function_owner = Global,
            rotation       = {0, 0, 180},
            scale          = {BOX_BUTTON_SCALE, BOX_BUTTON_SCALE, BOX_BUTTON_SCALE},
            height         = 350,
            font_size      = 150,
            color          = color,
            font_color     = "White",
        }
        local update = {}
        for k, v in pairs(common) do update[k] = v end
        update.click_function = "box_update_time_" .. color
        update.label = "Update\nTime"
        update.width = 540                -- TTS 2.0 draws buttons larger: 700 touched the display
        update.position = table_button_position({place.update[1], TIME_BUTTON_Y, place.update[2]})
        update.tooltip = "Click to calculate " .. color .. "'s time from the cards and Second tokens in both hands.\nRight click to clear."
        table_button_add(update)

        local display = {}
        for k, v in pairs(common) do display[k] = v end
        display.click_function = "box_time_display_" .. color
        display.label = "-"
        display.width = 400
        display.position = table_button_position({place.display[1], TIME_BUTTON_Y, place.display[2]})
        display.tooltip = ""
        table_button_add(display)

        _G["box_update_time_" .. color] = function(obj, clicker, alt_click)
            if alt_click then player_time_clear(color, clicker) else player_time_update(color, clicker) end
        end
        _G["box_time_display_" .. color] = function() end
        box_colors[#box_colors + 1] = color
        time_display_show(color)
    end
end

function player_time_clear(color, clicker)
    player_times[color] = nil
    time_display_show(color)
    broadcastToAll(clicker .. " cleared " .. color .. "'s time.", broadcast_tint)
end

-- Time of a colour from the cards and Second tokens in both of its hands.
-- Returns total seconds (may be negative) and the Second tokens part (<= 0).
function player_time_compute(color)
    local time, second_tokens, geartypes, token_count
    local hand_object = {}
    for _, which in ipairs({"first", "second"}) do
        for _, obj in ipairs(hand_objects(color, which)) do hand_object[#hand_object + 1] = obj end
    end
    time = 0
    second_tokens = 0
    geartypes = {Gear1 = 50,Gear2=40,Gear3=30,Gear4=20,Gear5=15,Gear6=10,}

    for h=1, #hand_object do
        if hand_object[h].hasTag("Spare Tire Card") and hand_object[h].is_face_down then
            time= time + 60
        elseif hand_object[h].type == "Card" then
            for geartag , gearseconds in pairs(geartypes) do
                if hand_object[h].hasTag(geartag) and hand_object[h].is_face_down then
                    time= time + gearseconds
                elseif hand_object[h].hasTag(geartag) then
                    if string.find(hand_object[h].getGMNotes(),"SISU") then
                        time= time + gearseconds
                    else
                        time= time + 60
                    end
                end
            end
        elseif string.find(hand_object[h].getName(),"second") then
            if hand_object[h].getQuantity()== -1 then
                token_count = 1
            else
                token_count = hand_object[h].getQuantity()
            end
            if string.find(hand_object[h].getName(),"5 seconds") then
                second_tokens = second_tokens -5 * token_count
            elseif string.find(hand_object[h].getName(),"3 seconds") then
                second_tokens = second_tokens -3 * token_count
            else
                second_tokens = second_tokens -1 * token_count
            end
        end
    end
    return time + second_tokens, second_tokens
end

function time_label(total)
    local sign = total < 0 and "-" or ""
    total = math.abs(total)
    return sign .. math.floor(total / 60) .. ":" .. string.format("%02d", math.floor(total % 60))
end

-- What the colour's display shows now ("-" when cleared or never set).
function player_time_display_label(color)
    local t = player_times[color]
    return t and t.label or "-"
end

-- Shows a computed time on the colour's display (and keeps it for saving). Returns the label.
function player_time_set(color, total, second_tokens)
    local label = time_label(total)
    player_times[color] = {label = label, tooltip = "Accrued time =" .. label .. "\n(includes Seconds tokens: " .. second_tokens .. ")"}
    time_display_show(color)
    return label
end

TARDIS_TEXT = "negative? Well OK, Doctor Who, with your TARDIS going backwards in time."

function player_time_update(color, clicker)
    local total, second_tokens = player_time_compute(color)
    local label = player_time_set(color, total, second_tokens)
    broadcastToAll(clicker .. " updated " .. color .. "'s time: " .. (total < 0 and TARDIS_TEXT or label), broadcast_tint)
end

function player_times_state()
    return player_times
end

-- Restores saved times (ignores anything malformed). Call after player_box_onload().
function player_times_load(saved)
    player_times = {}
    if type(saved) ~= "table" then saved = {} end
    for color, t in pairs(saved) do
        if type(t) == "table" and type(t.label) == "string" then
            player_times[color] = {label = t.label, tooltip = type(t.tooltip) == "string" and t.tooltip or ""}
        end
    end
    for _, color in ipairs(box_colors) do time_display_show(color) end
end

function return_object_player_color(obj)
    local colorlist
    colorlist = {"Purple", "Orange", "Green", "Blue", "Yellow", "Red"}
    for c=1, #colorlist do
        if obj.hasTag(colorlist[c]) then
            return colorlist[c]
        end
    end
    return nil
end

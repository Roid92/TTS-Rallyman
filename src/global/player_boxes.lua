-- Player boxes: Update Time buttons (on the table) and time calculation.
-- Part of the Global script (loaded via require from src/global/main.lua).

-- Update Time buttons sit on the table surface just above each player box (same place as when
-- they were on the box). On the table they follow the table_buttons.lua rule: created once on
-- load, only edited afterwards. Any player may update or clear any colour's time.

local BOX_BUTTON_LOCAL = {           -- positions on the box (box-local), as before
    update  = {-2.1, 0.2, 0.65},
    display = {-2.1, 0.2, -1.5},
}
local BOX_BUTTON_SCALE = 0.0206      -- = scale 2 on the box / table surface scale 96.93

player_times = {}                    -- colour -> {label =, tooltip =}, saved with the game
local box_colors = {}                -- colours that have Update Time buttons

local function time_display_show(color)
    local t = player_times[color]
    table_button_show("box_time_display_" .. color, {
        label = t and t.label or "-",
        tooltip = t and t.tooltip or "",
    })
end

function player_box_onload()
    box_colors = {}
    local surface = getObjectFromGUID(TABLE_SURFACE_GUID)
    if surface == nil then return end
    for _, box in ipairs(getObjectsWithAllTags({"Box"})) do
        local color = return_object_player_color(box)
        if color ~= nil then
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
            update.width = 700
            update.position = surface.positionToLocal(box.positionToWorld(BOX_BUTTON_LOCAL.update))
            update.tooltip = "Click to calculate " .. color .. "'s time from the cards and Second tokens in hand.\nRight click to clear."
            table_button_add(update)

            local display = {}
            for k, v in pairs(common) do display[k] = v end
            display.click_function = "box_time_display_" .. color
            display.label = "-"
            display.width = 400
            display.position = surface.positionToLocal(box.positionToWorld(BOX_BUTTON_LOCAL.display))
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
end

function player_time_clear(color, clicker)
    player_times[color] = nil
    time_display_show(color)
    broadcastToAll(clicker .. " cleared " .. color .. "'s time.", broadcast_tint)
end

function player_time_update(color, clicker)
    local time, second_tokens, geartypes, token_count, minutes, seconds, text
    local hand_object = hand_objects(color, "first")
    for _, obj in ipairs(hand_objects(color, "second")) do hand_object[#hand_object + 1] = obj end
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
    if (time+second_tokens) < 0 then
        broadcastToAll(clicker .. " updated " .. color .. "'s time: negative? Well OK, Doctor Who, with your TARDIS going backwards in time.", broadcast_tint)
        return
    end
    minutes = math.floor((time+second_tokens)/60)
    seconds = math.floor((time+second_tokens)%60)
    local label = minutes..":"..string.format("%02d",seconds)
    text = "Accrued time =".. label.."\n(includes Seconds tokens: "..second_tokens..")"
    player_times[color] = {label = label, tooltip = text}
    time_display_show(color)
    broadcastToAll(clicker .. " updated " .. color .. "'s time: " .. label, broadcast_tint)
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

-- Hotkeys, scripting buttons (numpad) and dice handling.
-- Part of the Global script (loaded via require from src/global/main.lua).

function hotkey_onload()
    addHotkey("Return Object (y)", function(S_color, object, pointerPosition, isKeyUp)
        return_action = isKeyUp and "released" or "pressed";
        KBS_return_obj(S_color, object, pointerPosition, isKeyUp)
    end, true)
    addHotkey("Roll individual Die (i)", function(S_color, object, pointerPosition, isKeyUp)
        roll_die = isKeyUp and "released" or "pressed";
        KBS_roll_die(S_color, object, pointerPosition, isKeyUp)
    end, true)
    addHotkey("Roll flat out (o)", function(S_color, object, pointerPosition, isKeyUp)
        roll_flat_out = isKeyUp and "released" or "pressed";
        KBS_roll_flat_out(S_color, object, pointerPosition, isKeyUp)
    end, true)
end

function KBS_roll_die(player_color, object, pointerPosition, isKeyUp, overide)
    local result, value
    if isKeyUp == true or roll_die == "released" then
        return 1
    end
    if object.hasTag("Dice") then
        result = ray_scan(object.getPosition(), {"TILE"})
        if result ~= nil and #result > 0 then
            if tonumber(object.getGMNotes())<=6 then
                value = object.getGMNotes().. " gear"
            elseif tonumber(object.getGMNotes())<=9 then
                value = "coast"
            elseif tonumber(object.getGMNotes())<=12 then
                value = "leader"
            elseif tonumber(object.getGMNotes())<=15 then
                value = "brake"
            else
                value = "boost"
            end
            dice_button_hide()
            dice_roll_group({object}, 1, nil)
            broadcastToAll(player_color .. " rolled 1 [individual] "..value.." dice.", broadcast_tint)
        end
    end
end

function KBS_roll_flat_out(player_color, object, pointerPosition, isKeyUp, overide)
    local flat_out_Dicelist, dicelist, brakedice, result, brakedicetext
    if isKeyUp == true or roll_flat_out == "released" then
        return 1
    end
    if object.type == "Dice" or object.type == "Tile" then
        flat_out_Dicelist = {}
        dicelist = getObjectsWithTag("Dice")
        brakedice = 0
        for x = 1, #dicelist do
            result = ray_scan(dicelist[x].getPosition(), {"TILE"})
            if result ~= nil and #result > 0 then
                table.insert(flat_out_Dicelist, dicelist[x])
                if string.find(dicelist[x].getGMNotes(), "13") or string.find(dicelist[x].getGMNotes(), "14") or string.find(dicelist[x].getGMNotes(), "15") then
                    brakedice=brakedice+1
                end
            end
        end
        dice_button_hide()
        dice_roll_group(flat_out_Dicelist, 2, flat_out_seconds_on_rest(player_color))
        brakedicetext=""
        if brakedice > 0 then
            brakedicetext = "(+ "..brakedice.." Brake dice)"
        end
        if #flat_out_Dicelist > 0 then
            broadcastToAll(player_color .. " rolled " .. #flat_out_Dicelist - brakedice .. " [flat out] dice."..brakedicetext, broadcast_tint)
        end
    end
end

function KBS_return_obj(player_clicker_color, object, pointerPosition, isKeyUp)
    local color, box, pos, bag, deck_obj
    if isKeyUp == true or return_action == "released" then
        return 1
    end
    if return_action == "pressed" and object ~= nil and object.hasTag("Bag") then
        -- ignore bags.
    elseif return_action == "pressed" and object ~= nil then
        if object.hasTag("Dice") then
            return_die(object)
        elseif object.hasTag("Dashboard") then
            color = return_object_player_color(object)
            if color ~= nil then
                box = getObjectsWithAllTags( {"Box", color}) [1]
                if box ~= nil then
                    local rot = box.getRotation()
                    object.setRotation({rot.x, rot.y - 90, rot.z})
                    box.putObject(object)
                end
            end
        elseif object.getName() == "Debris" or object.getName() =="5 seconds" or object.getName() =="3 seconds" or object.getName() =="1 second"  then
            broadcastToAll(player_clicker_color.. " returned ".. object.getName().. " token.", broadcast_tint)
            if object.getQuantity()== -1 then
                object.destruct()
            else
                pos = object.getPosition()
                object.takeObject({
                    position          = {pos.x,pos.y+4,pos.z},
                    callback_function = function (spawnobject) spawnobject.destruct() end,
                    smooth = false,
                })
            end
        elseif object.hasTag("Damage Token") then
            bag = getObjectsWithAllTags( {"Damage Tokens Bag"}) [1]
            if bag~= nil then
                broadcastToAll(player_clicker_color.. " returned damage token.", broadcast_tint)
                bag.putObject(object)
                bag.randomize()
            end
        elseif object.hasTag("Gear6") or object.hasTag("Gear5") or object.hasTag("Gear4") or object.hasTag("Gear3") or object.hasTag("Gear2") or object.hasTag("Gear1")  then
            for name, info in pairs(gear_return_positions) do
                if object.hasTag(name) then
                    deck_obj = return_deck_object(name)
                    if deck_obj ~= nil and deck_obj.type == "Deck" then
                        deck_obj.putObject(object)
                        deck_obj.shuffle()
                        broadcastToAll(player_clicker_color.. " returned ".. name .." card.", broadcast_tint)
                    else
                        object.setPosition(info.pos)
                        object.setRotation({0, 180, 180})
                    end
                end
            end
        end
    end
end

function return_die(object)
    local dice_return_Pos, value, offset, pos, rot
    dice_forget(object)
    dice_button_hide()
    dice_return_Pos = {{-14.19, 1.29, -19.32}, {-13.43, 1.29, -19.32}}
    value = tonumber(object.getGMNotes()) - 1
    offset = 0.76

    if value < 6 then
        pos = {-14.19 + (offset * value), 1.29, -19.32}
        rot = {270, 0, 0}
    else
        pos = {-14.19 + (offset * (value - 6)), 1.29, -20.54}
        rot = {90, 0, 0}
    end
    object.setPosition(pos)
    object.setRotation(rot)
end

function onScriptingButtonDown(index, pColor)
    local dicelist, die
    dice_button_hide()
    dice_forget()
    local pos = Player[pColor].getPointerPosition()
    pos.y = 2.5
    dicelist = getObjectsWithTag("Dice")
    if index <= 6 then
        for d=1, #dicelist do
            if dicelist[d].getGMNotes() == tostring(index) then
                dicelist[d].setPosition(pos)
            end
        end
    elseif index == 7 then
        die = find_available_die({7,8,9} , dicelist)
        if die == nil then
            broadcastToColor("Additional Coast dice not available.", pColor, broadcast_tint)
        else
            die.setPosition(pos)
        end
    elseif index == 8 then
        die = find_available_die({13,14,15} , dicelist)
        if die == nil then
            broadcastToColor("Additional Brake dice not available.", pColor, broadcast_tint)
        else
            die.setPosition(pos)
        end
    elseif index == 9 then
        for d=1, #dicelist do
            if dicelist[d].getGMNotes() == tostring(16) then
                dicelist[d].setPosition(pos)
            end
        end
    elseif index == 10 then
        die = find_available_die({10,11,12} , dicelist)
        if die == nil then
            broadcastToColor("Additional Leader dice not available.", pColor, broadcast_tint)
        else
            die.setPosition(pos)
        end
    end
end

function find_available_die(die_gmnote_list , dicelist)
    local offset, tilescan
    offset = 0.76
    for n = 1, #die_gmnote_list do
        for d=1, #dicelist do
            if dicelist[d].getGMNotes() == tostring(die_gmnote_list[n]) then
                local die_pos = dicelist[d].getPosition()
                tilescan = ray_scan(die_pos, {"Track Tile"})
                if tilescan == nil or #tilescan < 1 then
                    return dicelist[d]
                end
            end
        end
    end
    return nil
end

-- onLoad function sets up the button panel, input and loads required bags
function onLoad()
    clean_table_right_click_overide = false --- Default is false. When true, right clicking "Clean table button" will only unlock tiles.
    scandebug = true -- Default is set to false. (When set to True, Physics.cast will be visible for testing purposes.)
    broadcast_tint = "Green" --A uniform color that can be used for "broadcastToAll messages" for uniform process.
    gear_return_positions ={ --Starting position for Gear Decks
        Gear1={pos={-5.428, 0.89, -22.83}, color = {0.259, 0.678, 0.294}, relpos= {-0.056, -0.118, 0.235}},
        Gear2={pos={-3.117, 0.89, -22.83}, color = {0.753, 0.843, 0.192}, relpos= {-0.033, -0.147, 0.235}},
        Gear3={pos={-0.808, 0.89, -22.83}, color = {0.898, 0.761, 0.169}, relpos= {-0.009, -0.175, 0.235}},
        Gear4={pos={ 1.503, 0.89, -22.83}, color = {0.925, 0.604, 0.133}, relpos= { 0.015, -0.195, 0.235}},
        Gear5={pos={ 3.813, 0.89, -22.83}, color = {0.867, 0.349, 0.161}, relpos= { 0.039, -0.224, 0.235}},
        Gear6={pos={ 6.122, 0.89, -22.83}, color = {0.824, 0.157, 0.156}, relpos= { 0.063, -0.195, 0.235}},
    }

    -- get required bags by GUID
    coreGame = getObjectFromGUID("f87580") -- CoreGame
    onehundretten = getObjectFromGUID("a760ed") -- Expansion 110%
    theclimb = getObjectFromGUID("c11c98") -- Expansion The Climb
    rx = getObjectFromGUID("2077ac") -- Expansion RX
    copilot = getObjectFromGUID("c45959") -- Expansion Copilot

    single_tile_spawn_pos = {-37.80, 5, 0} -- default tile spawn location for signle tiles.
    gButtonPanel_buttons_onload() --Setup GButtonPanel and
    hotkey_onload()
    player_box_onload()
    randomize_decks_onload()

    printToAll("------------------------ \nRallyman Dirt (2023)\n------------------------",broadcast_tint)
end

function gButtonPanel_buttons_onload()
    -- Panel with setup buttons
    math.randomseed(os.time())
    -- get the button panel object by GUID
    gButtonPanel = getObjectFromGUID("4e93a3")
    -- create input field for tile number
    input = {}
    input.input_function = "input_func"
    input.function_owner = self
    input.label = "Tile No."
    input.alignment = 3
    input.position = {0.25, 0.5, -0.3}
    input.width = 1300
    input.scale = {0.15, 0.2, 0.3}
    input.height = 300
    input.font_size = 250
    input.tooltip = "Type tile number like '205a' into this field."

    gButtonPanel.createInput(input)

    -- create button to clean table
    button = {}
    button.click_function = "cleanTable"
    button.function_owner = self
    button.label = "Clean Table"
    button.alignment = 3
    button.position = {0.25, 0.5, 0.4}
    button.width = 1300
    button.scale = {0.15, 0.2, 0.3}
    button.height = 300
    button.font_size = 250
    button.tooltip = "Click to remove all tiles from the map."

    gButtonPanel.createButton(button)

    ----- input_rekee field
    input2 = {}
    input2.input_function = "input_rekee"
    input2.function_owner = self
    input2.label = "Paste Rekee Text\ninto this field."
    input2.alignment = 3
    input2.position = {-0.25, 0.5, -0.1}
    input2.width = 1300
    input2.scale = {0.15, 0.2, 0.3}
    input2.height = 1000
    input2.font_size = 70
    input2.tooltip = "Paste text from Rekee.net download file into this field.\n\nCreate track. Download file (rtg). Copy & Paste contents of file into this field."
    gButtonPanel.createInput(input2)

    -- create label for Rekee.net import.
    button = {}
    button.click_function = "nulfunc"
    button.function_owner = self
    button.label = "Import\nRekee.net"
    button.alignment = 3
    button.position = {-0.25, 0.5, 0.3}
    button.width = 0
    button.scale = {0.15, 0.2, 0.3}
    button.height = 0
    button.font_size = 250
    button.tooltip = "Paste text into field above."
    gButtonPanel.createButton(button)
end

function onPlayerConnect(player)
end

---------- Functions related to Taking time/gear cards:
function randomize_decks_onload()
    tabletopsurface = getObjectFromGUID("c86088")
    for name, info in pairs(gear_return_positions) do
        deck_obj = return_deck_object(name)
        if deck_obj ~= nil then
            deck_obj.shuffle()
            if deck_obj.type == "Deck" and found == false then
                found = true
            end
            tabletopsurface.createButton({
                click_function = 'deck_take_card' .. name,
                function_owner = Global,
                label          = "Take\n↓ "..name.." ↓",
                position       = {-info.relpos[1],info.relpos[2]-0.3,info.relpos[3]-0.019},
                rotation       = {0,0,180},
                scale          = {0.015,0.015,0.015},
                width          = 700,
                height         = 300,
                font_size      = 120,
                color          = info.color ,
                font_color     = "White",
                tooltip        = "[00ff00] ---- "..name.." ----[-]\nClick to take card. Right click to take card flipped to Loss of Control Side.",
            })
            local func = function(obj, player_clicker_color, alt_click)
                deck_take_card(obj, player_clicker_color, alt_click, name)
            end
            _G['deck_take_card' .. name] = func
        end
    end

    bag = getObjectsWithAllTags( {"Damage Tokens Bag"}) [1]
    if bag ~= nil then
        bag.randomize()
    end
end

function deck_take_card(obj, player_clicker_color, alt_click, deck)
    if player_clicker_color ~="Red" and player_clicker_color ~="Yellow" and player_clicker_color ~="Blue" and player_clicker_color ~="Green" and player_clicker_color ~="Orange" and player_clicker_color ~="Purple" then
        broadcastToColor(player_clicker_color.." can't draw Cards.", player_clicker_color, broadcast_tint)
        return 1
    end
    if alt_click then
        rot = {0, 180, 180}
    else
        rot = {0, 180, 0}
    end
    deck_obj = return_deck_object(deck)
    if deck_obj== nil then
        broadcastToColor("Deck not found.", player_clicker_color, broadcast_tint)
        return 1
    elseif deck_obj.type == "Deck" then
        newcard = deck_obj.dealToColorWithOffset({6.5,6.5,0}, false, player_clicker_color)
    elseif deck_obj.type == "Card" then
        handpos = Player[player_clicker_color].getHandTransform().position
        deck_obj.setPosition({handpos.x+6.5, handpos.y+6.5, handpos.z})
        newcard = deck_obj
    end
    rot = newcard.getRotation()
    if alt_click then
        newcard.setRotation({rot.x, 180, 0})
        if string.find(newcard.getGMNotes(),"SISU") then
            broadcastToAll(player_clicker_color.." took a ".. deck.. " card on the crash side and found SISU!!", broadcast_tint)
        else
            broadcastToAll(player_clicker_color.." took a ".. deck.. " card. (LOC)", broadcast_tint)
        end
    else
        newcard.setRotation({rot.x, 180, rot.z})
        broadcastToAll(player_clicker_color.." took a ".. deck.. " card.", broadcast_tint)
    end
end

---------- Functions related to Building/Cleaning up Tracks functions:
function cleanTable(obj, player_clicker_color, alt_click)
    print ("Cleaning Table")
    bags = getObjectsWithAllTags( {"Tile Box"})
    bag_list={}
    for b=1, #bags do
        if bags[b].getTags()[1]=="Tile Box" then
            table.insert(bag_list, bags[b].getTags()[2])
        elseif bags[b].getTags()[2]=="Tile Box" then
            table.insert(bag_list, bags[b].getTags()[1])
        end
    end
    for b =1, #bag_list do
        bag = getObjectsWithAllTags( {"Tile Box", bag_list[b]})[1]
        if bag ~= nil then
            tile = getObjectsWithAllTags( {"Track Tile", bag_list[b]})
            for t=1, #tile do
                tile[t].setLock(false)
                if clean_table_right_click_overide and alt_click then
                    --Only unlock.
                else
                    tile[t].setRotation({0.00, 270.00, 0.00})
                    bag.putObject(tile[t])
                end
            end
        end
    end
    dicelist = getObjectsWithTag("Dice")
    for d =1, #dicelist do
        return_die(dicelist[d])
    end
    debrislist = getObjectsWithTag("Debris")
    for d =1, #debrislist do
        debrislist[d].destruct()
    end
    print ("Table clean!")
end

-- Functions to import Rekee (Fixed: hex row parity, duplicates, and auto-cloning missing single-copy tiles like 326A+326B)
function input_rekee(obj, color, input, stillEditing)
    if not stillEditing then
        if input == nil or string.len(input) < 20 then
            broadcastToAll("Paste text from Rekee.net download file into this field.", broadcast_tint)
            return
        end

        local ok, data = pcall(function() return JSON.decode(input) end)
        if not ok or type(data) ~= "table" then
            broadcastToAll("Invalid JSON. Paste clean text from Rekee.net file.", broadcast_tint)
            return
        end

        local tiles = data.tiles or data.Tuiles
        if type(tiles) ~= "table" or #tiles == 0 then
            broadcastToAll("No tiles found in Rekee data.", broadcast_tint)
            return
        end

        cleanTable()

        local rekee_list = {}
        local xmin, xmax = 1000, -1000
        local ymin, ymax = 1000, -1000

        for idx, t in ipairs(tiles) do
            local raw_id = t.tuileId or t.TuileId or t.id or t.tileId
            local xcolumn = tonumber(t.x or t.X)
            local yrow = tonumber(t.y or t.Y)
            local rot_0 = tonumber(t.orientation or t.Orientation or t.rotation or 0)

            if raw_id and xcolumn and yrow then
                local tilename_0 = string.lower(tostring(raw_id))
                if xcolumn < xmin then xmin = xcolumn end
                if xcolumn > xmax then xmax = xcolumn end
                if yrow < ymin then ymin = yrow end
                if yrow > ymax then ymax = yrow end

                local rot_360 = (rot_0 - 2) * 60 + 30

                table.insert(rekee_list, {
                    tilename_0 = tilename_0,
                    xcolumn = xcolumn,
                    yrow = yrow,
                    rot_360 = rot_360
                })
            end
        end

        local y_row_offset = ymax - 2
        local x_column_offset = xmin - math.floor((xmin - xmax) / 2)
        local xoffset = 5.4
        local zoffset = 4.7

        -- Small delay after cleanTable so bags finish absorbing any previous tiles
        Wait.frames(function()
            for _, item in ipairs(rekee_list) do
                local xcolumn = x_column_offset - item.xcolumn
                local zrow = y_row_offset - item.yrow
                local pos
                if math.floor(item.yrow % 2) == 0 then
                    pos = {xcolumn * xoffset, 0.87, zrow * zoffset}
                else
                    pos = {xcolumn * xoffset - xoffset * 0.5, 0.87, zrow * zoffset}
                end

                GetTile({
                    Number = item.tilename_0,
                    location = pos,
                    rotation = {0, item.rot_360, 0},
                })
            end
            broadcastToAll("Import from Rekee.net complete (" .. #rekee_list .. " tiles).", broadcast_tint)
        end, 5)
    end
end

-- Helper function called by external Stage Selector / Track objects on the table:
-- Usage: Global.call("loadRekeeTrack", { json = "...", color = player.color })
function loadRekeeTrack(params)
    local trackJson = type(params) == "table" and params.json or params
    local playerColor = type(params) == "table" and params.color or "White"
    input_rekee(nil, playerColor, trackJson, false)
end

-- function to handle input of tile number
function input_func(obj, color, input, stillEditing)
    if not stillEditing then
        if string.len(input) ~= 4 then
            broadcastToColor("Enter Tile Name like 205a", color, broadcast_tint)
        else
            Tile = {
                location = single_tile_spawn_pos,
                Number = input
            }
            GetTile(Tile)
        end
    end
end

function GetTile(Tile)
    local TileName = Tile.Number
    local TileNumber = TileName:sub(1, 3)
    local TileLocation = Tile.location

    local TileRotation = {0, 270, 0}
    local TileLock = false

    if Tile.rotation then
        TileRotation = Tile.rotation
        TileLock = true
    end

    local TileState = TileName:sub(-1) == "b" and 2 or 1

    local TileBag
    local TileFirstDigit = TileNumber:sub(1, 1)

    if TileFirstDigit == "2" then
        TileBag = Global.getVar('coreGame')
    else
        if TileFirstDigit == "3" then
            TileBag = Global.getVar('onehundretten')
            if TileNumber == "325" or TileNumber == "326" then
                TileBag = Global.getVar('theclimb')
            end
        elseif TileFirstDigit == "4" then
            TileBag = Global.getVar('rx')
            if TileNumber == "418" or TileNumber == "419" then
                TileBag = Global.getVar('theclimb')
            end
        elseif TileFirstDigit == "9" then
            TileBag = Global.getVar('copilot')
        end
    end

    if TileBag == nil then
        broadcastToAll("Bag not found for tile: " .. TileName, broadcast_tint)
        return
    end

    local foundInBag = false

    for _, containedObject in ipairs(TileBag.getObjects()) do
        local TileShortNumber = containedObject.name

        if TileShortNumber:sub(1, 3) == TileNumber then
            foundInBag = true
            local takenobject = TileBag.takeObject({
                index = containedObject.index,
                position = TileLocation,
                rotation = TileRotation,
                smooth = false,
            })

            if takenobject.getStateId() ~= TileState then
                Wait.condition(function()
                    local newobj = takenobject.setState(TileState)
                    if TileLock then
                        newobj.setLock(true)
                    end
                end, function()
                    return takenobject.resting
                end)
            elseif TileLock then
                takenobject.setLock(true)
            end

            break
        end
    end

    -- If tile wasn't in the bag (e.g., single-copy tile like 326 already taken as 326A and now needed as 326B), clone one on the table!
    if not foundInBag then
        for _, objOnTable in ipairs(getObjectsWithTag("Track Tile")) do
            if objOnTable.getName():sub(1, 3) == TileNumber then
                local cloned = objOnTable.clone({
                    position = TileLocation,
                    snap_to_grid = false
                })
                cloned.setPosition(TileLocation)
                cloned.setRotation(TileRotation)

                if cloned.getStateId() ~= TileState then
                    Wait.condition(function()
                        local newobj = cloned.setState(TileState)
                        if TileLock then
                            newobj.setLock(true)
                        end
                    end, function()
                        return cloned.resting
                    end)
                elseif TileLock then
                    cloned.setLock(true)
                end
                break
            end
        end
    end
end

---------- Hot Key and 'return' functions:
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
                value = "break"
            else
                value = "boost"
            end
            object.randomize()
            broadcastToAll(player_color .. " rolled 1 [individual] "..value.." dice.", broadcast_tint)
        end
    end
end

function KBS_roll_flat_out(player_color, object, pointerPosition, isKeyUp, overide)
    if isKeyUp == true or roll_flat_out == "released" then
        return 1
    end
    if object.type == "Dice" or object.type == "Tile" then
        flat_out_Dicelist = {}
        dicelist = getObjectsWithTag("Dice")
        breakdice = 0
        for x = 1, #dicelist do
            result = ray_scan(dicelist[x].getPosition(), {"TILE"})
            if result ~= nil and #result > 0 then
                dicelist[x].randomize()
                dicelist[x].randomize()
                table.insert(flat_out_Dicelist, dicelist[x])
                if string.find(dicelist[x].getGMNotes(), "13") or string.find(dicelist[x].getGMNotes(), "14") or string.find(dicelist[x].getGMNotes(), "15") then
                    breakdice=breakdice+1
                end
            end
        end
        breakdicetext=""
        if breakdice > 0 then
            breakdicetext = "(+ "..breakdice.." Break dice)"
        end
        if #flat_out_Dicelist > 0 then
            broadcastToAll(player_color .. " rolled " .. #flat_out_Dicelist - breakdice .. " [flat out] dice."..breakdicetext, broadcast_tint)
        end
    end
end

function KBS_return_obj(player_clicker_color, object, pointerPosition, isKeyUp)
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
            broadcastToColor("Additional Break dice not available.", pColor, broadcast_tint)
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

---------- Player Box scripts
function player_box_onload()
    box = getObjectsWithAllTags( {"Box"})
    for b = 1, #box do
        color = return_object_player_color(box[b])
        if color ~= nil then
            buttonparam={
                click_function = "box_update_time",
                function_owner = Global,
                label          = "Update\nTime",
                position       = {-2.1,0.2,0.65},
                rotation       = {0,270,0},
                scale          = {2,2,2},
                width          = 700,
                height         = 350,
                font_size      = 150,
                color          = color,
                font_color     = "White",
                tooltip        = "Click to calculate time based on cards in hand. (Details in the button description.)\nRight Click to clear.",
            }
            box[b].createButton(buttonparam)
            buttonparam.label= "-"
            buttonparam.position = {-2.1,0.2,-1.5}
            buttonparam.width = 400
            box[b].createButton(buttonparam)
        end
    end
end

function box_update_time(obj, player_clicker_color, alt_click)
    if alt_click and (player_clicker_color == return_object_player_color(obj) or player_clicker_color == "Black" )then
        broadcastToColor("Time Cleared.", player_clicker_color, broadcast_tint)
        obj.editButton({index = 1, label = "-", tooltip = ""})
    elseif player_clicker_color == return_object_player_color(obj) or player_clicker_color == "Black"  then
        color = return_object_player_color(obj)
        hand_object = Player[color].getHandObjects(1)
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
            broadcastToColor("Really? Negative time? Well 'ok' Dr. Who with your Tradis going backwards in time.", player_clicker_color, broadcast_tint)
        elseif (time+second_tokens) >= 0 then
            minutes = math.floor((time+second_tokens)/60)
            seconds = math.floor((time+second_tokens)%60)
            text = "Accrued time =".. minutes..":"..string.format("%02d",seconds).."\n(includes Seconds tokens: "..second_tokens..")"

            broadcastToColor("Time Set.\n"..text, player_clicker_color, broadcast_tint)
            obj.editButton({index = 1, label = minutes..":"..string.format("%02d",seconds), tooltip = text})
        end
    end
end

---------- Bag Scripts
function bag_tryObjectEnter(info_table)
    entering_object= info_table.entering_object
    bag=info_table.bag
    if entering_object.hasMatchingTag( bag) and entering_object.type ~= "Bag" then
        return true
    else
        return false
    end
end

---------- Utility functions:
function return_deck_object(deck)
    pos = gear_return_positions[deck].pos
    deck_obj = ray_scan({x=pos[1], y= pos[2], z=pos[3]}, {deck})[1]
    return deck_obj
end

function return_object_player_color(obj)
    colorlist = {"Purple", "Orange", "Green", "Blue", "Yellow", "Red"}
    for c=1, #colorlist do
        if obj.hasTag(colorlist[c]) then
            return colorlist[c]
        end
    end
    return nil
end

function dashboard_snapsetup(obj)
    statenew= obj.getStateId()
    if statenew >= 4 then
        snaplist = {}
        wearlist = {{0.05, 0.2, -0.38}, {0.38, 0.2, -0.38},  {0.7, 0.2, -0.38}}
        for x=1, #wearlist do
            point = { position = wearlist[x], rotation = {0,0,0}, rotation_snap = true,  tags = {"Wear Marker"} }
            table.insert(snaplist, point)
        end
        obj.setSnapPoints(snaplist)
    end
end

function ray_scan(pos, tag_list)
    scan_origin = {
        x = pos.x,
        y = 0,
        z = pos.z
    }
    scan_objects = Physics.cast({
        origin = scan_origin,
        direction = {0, 1, 0},
        type = 2,
        size = {0.1, 0.01, 0.1},
        orientation = {0, 0, 0},
        max_distance = 4,
        debug = scandebug,
    })
    list = {}
    for x = 1, #scan_objects do
        if scan_objects[x].hit_object.getGUID() == "c86088" then
        else
            scan_found = false
            for t = 1, #tag_list do
                if tag_list[t] == "TILE" and (scan_objects[x].hit_object.type == "Tile") and scan_found == false then
                    table.insert(list, scan_objects[x].hit_object)
                    scan_found = true
                elseif tag_list[t] == "CARD" and
                    (scan_objects[x].hit_object.type == "Card" or scan_objects[x].hit_object.type == "Deck") and scan_found == false then
                    table.insert(list, scan_objects[x].hit_object)
                    scan_found = true
                elseif scan_objects[x].hit_object.hasTag(tag_list[t]) and scan_found == false then
                    table.insert(list, scan_objects[x].hit_object)
                    scan_found = true
                end
            end
        end
    end
    return list
end

function nulfunc()
end

function sort_tileBags()
    bag_list = {coreGame , onehundretten  , theclimb , rx , copilot}
    for b =1, 5 do
        bag = bag_list[b]
        if bag ~= nil then
            unsorted ={}
            tiles = bag.getObjects()
            for t=1, #tiles do
                tile_name = tiles[t].name
                if unsorted[tile_name] == nil then unsorted[tile_name] = tiles[t].guid end
            end

            sortednames = {}
            for n in pairs(unsorted) do table.insert(sortednames, n) end
            table.sort(sortednames)

            pos = bag.getPosition()
            rot = {0,270,0}
            count = #bag.getObjects()
            for x= #bag.getObjects(), 1, -1 do
                tilename = sortednames[count + 1 - x]
                bag.takeObject({
                    position    = {pos.x, pos.y + 2 + x, pos.z},
                    rotation    = rot,
                    guid        = unsorted[tilename],
                    callback_function = function (spawnobj) sort_tileBags_callback(spawnobj) end,
                    smooth = false,
                })
            end
        end
    end
end

function sort_tileBags_callback(obj)
    if obj.getStateId() == 2 then
        newobj = obj.setState(1)
    end
end
-- Track building: Clean Table, single tile spawn, taking tiles out of bags.
-- Part of the Global script (loaded via require from src/global/main.lua).

function cleanTable(obj, player_clicker_color, alt_click)
    local bags, bag_list, bag, tile, dicelist, debrislist
    print ("Cleaning Table")
    dice_button_hide()
    dice_forget()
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

-- function to handle input of tile number
function input_func(obj, color, input, stillEditing)
    local Tile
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

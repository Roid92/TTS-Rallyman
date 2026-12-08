-- Gear (time) card decks: shuffle on load, Take buttons on the table surface.
-- Part of the Global script (loaded via require from src/global/main.lua).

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

function return_deck_object(deck)
    pos = gear_return_positions[deck].pos
    deck_obj = ray_scan({x=pos[1], y= pos[2], z=pos[3]}, {deck})[1]
    return deck_obj
end

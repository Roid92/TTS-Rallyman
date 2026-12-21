-- Gear (time) card decks: shuffle on load, Take buttons on the table surface.
-- Part of the Global script (loaded via require from src/global/main.lua).

function randomize_decks_onload()
    gear_take_locked = {}
    local tabletopsurface, deck_obj, bag
    tabletopsurface = getObjectFromGUID("c86088")
    for name, info in pairs(gear_return_positions) do
        deck_obj = return_deck_object(name)
        if deck_obj ~= nil then
            deck_obj.shuffle()
            tabletopsurface.createButton({
                click_function = 'deck_take_card' .. name,
                function_owner = Global,
                label          = "Take\n↓ "..name.." ↓",
                -- 0.0221 from the deck centre: TTS 2.0 draws buttons larger, at 0.019 the button reached
                -- over the top of the deck and the deck took the clicks (tests/button_layout_test.lua)
                position       = {-info.relpos[1],info.relpos[2]-0.3,info.relpos[3]-0.0221},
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

-- Take Gear is blocked for a colour while its cards are moving: until the new card is in hand 1
-- and the cards moved to hand 2 have left hand 1 (at most GEAR_TAKE_LOCK_TIMEOUT seconds).
-- Otherwise quick clicks see hand 1 half-updated and let several Gear cards in.
local GEAR_TAKE_LOCK_TIMEOUT = 3
gear_take_locked = {}

function gear_take_lock(color, new_card_guid, moved)
    gear_take_locked[color] = true
    local function release() gear_take_locked[color] = nil end
    Wait.condition(release, function()
        if not in_first_hand(color, getObjectFromGUID(new_card_guid)) then return false end
        for _, card in ipairs(moved or {}) do
            if in_first_hand(color, card) then return false end
        end
        return true
    end, GEAR_TAKE_LOCK_TIMEOUT, release)
end

function deck_take_card(obj, player_clicker_color, alt_click, deck)
    if player_clicker_color ~="Red" and player_clicker_color ~="Yellow" and player_clicker_color ~="Blue" and player_clicker_color ~="Green" and player_clicker_color ~="Orange" and player_clicker_color ~="Purple" then
        broadcastToColor(player_clicker_color.." can't draw Cards.", player_clicker_color, broadcast_tint)
        return 1
    end
    local hands = player_hands(player_clicker_color)
    if hands == nil then
        broadcastToColor(player_clicker_color.." has no hand to take Cards into.", player_clicker_color, broadcast_tint)
        return 1
    end
    local deck_obj = return_deck_object(deck)
    if deck_obj == nil then
        broadcastToColor("Deck not found.", player_clicker_color, broadcast_tint)
        return 1
    end
    if gear_take_locked[player_clicker_color] then
        broadcastToColor("Wait: your previous Gear card is still on its way.", player_clicker_color, broadcast_tint)
        return 1
    end
    local room, moved = hands_make_room_for_gear(player_clicker_color)
    if not room then return 1 end

    if deck_obj.type == "Deck" then
        -- deal() puts the card straight into hand 1 (at its right end). A card moved by position
        -- would fly across the table and could be caught by another player's hand on the way.
        -- deal() does not return the card: it is found by the GUID of the deck's top card, which
        -- leaves the deck at once, so a second quick click gets the next card.
        local top = (deck_obj.getObjects() or {})[1]
        deck_obj.deal(1, player_clicker_color, hands.first.index)
        if top == nil then return 1 end
        gear_take_lock(player_clicker_color, top.guid, moved)
        Wait.condition(
            function() deck_card_taken(getObjectFromGUID(top.guid), player_clicker_color, alt_click, deck) end,
            function() return getObjectFromGUID(top.guid) ~= nil end,
            3,
            function() broadcastToColor("The "..deck.." card did not arrive in your hand.", player_clicker_color, broadcast_tint) end
        )
    elseif deck_obj.type == "Card" then
        -- the last card of a deck is not a container and cannot deal: put it in hand 1 directly
        -- (setPosition is instant, nothing on the way)
        local p = hands.first.position
        deck_obj.setPosition({hand_right_edge_x(hands.first), p.y + 2, p.z})
        gear_take_lock(player_clicker_color, deck_obj.getGUID(), moved)
        deck_card_taken(deck_obj, player_clicker_color, alt_click, deck)
    end
end

-- Turns the taken card to the side asked for (right click = Loss of Control) and tells everyone.
function deck_card_taken(newcard, player_clicker_color, alt_click, deck)
    local rot = newcard.getRotation()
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
    local pos, deck_obj
    pos = gear_return_positions[deck].pos
    deck_obj = ray_scan({x=pos[1], y= pos[2], z=pos[3]}, {deck})[1]
    return deck_obj
end

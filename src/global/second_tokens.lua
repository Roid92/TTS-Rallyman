-- Second tokens: counting the seconds a Flat Out roll earns and giving tokens to a player.
-- Part of the Global script (loaded via require from src/global/main.lua).
-- Rules (core rulebook p.17): one Second per Gear, Coast or Leader die used in a Flat Out roll,
-- even if it rolled a sign and even after a Loss of Control. Brake dice give nothing.

-- Infinite bags on the table, largest token first. The tokens are stored turned 180 around Y,
-- so they are given an explicit rotation; flip_z keeps each token's own face (the 3s token is
-- stored with Z = 180).
local SECOND_TOKEN_BAGS = {
    {key = "five",  seconds = 5, guid = "50bf9b", flip_z = 0},
    {key = "three", seconds = 3, guid = "39ccc6", flip_z = 180},
    {key = "one",   seconds = 1, guid = "e331d0", flip_z = 0},
}

-- Dice GM Notes: Gear 1-6, Coast 7-9, Leader 10-12 earn a Second; Brake 13-15 and Boost 16 do not.
function seconds_count(dice)
    local n = 0
    for _, die in ipairs(dice) do
        local kind = tonumber(die.getGMNotes())
        if kind and kind >= 1 and kind <= 12 then n = n + 1 end
    end
    return n
end

-- Fewest tokens for n seconds: {five = a, three = b, one = c}.
function second_tokens_split(n)
    local split = {}
    for _, bag in ipairs(SECOND_TOKEN_BAGS) do
        split[bag.key] = math.floor(n / bag.seconds)
        n = n % bag.seconds
    end
    return split
end

-- Puts n seconds of tokens into the player's hand. Returns false if the player has no hand.
function second_tokens_give(color, n)
    local hand = Player[color] and Player[color].getHandTransform()
    if hand == nil then
        broadcastToColor("You have no hand to take Second tokens into.", color, broadcast_tint)
        return false
    end
    local split = second_tokens_split(n)
    local hp = hand.position
    local hand_y = hand.rotation and hand.rotation.y or 0
    local height = 0
    for _, bag_info in ipairs(SECOND_TOKEN_BAGS) do
        local bag = getObjectFromGUID(bag_info.guid)
        for _ = 1, split[bag_info.key] do
            if bag then
                height = height + 0.3
                bag.takeObject({
                    position = {hp.x, hp.y + height, hp.z},
                    rotation = {0, hand_y, bag_info.flip_z},
                    smooth = true,
                })
            end
        end
    end
    return true
end

-- Callback for dice_roll_group after a Flat Out roll: offers the roller a "Take N seconds" button.
function flat_out_seconds_on_rest(roller)
    return function(roll_id, dice, positions)
        if roll_id ~= DICE_ROLL_ID then return end            -- a newer roll has started
        if not settings_get("flat_out_seconds") then return end
        local n = seconds_count(dice)
        if n == 0 then return end
        dice_button_show({
            label = "Take " .. n .. " seconds",
            owner = roller,
            dice = dice,
            positions = positions,
            on_click = function(color)
                if second_tokens_give(color, n) then
                    broadcastToAll(color .. " took " .. n .. " seconds.", broadcast_tint)
                end
            end,
        })
    end
end

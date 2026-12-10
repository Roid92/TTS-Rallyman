-- Rolling dice with the game keys (i / o) while keeping them on their spots.
-- Part of the Global script (loaded via require from src/global/main.lua).
--
-- Dice are still rolled physically. When the "Return dice after roll" setting is ON, every die is
-- put back where it was once it comes to rest, showing the face it rolled.

local DICE_REST_TIMEOUT = 5 -- seconds; a die that has not come to rest by then is left where it is

DICE_ROLL_ID = 0 -- increases with every roll; lets callers ignore results of an older roll

local function dice_return_one(die, saved_position)
    if not settings_get("dice_return") then return end
    if die == nil or die.held_by_color then return end
    local face = die.getValue()
    die.setValue(face)
    die.setPositionSmooth(saved_position, false, true)
end

-- Rolls `dice` (randomize() `times` times each) and calls on_all_rest(roll_id, dice) once every
-- die has rested, timed out or been picked up. Returns the roll id.
function dice_roll_group(dice, times, on_all_rest)
    DICE_ROLL_ID = DICE_ROLL_ID + 1
    local roll_id = DICE_ROLL_ID
    local pending = #dice

    local function one_finished()
        pending = pending - 1
        if pending == 0 and on_all_rest then on_all_rest(roll_id, dice) end
    end

    if pending == 0 then
        if on_all_rest then on_all_rest(roll_id, dice) end
        return roll_id
    end

    for _, die in ipairs(dice) do
        local saved_position = die.getPosition()
        for _ = 1, times do die.randomize() end
        Wait.condition(
            function() dice_return_one(die, saved_position); one_finished() end,
            function() return die == nil or die.resting or die.held_by_color ~= nil end,
            DICE_REST_TIMEOUT,
            one_finished
        )
    end
    return roll_id
end

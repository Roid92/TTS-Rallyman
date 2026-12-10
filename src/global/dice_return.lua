-- Rolling dice with the game keys (i / o) while keeping them on their spots.
-- Part of the Global script (loaded via require from src/global/main.lua).
--
-- Dice are still rolled physically. When the "Return dice after roll" setting is ON, every die is
-- put back where it was once it comes to rest, showing the face it rolled.

local DICE_REST_TIMEOUT = 5 -- seconds; a die that has not come to rest by then is left where it is

DICE_ROLL_ID = 0 -- increases with every roll; lets callers ignore results of an older roll

-- Where each die goes back to: dice_home[guid] = {position = ..., roll_id = ...}.
-- A die rolled again before it settled keeps its first spot; the newest roll owns the return.
local dice_home = {}

-- Cancels the pending return of every die (Keypad placement, Clean Table) or of one die (y).
function dice_forget(die)
    if die == nil then dice_home = {} else dice_home[die.getGUID()] = nil end
end

-- Returns the die to its spot if this roll still owns it. Returns the position the die ends up at.
local function dice_return_one(die, roll_id)
    if die == nil then return nil end
    local home = dice_home[die.getGUID()]
    if home == nil or home.roll_id ~= roll_id then return die.getPosition() end
    dice_home[die.getGUID()] = nil
    if not settings_get("dice_return") or die.held_by_color then return die.getPosition() end
    local face = die.getValue()
    die.setValue(face)
    die.setPositionSmooth(home.position, false, true)
    return home.position
end

-- Rolls `dice` (randomize() `times` times each) and calls on_all_rest(roll_id, dice, positions)
-- once every die has rested, timed out or been picked up. positions[i] is where dice[i] ends up
-- (its spot if it is being returned). Returns the roll id.
function dice_roll_group(dice, times, on_all_rest)
    DICE_ROLL_ID = DICE_ROLL_ID + 1
    local roll_id = DICE_ROLL_ID
    local pending = #dice
    local positions = {}

    local function one_finished()
        pending = pending - 1
        if pending == 0 and on_all_rest then on_all_rest(roll_id, dice, positions) end
    end

    if pending == 0 then
        if on_all_rest then on_all_rest(roll_id, dice, positions) end
        return roll_id
    end

    for i, die in ipairs(dice) do
        local guid = die.getGUID()
        local home = dice_home[guid]
        dice_home[guid] = {position = home and home.position or die.getPosition(), roll_id = roll_id}
        for _ = 1, times do die.randomize() end
        Wait.condition(
            function() positions[i] = dice_return_one(die, roll_id); one_finished() end,
            function() return die == nil or die.resting or die.held_by_color ~= nil end,
            DICE_REST_TIMEOUT,
            function()
                local h = dice_home[guid]
                if h and h.roll_id == roll_id then dice_home[guid] = nil end
                positions[i] = die and die.getPosition()
                one_finished()
            end
        )
    end
    return roll_id
end

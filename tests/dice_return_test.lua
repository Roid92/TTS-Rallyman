-- target: Global.-1.lua

local function load_table()
    local t = mock_table_setup()
    onLoad("")
    CHAT = {}
    return t
end

-- A die that lands at `landing` showing `face` after `delay` seconds (never, if delay is nil).
local function die_at(pos, gm, landing, face, delay)
    return mock_object({
        type = "Dice", tags = {"Dice"}, gm_notes = tostring(gm or 1), position = pos, value = 1,
        on_randomize = function(o)
            o.position = vec(landing or {9, 1.2, 9})
            o.value = face or 4
            o.resting = false
            if delay then Wait.time(function() o.resting = true end, delay) end
        end,
    })
end

local function last_move(o)
    local list = calls(o, "setPositionSmooth")
    return list[#list] and list[#list][1]
end

test("die_returns_to_spot_with_rolled_face", function()
    load_table()
    local die = die_at({1, 1.2, 2}, 3, {4, 1.2, 7}, 5, 0.5)
    local done = 0
    dice_roll_group({die}, 1, function() done = done + 1 end)
    run_waits(1)
    local p = last_move(die)
    ok(p, "die moved back")
    eq(p.x, 1); eq(p.y, 1.2); eq(p.z, 2)
    eq(die.getValue(), 5, "rolled face kept")
    eq(#calls(die, "setValue"), 1)
    eq(calls(die, "setValue")[1][1], 5)
    eq(done, 1)
end)

test("setting_off_die_stays", function()
    load_table()
    settings_set({key = "dice_return", value = false})
    local die = die_at({1, 1.2, 2}, 3, {4, 1.2, 7}, 5, 0.5)
    local done = 0
    dice_roll_group({die}, 1, function() done = done + 1 end)
    run_waits(1)
    eq(last_move(die), nil, "not moved")
    eq(die.getPosition().x, 4)
    eq(done, 1)
end)

test("held_die_not_moved_group_finishes", function()
    load_table()
    local a = die_at({1, 1.2, 2}, 1, {4, 1.2, 7}, 2, 0.5)
    local b = die_at({3, 1.2, 2}, 2, {6, 1.2, 8}, 6, 0.5)
    local done, ids = 0, nil
    local id = dice_roll_group({a, b}, 1, function(roll_id) done = done + 1; ids = roll_id end)
    a.held_by_color = "Red"
    run_waits(1)
    eq(last_move(a), nil, "held die not moved")
    ok(last_move(b), "other die moved back")
    eq(done, 1)
    eq(ids, id)
end)

test("timeout_leaves_die", function()
    load_table()
    local die = die_at({1, 1.2, 2}, 3, {4, 1.2, 7}, 5, nil)
    local done = 0
    dice_roll_group({die}, 1, function() done = done + 1 end)
    run_waits(4)
    eq(done, 0, "still waiting before 5 s")
    run_waits(2)
    eq(last_move(die), nil)
    eq(done, 1)
end)

test("roll_ids_increase", function()
    load_table()
    local a = dice_roll_group({}, 1, nil)
    local b = dice_roll_group({}, 1, nil)
    eq(b, a + 1)
    eq(DICE_ROLL_ID, b)
end)

test("flat_out_rolls_twice_and_messages_unchanged", function()
    load_table()
    local tile = mock_object({type = "Tile", tags = {"Track Tile"}})
    MOCK_CAST = function() return {{hit_object = tile}} end
    local d1 = die_at({1, 1.2, 2}, 2, nil, 3, 0.5)
    local d2 = die_at({2, 1.2, 2}, 7, nil, 3, 0.5)
    local brake = die_at({3, 1.2, 2}, 13, nil, 3, 0.5)
    KBS_roll_flat_out("Red", d1, nil, false)
    eq(d1.randomize_count, 2); eq(d2.randomize_count, 2); eq(brake.randomize_count, 2)
    eq(last_chat().text, "Red rolled 2 [flat out] dice.(+ 1 Brake dice)")
    run_waits(1)
    eq(last_move(brake).x, 3, "dice returned after Flat Out")
end)

test("individual_roll_returns_die", function()
    load_table()
    local tile = mock_object({type = "Tile", tags = {"Track Tile"}})
    MOCK_CAST = function() return {{hit_object = tile}} end
    local die = die_at({5, 1.2, 1}, 4, {8, 1.2, 3}, 2, 0.5)
    KBS_roll_die("Red", die, nil, false)
    eq(die.randomize_count, 1)
    eq(last_chat().text, "Red rolled 1 [individual] 4 gear dice.")
    run_waits(1)
    eq(last_move(die).x, 5)
end)

test("second_roll_while_settling_returns_to_first_spot", function()
    load_table()
    local die = die_at({1, 1.2, 2}, 3, {4, 1.2, 7}, 5, 0.5)
    dice_roll_group({die}, 1, nil)
    run_waits(0.1)                       -- still rolling, now away from its spot
    dice_roll_group({die}, 1, nil)
    run_waits(1)
    local moves = calls(die, "setPositionSmooth")
    eq(#moves, 1, "returned once")
    eq(moves[1][1].x, 1); eq(moves[1][1].z, 2)
end)

test("keypad_while_settling_cancels_return", function()
    load_table()
    local die = die_at({1, 1.2, 2}, 3, {4, 1.2, 7}, 5, 0.5)
    dice_roll_group({die}, 1, nil)
    run_waits(0.1)
    onScriptingButtonDown(1, "Red")
    run_waits(1)
    for _, m in ipairs(calls(die, "setPositionSmooth")) do
        ok(not (m[1].x == 1 and m[1].z == 2), "not pulled back to the old spot")
    end
end)

test("return_key_while_settling_cancels_return", function()
    load_table()
    local die = die_at({1, 1.2, 2}, 3, {4, 1.2, 7}, 5, 0.5)
    dice_roll_group({die}, 1, nil)
    run_waits(0.1)
    return_die(die)
    run_waits(1)
    eq(#calls(die, "setPositionSmooth"), 0, "left where y put it")
end)

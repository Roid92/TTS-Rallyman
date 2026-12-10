-- target: Global.-1.lua

local T

local function load_table()
    T = mock_table_setup()
    T.tile = mock_object({type = "Tile", tags = {"Track Tile"}})
    onLoad("")
    CHAT = {}
    MOCK_CAST = function() return {{hit_object = T.tile}} end
end

local function die(pos, gm)
    return mock_object({
        type = "Dice", tags = {"Dice"}, gm_notes = tostring(gm), position = pos, value = 1,
        on_randomize = function(o)
            o.resting = false
            Wait.time(function() o.resting = true end, 0.3)
        end,
    })
end

local function seconds_buttons()
    local list = {}
    for _, b in ipairs(T.surface.getButtons() or {}) do
        if tostring(b.label):find("^Take ") then list[#list + 1] = b end
    end
    return list
end

local function flat_out(color, dice)
    KBS_roll_flat_out(color, dice[1], nil, false)
end

test("split_fewest_tokens", function()
    load_table()
    local s = second_tokens_split(7)
    eq(s.five, 1); eq(s.three, 0); eq(s.one, 2)
    s = second_tokens_split(9)
    eq(s.five, 1); eq(s.three, 1); eq(s.one, 1)
    s = second_tokens_split(3)
    eq(s.five, 0); eq(s.three, 1); eq(s.one, 0)
end)

test("count_excludes_brake_and_boost", function()
    load_table()
    local dice = {die({0, 1, 0}, 1), die({0, 1, 0}, 7), die({0, 1, 0}, 10), die({0, 1, 0}, 13), die({0, 1, 0}, 16)}
    eq(seconds_count(dice), 3)
end)

test("flat_out_shows_colored_button_above_top_die", function()
    load_table()
    local dice = {die({1, 1.2, 2}, 1), die({3, 1.2, 6}, 2)}
    flat_out("Red", dice)
    eq(#seconds_buttons(), 0, "no button before the dice rest")
    run_waits(1)
    local list = seconds_buttons()
    eq(#list, 1)
    eq(list[1].label, "Take 2 seconds")
    eq(list[1].color.name, "Red")
    ok(list[1].position.z > 6, "above the top die")
    eq(list[1].position.x, 3)
    ok(math.abs(list[1].position.y - (0.87 + 1.1)) < 1e-6, "1.1 above the table surface")
end)

test("only_roller_can_click", function()
    load_table()
    flat_out("Red", {die({1, 1.2, 2}, 1), die({3, 1.2, 6}, 8)})
    run_waits(1)
    dice_button_click(T.surface, "Blue", false)
    eq(last_chat().to, "Blue")
    eq(#seconds_buttons(), 1, "still there after a wrong click")
    dice_button_click(T.surface, "Red", false)
    eq(#calls(T.one, "takeObject"), 2)
    eq(#calls(T.five, "takeObject"), 0)
    eq(last_chat().text, "Red took 2 seconds.")
    eq(#seconds_buttons(), 0)
end)

test("tokens_go_to_roller_hand", function()
    load_table()
    flat_out("Green", {die({1, 1.2, 2}, 1), die({2, 1.2, 2}, 2), die({3, 1.2, 2}, 3), die({4, 1.2, 2}, 4), die({5, 1.2, 2}, 5), die({6, 1.2, 2}, 6)})
    run_waits(1)
    dice_button_click(T.surface, "Green", false)
    eq(#calls(T.five, "takeObject"), 1)
    eq(#calls(T.one, "takeObject"), 1)
    local hand = Player.Green.getHandTransform().position
    local p = calls(T.five, "takeObject")[1][1].position
    eq(vec(p).x, hand.x)
    eq(vec(p).z, hand.z)
end)

test("tokens_face_the_player_in_hand", function()
    -- tokens are stored in the bags turned 180 around Y; in hand they must face the player
    load_table()
    flat_out("Green", {die({1, 1.2, 2}, 1), die({2, 1.2, 2}, 2), die({3, 1.2, 2}, 3), die({4, 1.2, 2}, 4),
        die({5, 1.2, 2}, 5), die({6, 1.2, 2}, 6), die({7, 1.2, 2}, 7), die({8, 1.2, 2}, 8), die({9, 1.2, 2}, 9)})
    run_waits(1)
    dice_button_click(T.surface, "Green", false)
    local r5 = vec(calls(T.five, "takeObject")[1][1].rotation)
    local r3 = vec(calls(T.three, "takeObject")[1][1].rotation)
    local r1 = vec(calls(T.one, "takeObject")[1][1].rotation)
    eq(r5.y, 0); eq(r5.z, 0)
    eq(r3.y, 0); eq(r3.z, 180, "3-second token keeps its flip")
    eq(r1.y, 0); eq(r1.z, 0)
end)

test("button_hidden_when_die_returned_with_y", function()
    load_table()
    local dice = {die({1, 1.2, 2}, 1), die({3, 1.2, 6}, 2)}
    flat_out("Red", dice)
    run_waits(1)
    eq(#seconds_buttons(), 1)
    return_die(dice[1])
    eq(#seconds_buttons(), 0)
end)

test("button_hidden_on_dice_pickup_keypad_roll_clean", function()
    local triggers = {
        function(d) onObjectPickUp("Red", d) end,
        function() onScriptingButtonDown(1, "Red") end,
        function(d) KBS_roll_die("Red", d, nil, false) end,
        function() cleanTable() end,
    }
    for i, trigger in ipairs(triggers) do
        mock_reset()
        load_table()
        local d = die({1, 1.2, 2}, 1)
        flat_out("Red", {d})
        run_waits(1)
        eq(#seconds_buttons(), 1, "button shown (case " .. i .. ")")
        trigger(d)
        eq(#seconds_buttons(), 0, "button removed (case " .. i .. ")")
    end
end)

test("flat_out_stale_roll_shows_no_button", function()
    load_table()
    local d = die({1, 1.2, 2}, 1)
    flat_out("Red", {d})
    flat_out("Blue", {d})
    run_waits(1)
    local list = seconds_buttons()
    eq(#list, 1)
    eq(list[1].color.name, "Blue")
end)

test("seconds_setting_off_after_roll_no_button", function()
    load_table()
    flat_out("Red", {die({1, 1.2, 2}, 1)})
    settings_set({key = "flat_out_seconds", value = false})
    run_waits(1)
    eq(#seconds_buttons(), 0)
end)

test("seconds_give_without_hand_messages_player", function()
    load_table()
    MOCK_NO_HAND.Black = true
    flat_out("Black", {die({1, 1.2, 2}, 1)})
    run_waits(1)
    dice_button_click(T.surface, "Black", false)
    eq(#calls(T.one, "takeObject"), 0)
    eq(last_chat().to, "Black")
end)

test("zero_seconds_no_button", function()
    load_table()
    flat_out("Red", {die({1, 1.2, 2}, 13), die({2, 1.2, 2}, 16)})
    run_waits(1)
    eq(#seconds_buttons(), 0)
end)

test("button_above_returned_dice_not_landing_spot", function()
    load_table()
    local far = mock_object({
        type = "Dice", tags = {"Dice"}, gm_notes = "1", position = {1, 1.2, 2}, value = 1,
        on_randomize = function(o)
            o.position = vec({1, 1.2, 20}); o.resting = false
            Wait.time(function() o.resting = true end, 0.3)
        end,
    })
    far.setPositionSmooth = function() end -- in TTS the slide home takes a while
    flat_out("Red", {far, die({3, 1.2, 6}, 2)})
    run_waits(1)
    local list = seconds_buttons()
    eq(#list, 1)
    eq(list[1].position.x, 3, "above the die that is top-most after return")
    ok(list[1].position.z > 6 and list[1].position.z < 10, "near the returned dice")
end)

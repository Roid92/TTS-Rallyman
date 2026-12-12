-- target: Global.-1.lua
-- Update Time lives on the table (next to each player box), any player may use it, and the shown
-- times are saved with the game.

local T

local function setup(state)
    mock_reset()
    T = mock_table_setup()
    T.red_box = mock_object({name = "Red box", tags = {"Box", "Red"}, position = {-40.2, 0.9, -27.5}})
    T.blue_box = mock_object({name = "Blue box", tags = {"Box", "Blue"}, position = {-9.3, 0.9, -27.5}})
    MOCK_CAST = function() return {} end
    onLoad(state or "")
    CHAT = {}
end

local function button(click_function)
    for _, b in ipairs(T.surface.getButtons() or {}) do
        if b.click_function == click_function then return b end
    end
end

local function red_hand_29_seconds()
    MOCK_HANDS.Red = {
        mock_object({type = "Card", tags = {"Gear3"}, is_face_down = true}),
        mock_object({type = "Generic", name = "1 second"}),
    }
end

test("update_time_buttons_on_table", function()
    setup()
    ok(button("box_update_time_Red"), "update button on the table")
    ok(button("box_time_display_Red"), "display button on the table")
    ok(button("box_update_time_Blue"), "one per box")
    eq(button("box_time_display_Red").label, "-")
    eq(#calls(T.red_box, "createButton"), 0, "nothing on the box")
end)

test("any_player_updates_any_colour", function()
    setup()
    red_hand_29_seconds()
    box_update_time_Red(T.surface, "Blue", false)
    eq(button("box_time_display_Red").label, "0:29")
    eq(last_chat().text, "Blue updated Red's time: 0:29")
    eq(last_chat().to, nil, "to all players")
end)

test("right_click_clears", function()
    setup()
    red_hand_29_seconds()
    box_update_time_Red(T.surface, "Blue", false)
    box_update_time_Red(T.surface, "Green", true)
    eq(button("box_time_display_Red").label, "-")
    eq(last_chat().text, "Green cleared Red's time.")
end)

test("times_survive_save_load", function()
    setup()
    settings_set({key = "dice_return", value = false})
    red_hand_29_seconds()
    box_update_time_Red(T.surface, "Blue", false)
    local state = onSave()
    setup(state)
    eq(button("box_time_display_Red").label, "0:29")
    eq(button("box_time_display_Blue").label, "-")
    eq(settings_get("dice_return"), false, "settings still restored")
end)

test("load_old_and_bad_state", function()
    setup('{"settings":{"dice_return":false}}')
    eq(settings_get("dice_return"), false)
    eq(button("box_time_display_Red").label, "-")
    setup('{"times":5}')
    eq(button("box_time_display_Red").label, "-")
    setup('{"times":{"Red":{"label":7}}}')
    eq(button("box_time_display_Red").label, "-")
    setup("garbage")
    eq(button("box_time_display_Red").label, "-")
end)

test("negative_time_message_to_all", function()
    setup()
    MOCK_HANDS.Red = {mock_object({type = "Generic", name = "5 seconds"})}
    box_update_time_Red(T.surface, "Blue", false)
    eq(last_chat().text, "Blue updated Red's time: negative? Well OK, Doctor Who, with your TARDIS going backwards in time.")
    eq(last_chat().to, nil, "to all players")
    eq(button("box_time_display_Red").label, "-0:05", "negative time on the display")
    eq(last_chat().color, "White")
end)

test("update_time_fixed_positions_without_boxes", function()
    -- the buttons have fixed places on the table, one pair per colour, boxes or not
    mock_reset()
    T = mock_table_setup()
    MOCK_CAST = function() return {} end
    onLoad("")
    for _, color in ipairs({"Red", "Yellow", "Blue", "Green", "Orange", "Purple"}) do
        ok(button("box_update_time_" .. color), color .. " update button")
        ok(button("box_time_display_" .. color), color .. " display")
    end
    local u, d = button("box_update_time_Red").position, button("box_time_display_Red").position
    -- world (-40.86, 1.1, -25.35) and (-38.71, 1.1, -25.35): where they were on the Red box
    eq(u.x, 40.86); eq(u.y, 1.1); eq(u.z, -25.35)
    eq(d.x, 38.71); eq(d.z, -25.35)
end)

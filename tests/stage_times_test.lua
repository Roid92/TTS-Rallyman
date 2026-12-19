-- target: Global.-1.lua
-- Stage times panel: ranked times of all colours and a copy field for the championship sheet.

local function times(t)
    local r = {}
    for color, label in pairs(t) do r[color] = {label = label, tooltip = ""} end
    return r
end

local function colors_of(ranking)
    local r = {}
    for i, row in ipairs(ranking) do r[i] = row.color end
    return table.concat(r, ",")
end

test("label_seconds", function()
    eq(time_label_seconds("2:31"), 151)
    eq(time_label_seconds("-0:05"), -5)
    eq(time_label_seconds("0:00"), 0)
    eq(time_label_seconds("62:05"), 3725)
    eq(time_label_seconds("-"), nil)
    eq(time_label_seconds("abc"), nil)
    eq(time_label_seconds(nil), nil)
end)

test("ranking_order_and_gaps", function()
    local r = stage_times_ranking(times({Red = "2:45", Blue = "2:31", Green = "3:02"}))
    eq(colors_of(r), "Blue,Red,Green")
    eq(r[1].gap, nil)
    eq(r[2].gap, "(+0:14)")
    eq(r[3].gap, "(+0:17)")
    eq(r[1].leader, nil)
    eq(r[2].leader, "[+0:14]")
    eq(r[3].leader, "[+0:31]", "gap to the leader")
    eq(r[1].label, "2:31")
    eq(r[2].label, "2:45")
end)

test("ranking_ties_keep_colour_order", function()
    local r = stage_times_ranking(times({Yellow = "2:31", Red = "2:31"}))
    eq(colors_of(r), "Red,Yellow")
    eq(r[2].gap, "(+0:00)")
end)

test("ranking_negative_first", function()
    local r = stage_times_ranking(times({Green = "-0:05", Red = "2:31"}))
    eq(colors_of(r), "Green,Red")
    eq(r[2].gap, "(+2:36)")
end)

test("bad_label_is_no_time", function()
    local t = times({Red = "abc", Blue = "-"})
    eq(#stage_times_ranking(t), 0)
    eq(stage_times_copy_text(t), "\n\n\n\n\n")
end)

test("copy_text_fixed_order", function()
    eq(stage_times_copy_text(times({Red = "2:45", Blue = "2:31", Green = "3:02"})),
        "0:02:45\n\n0:02:31\n0:03:02\n\n")
end)

test("copy_text_negative_and_hours", function()
    eq(stage_times_copy_text(times({Red = "-0:05", Yellow = "62:05"})), "-0:00:05\n1:02:05\n\n\n\n")
end)

test("copy_text_all_empty", function()
    eq(stage_times_copy_text({}), "\n\n\n\n\n")
end)

---------------------------------------------------------------- screen panel

local T

local function setup(state)
    mock_reset()
    T = mock_table_setup()
    MOCK_CAST = function() return {} end
    onLoad(state or "")
    run_waits(0.1)
    CHAT = {}
end

local function row_active(i) return tostring(UI.getAttribute("stage_times_row_" .. i, "active")) end

test("panel_follows_displays", function()
    setup()
    MOCK_HANDS.Red = {
        mock_object({type = "Card", tags = {"Gear3"}, is_face_down = true}),
        mock_object({type = "Generic", name = "1 second"}),
    }
    box_update_time_Red(T.surface, "Blue", false)
    eq(UI.getValue("stage_times_place_1"), "1")
    eq(UI.getValue("stage_times_color_1"), "Red")
    eq(UI.getValue("stage_times_time_1"), "0:29")
    eq(UI.getAttribute("stage_times_color_1", "color"), "#DA1A18", "colour name in the player colour")
    eq(UI.getValue("stage_times_gap_1"), "")
    eq(UI.getValue("stage_times_leader_1"), "")
    eq(row_active(1), "true")
    eq(row_active(2), "false")
    eq(UI.getAttribute("stage_times_copy", "text"), "0:00:29\n\n\n\n\n")

    player_time_set("Blue", 151, 0)   -- the Auto time path
    eq(UI.getValue("stage_times_color_1"), "Red")
    eq(UI.getValue("stage_times_color_2"), "Blue")
    eq(UI.getValue("stage_times_gap_2"), "(+2:02)")
    eq(UI.getValue("stage_times_leader_2"), "[+2:02]")
    eq(UI.getValue("stage_times_place_2"), "2")
    eq(row_active(2), "true")

    box_update_time_Red(T.surface, "Green", true)  -- right click clears
    eq(UI.getValue("stage_times_color_1"), "Blue")
    eq(row_active(2), "false")
    eq(UI.getAttribute("stage_times_copy", "text"), "\n\n0:02:31\n\n\n")
end)

test("panel_filled_after_load", function()
    setup('{"times":{"Blue":{"label":"2:31"}}}')
    eq(UI.getValue("stage_times_color_1"), "Blue")
    eq(UI.getValue("stage_times_time_1"), "2:31")
    eq(row_active(1), "true")
    eq(UI.getAttribute("stage_times_copy", "text"), "\n\n0:02:31\n\n\n")
end)

test("panel_closed_after_load", function()
    setup()
    eq(tostring(UI.getAttribute("stage_times_panel", "active")), "false")
end)

test("refresh_waits_for_ui_loading", function()
    mock_reset()
    T = mock_table_setup()
    MOCK_CAST = function() return {} end
    UI.loading = true
    onLoad('{"times":{"Blue":{"label":"2:31"}}}')
    run_waits(0.5)
    eq(UI.getValue("stage_times_color_1"), nil, "nothing written while the XML loads")
    UI.loading = false
    run_waits(0.1)
    eq(UI.getValue("stage_times_color_1"), "Blue")
    eq(UI.getAttribute("stage_times_copy", "text"), "\n\n0:02:31\n\n\n")
end)

local function sit(steam_id, color)
    for _, p in ipairs(MOCK_PLAYERS) do
        if p.steam_id == steam_id then p.color = color; return p end
    end
    local p = {steam_id = steam_id, color = color}
    MOCK_PLAYERS[#MOCK_PLAYERS + 1] = p
    return p
end

local function panel_active() return tostring(UI.getAttribute("stage_times_panel", "active")) end
local function panel_visibility() return UI.getAttribute("stage_times_panel", "visibility") end

test("toggle_per_player", function()
    setup()
    local anna, ben = sit("1", "Red"), sit("2", "Blue")
    stage_times_toggle(anna)
    eq(panel_active(), "true")
    eq(panel_visibility(), "Red")
    stage_times_toggle(ben)
    eq(panel_visibility(), "Red|Blue")
    stage_times_toggle(anna)
    eq(panel_visibility(), "Blue")
    stage_times_toggle(ben)
    eq(panel_active(), "false")
end)

test("panel_follows_player_to_new_colour", function()
    setup()
    local anna = sit("1", "Green")
    stage_times_toggle(anna)
    eq(panel_visibility(), "Green")
    sit("1", "Orange")
    onPlayerChangeColor("Orange")
    run_waits(0.1)
    eq(panel_active(), "true")
    eq(panel_visibility(), "Orange", "open for the player, not for Green")
    sit("2", "Green")                 -- someone else sits at Green: no panel for them
    onPlayerChangeColor("Green")
    run_waits(0.1)
    eq(panel_visibility(), "Orange")
    stage_times_toggle(anna)          -- closing from the new colour
    eq(panel_active(), "false")
end)

test("panel_closed_for_player_who_left", function()
    setup()
    local anna, ben = sit("1", "Red"), sit("2", "Blue")
    stage_times_toggle(anna)
    stage_times_toggle(ben)
    table.remove(MOCK_PLAYERS, 1)      -- Anna leaves
    onPlayerDisconnect(anna)
    run_waits(0.1)
    eq(panel_visibility(), "Blue")
    sit("3", "Red")                   -- a newcomer at Red does not get Anna's panel
    onPlayerChangeColor("Red")
    run_waits(0.1)
    eq(panel_visibility(), "Blue")
end)

test("spectator_moving_to_seat_keeps_panel", function()
    setup()
    local anna = sit("1", "Grey")
    stage_times_toggle(anna)
    eq(panel_visibility(), "Grey")
    sit("1", "Yellow")
    onPlayerChangeColor("Yellow")
    run_waits(0.1)
    eq(panel_visibility(), "Yellow")
end)

---------------------------------------------------------------- copy window

local function copy_active() return tostring(UI.getAttribute("stage_times_copy_panel", "active")) end
local function copy_visibility() return UI.getAttribute("stage_times_copy_panel", "visibility") end

test("copy_window_hidden_until_asked", function()
    setup()
    eq(copy_active(), "false", "closed after load")
    local anna = sit("1", "Red")
    stage_times_toggle(anna)
    eq(copy_active(), "false", "opening the times panel does not open the copy window")
    stage_times_copy_toggle(anna)
    eq(copy_active(), "true")
    eq(copy_visibility(), "Red")
    stage_times_copy_toggle(anna)
    eq(copy_active(), "false")
end)

test("copy_window_per_player", function()
    setup()
    local anna, ben = sit("1", "Red"), sit("2", "Blue")
    stage_times_toggle(anna)
    stage_times_toggle(ben)
    stage_times_copy_toggle(ben)
    eq(copy_visibility(), "Blue")
    eq(panel_visibility(), "Red|Blue")
end)

test("closing_times_panel_closes_copy_window", function()
    setup()
    local anna = sit("1", "Red")
    stage_times_toggle(anna)
    stage_times_copy_toggle(anna)
    stage_times_toggle(anna)
    eq(copy_active(), "false")
    stage_times_toggle(anna)
    eq(copy_active(), "false", "reopening the panel does not bring the copy window back")
end)

test("copy_window_needs_times_panel", function()
    setup()
    stage_times_copy_toggle(sit("1", "Red"))
    eq(copy_active(), "false")
end)

test("copy_window_follows_player_and_closes_on_leave", function()
    setup()
    local anna = sit("1", "Green")
    stage_times_toggle(anna)
    stage_times_copy_toggle(anna)
    sit("1", "Orange")
    onPlayerChangeColor("Orange")
    run_waits(0.1)
    eq(copy_visibility(), "Orange")
    table.remove(MOCK_PLAYERS, 1)
    onPlayerDisconnect(anna)
    run_waits(0.1)
    eq(copy_active(), "false")
end)

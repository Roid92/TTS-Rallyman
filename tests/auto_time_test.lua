-- target: Global.-1.lua
-- The time display of each colour follows its two hands by itself (setting "Auto time update").

local T

local function setup(state)
    mock_reset()
    T = mock_table_setup()
    MOCK_CAST = function() return {} end
    onLoad(state or "")
    auto_time_tick()          -- first check after load: silent
    CHAT = {}
end

local function display(color)
    for _, b in ipairs(T.surface.getButtons() or {}) do
        if b.click_function == "box_time_display_" .. color then return b.label end
    end
end

local function gear(tag, face_down)
    return mock_object({type = "Card", tags = {tag}, is_face_down = face_down})
end

test("setting_default_on", function()
    setup()
    eq(settings_get("auto_time"), true)
end)

test("auto_update_after_card_taken", function()
    setup()
    MOCK_HANDS.Red = {gear("Gear3", true)}
    auto_time_tick()
    eq(display("Red"), "0:30")
    eq(last_chat().text, "Red's time updated automatically: 0:30")
    eq(last_chat().to, nil, "to all players")
    local n = #CHAT
    auto_time_tick()
    eq(#CHAT, n, "nothing changed, nothing said")
end)

test("same_time_no_message", function()
    setup()
    MOCK_HANDS.Red = {gear("Gear3", true)}
    auto_time_tick()
    local n = #CHAT
    MOCK_HANDS.Red = {gear("Gear3", true), mock_object({type = "Tile", name = "SISU"})}
    auto_time_tick()
    eq(#CHAT, n, "hand changed but time is the same")
    eq(display("Red"), "0:30")
end)

test("flip_in_hand_updates", function()
    setup()
    local card = gear("Gear3", true)
    MOCK_HANDS.Red = {card}
    auto_time_tick()
    card.is_face_down = false          -- flipped to the Loss of Control side: 60 s
    auto_time_tick()
    eq(display("Red"), "1:00")
    eq(last_chat().text, "Red's time updated automatically: 1:00")
end)

test("both_hands_counted", function()
    setup()
    MOCK_SECOND_HAND.Blue = true
    MOCK_HANDS.Blue = {gear("Gear1", true)}
    MOCK_HANDS2.Blue = {gear("Gear6", true)}
    auto_time_tick()
    eq(display("Blue"), "1:00")
end)

test("first_check_after_load_is_silent", function()
    mock_reset()
    T = mock_table_setup()
    MOCK_CAST = function() return {} end
    MOCK_HANDS.Red = {gear("Gear3", true)}
    MOCK_HANDS.Blue = {gear("Gear1", true)}
    onLoad("")
    CHAT = {}
    auto_time_tick()
    eq(#CHAT, 0, "no burst of messages after load")
    eq(display("Red"), "0:30", "display corrected silently")
    eq(display("Blue"), "0:50")
end)

test("setting_off_then_on", function()
    setup()
    settings_set({key = "auto_time", value = false})
    CHAT = {}
    MOCK_HANDS.Red = {gear("Gear3", true)}
    auto_time_tick()
    eq(display("Red"), "-", "no automatic change while OFF")
    eq(#CHAT, 0)
    settings_set({key = "auto_time", value = true})
    CHAT = {}
    auto_time_tick()
    eq(display("Red"), "0:30", "caught up once back ON")
    eq(last_chat().text, "Red's time updated automatically: 0:30")
end)

test("negative_time_auto_message", function()
    setup()
    MOCK_HANDS.Red = {mock_object({type = "Generic", name = "5 seconds"})}
    auto_time_tick()
    eq(last_chat().text, "Red's time updated automatically: negative? Well OK, Doctor Who, with your TARDIS going backwards in time.")
    eq(display("Red"), "-")
    local n = #CHAT
    auto_time_tick()
    eq(#CHAT, n, "said once")
end)

test("button_still_works_with_auto_on", function()
    setup()
    MOCK_HANDS.Red = {gear("Gear3", true)}
    box_update_time_Red(T.surface, "Blue", false)
    eq(last_chat().text, "Blue updated Red's time: 0:30")
    local n = #CHAT
    auto_time_tick()
    eq(#CHAT, n, "auto does not repeat what the button just showed")
end)

test("timer_runs_every_second", function()
    setup()
    MOCK_HANDS.Red = {gear("Gear3", true)}
    run_waits(1.1)
    eq(display("Red"), "0:30")
end)

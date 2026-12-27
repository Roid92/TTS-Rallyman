-- target: Global.-1.lua
-- The Wear Marker of soft tires follows the number of Gear cards in both hands.

local m12, m34, m56

local function marker(guid, z)
    return mock_object({guid = guid, name = "Wear Marker", tags = {"Wear Marker", "Red"}, type = "Tile",
        position = {-42.8385, 0.87, z}, rotation = {0, 180, 0}})
end

local function setup(state)
    mock_reset()
    mock_table_setup()
    MOCK_SECOND_HAND.Red = true
    m12, m34, m56 = marker("70c775", -26.7798), marker("899f3c", -27.6141), marker("525903", -28.4484)
    onLoad(state or "")
end

local function dashboard(name, x, z)
    local d = mock_object({name = name .. "\r", tags = {"Dashboard", "Red"}, type = "Tile",
        position = {x or -39.7, 0.87, z or -32}, rotation = {0, 180, 0}})
    -- turned by 180 degrees, scale 2.3, like on the table
    d.positionToWorld = function(p)
        local o = d.position
        return vec(o.x - 2.3 * p[1], o.y + p[2], o.z - 2.3 * p[3])
    end
    return d
end

local function gears(n)
    local list = {}
    for i = 1, n do list[i] = mock_object({type = "Card", tags = {"Gear" .. ((i - 1) % 6 + 1)}}) end
    return list
end

local function settle() soft_tires_tick(); soft_tires_tick() end

-- n finished turns: the last card in hand 1, the others in hand 2
local function turns(n)
    MOCK_HANDS.Red = gears(math.min(n, 1))
    MOCK_HANDS2.Red = gears(math.max(n - 1, 0))
    settle()
end

local function near(a, b) return math.abs(a - b) < 0.01 end

local function is_home(m, z) return near(m.position.x, -42.8385) and near(m.position.z, z) and m.rotation.z == 0 end

local function in_slot(m, d, x)
    return near(m.position.x, d.position.x - 2.3 * x) and near(m.position.z, d.position.z + 2.3 * 0.38)
end

local function wear_messages()
    local list = {}
    for _, c in ipairs(CHAT) do
        if c.text:find("soft tires", 1, true) then list[#list + 1] = c.text end
    end
    return list
end

test("soft_tires_marker_per_turn", function()
    setup()
    local d = dashboard("R6-Soft-Gravel")
    local expected = {m12, m12, m34, m34, m56, m56}
    for wear = 1, 8 do
        turns(wear - 1)
        for i, m in ipairs({m12, m34, m56}) do
            if m == expected[wear] then
                ok(in_slot(m, d, 0.38), "T" .. wear .. " on the outline")
                eq(m.rotation.z, wear % 2 == 0 and 180 or 0, "side of T" .. wear)
                eq(m.rotation.y, 180)
            else
                ok(is_home(m, ({-26.7798, -27.6141, -28.4484})[i]), "marker " .. i .. " at home on T" .. wear)
            end
        end
    end
end)

test("soft_tires_outline_per_card", function()
    local slots = {["R4-Soft-Gravel"] = 0.05, ["R4-Soft-Asphalt"] = 0.05,
        ["R5-Soft-Gravel"] = 0.38, ["R5-Soft-Asphalt"] = 0.7, ["R6-Soft-Gravel"] = 0.38, ["R6-Soft-Asphalt"] = 0.7,
        ["GT4-R-Soft-Gravel"] = 0.7, ["GT5-R-Soft-Asphalt"] = 0.7, ["GT6-R-Soft-Gravel"] = 0.7}
    for name, x in pairs(slots) do
        setup()
        local d = dashboard(name)
        settle()
        ok(in_slot(m12, d, x), name)
    end
end)

test("soft_tires_chat_only_when_limit_changes", function()
    setup()
    dashboard("R6-Soft-Gravel")
    for n = 0, 8 do turns(n) end
    local list = wear_messages()
    eq(#list, 2)
    eq(list[1], "Red's soft tires: Loss of Control limit is now 3 (T5)")
    eq(list[2], "Red's soft tires: Loss of Control limit is now 2 (worn out)")
    turns(0)
    eq(wear_messages()[3], "Red's soft tires: Loss of Control limit is now 4 (T1)")
    ok(is_home(m56, -28.4484), "T5/T6 back home")
end)

test("soft_tires_silent_after_load", function()
    setup()
    dashboard("R6-Soft-Gravel")
    turns(5)
    eq(#wear_messages(), 0)
end)

test("soft_tires_used_spare_tire_is_a_turn", function()
    setup()
    MOCK_HANDS.Red = {mock_object({type = "Card", tags = {"Spare Tire Card", "Red"}, is_face_down = false})}
    eq(soft_tires_wear("Red"), 1, "spare not used")
    MOCK_HANDS.Red[1].is_face_down = true
    MOCK_HANDS2.Red = gears(2)
    eq(soft_tires_wear("Red"), 4)
end)

test("soft_tires_normal_tires_send_marker_home", function()
    setup()
    local d = dashboard("R6-Soft-Gravel")
    turns(1)
    d.destruct()
    dashboard("R6-Gravel")
    settle()
    ok(is_home(m12, -26.7798), "home, front side up")
    eq(#wear_messages(), 0)
end)

test("soft_tires_waits_for_two_equal_checks_and_dragging", function()
    setup()
    local d = dashboard("R6-Soft-Gravel")
    soft_tires_tick()
    ok(is_home(m12, -26.7798), "one check is not enough")
    MOCK_HOLDING.Red = {d}
    settle()
    ok(is_home(m12, -26.7798), "not while dragging")
    MOCK_HOLDING.Red = {}
    settle()
    ok(in_slot(m12, d, 0.38))
end)

test("soft_tires_moves_only_when_needed_and_follows_dashboard", function()
    setup()
    local d = dashboard("R6-Soft-Gravel")
    settle(); settle()
    eq(#calls(m12, "setPosition"), 1)
    eq(#calls(m34, "setPosition"), 0)
    d.position = vec(-38, 0.87, -33)
    settle()
    ok(in_slot(m12, d, 0.38), "follows the card")
end)

test("soft_tires_held_or_missing_marker", function()
    setup()
    dashboard("R6-Soft-Gravel")
    m12.held_by_color = "Blue"
    m34.destruct()
    settle()
    eq(#calls(m12, "setPosition"), 0)
    turns(2)   -- T3 does not exist: no error
end)

test("soft_tires_setting_off", function()
    setup()
    settings_set({key = "soft_tires", value = false})
    dashboard("R6-Soft-Gravel")
    settle()
    eq(#calls(m12, "setPosition"), 0)
end)

test("soft_tires_runs_by_itself", function()
    setup()
    local d = dashboard("R6-Soft-Gravel")
    run_waits(3)
    ok(in_slot(m12, d, 0.38))
end)

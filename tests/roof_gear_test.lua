-- target: Global.-1.lua
-- The gear in a player's hand 1 is shown on the roof of that colour's painted cars.

local tile, under

local function setup(state)
    mock_reset()
    mock_table_setup()
    tile = mock_object({type = "Tile", tags = {"Track Tile"}})
    under = tile                   -- what a car stands on (nil = the bare table)
    MOCK_CAST = function() return under and {{hit_object = under}} or {} end
    onLoad(state or "")
end

local function gear(n) return mock_object({type = "Card", tags = {"Gear" .. n}}) end
local function spare(used) return mock_object({type = "Card", tags = {"Spare Tire Card", "Red"}, is_face_down = used}) end

local function car(color, decals, mesh)
    local c = mock_object({name = "Renault 5 Turbo", tags = {color, "Painted Car"}})
    c.decals = decals or {}
    c.sets = 0
    c.getCustomObject = function() return {mesh = mesh or "https://x/abc/renault_5_turbo.obj"} end
    c.getDecals = function() return c.decals end
    c.setDecals = function(list) c.decals = list; c.sets = c.sets + 1 end
    return c
end

local function roof(c)
    local found
    for _, d in ipairs(c.decals) do
        if d.name:match("^Roof gear ") then
            ok(found == nil, "one roof decal")
            found = d.url:match("/(%d)%.png$")
        end
    end
    return found
end

local function check(hand, expected, msg)
    MOCK_HANDS.Red = hand
    local c = car("Red")
    roof_gear_tick()
    eq(roof(c), expected, msg)
end

test("roof_gear_rules", function()
    setup()
    check({}, "0", "empty hand")
    check({spare(false)}, "0", "no gear, spare not used")
    check({spare(false), gear(4)}, "4", "gear card")
    check({gear(6)}, "6", "gear card without a spare")
    check({gear(5), spare(true)}, "0", "used spare wins")
    check({spare(true)}, "0", "used spare alone")
end)

test("roof_gear_every_gear", function()
    setup()
    for n = 1, 6 do check({gear(n)}, tostring(n)) end
end)

test("roof_gear_two_cards_keep_last", function()
    setup()
    local c = car("Red")
    MOCK_HANDS.Red = {gear(3)}
    roof_gear_tick()
    MOCK_HANDS.Red = {gear(3), gear(5)}
    roof_gear_tick()
    eq(roof(c), "3")
    MOCK_HANDS.Red = {gear(5)}
    roof_gear_tick()
    eq(roof(c), "5")
end)

test("roof_gear_second_hand_ignored", function()
    setup()
    MOCK_SECOND_HAND.Red = true
    MOCK_HANDS.Red = {gear(2)}
    MOCK_HANDS2.Red = {gear(6), spare(true)}
    local c = car("Red")
    roof_gear_tick()
    eq(roof(c), "2")
end)

test("roof_gear_own_colour_painted_cars_only", function()
    setup()
    MOCK_HANDS.Red = {gear(2)}
    MOCK_HANDS.Blue = {gear(5)}
    local red, red2, blue, other = car("Red"), car("Red"), car("Blue"), car("Red", nil, "https://x/alfa.obj")
    local plain = mock_object({name = "Renault 5 Turbo", tags = {"Red"}})
    roof_gear_tick()
    eq(roof(red), "2")
    eq(roof(red2), "2")
    eq(roof(blue), "5")
    eq(other.sets, 0, "a model without a roof panel")
    eq(#calls(plain, "setDecals"), 0, "unpainted car")
end)

test("roof_gear_waits_while_dragging", function()
    setup()
    MOCK_HANDS.Red = {gear(3)}
    local c = car("Red")
    roof_gear_tick()
    MOCK_HOLDING.Red = {c}
    MOCK_HANDS.Red = {gear(4)}
    roof_gear_tick()
    eq(roof(c), "3")
    MOCK_HOLDING.Red = nil
    roof_gear_tick()
    eq(roof(c), "4")
end)

test("roof_gear_sets_only_on_change_and_keeps_other_decals", function()
    setup()
    MOCK_HANDS.Red = {gear(3)}
    local c = car("Red", {{name = "mine", url = "u"}, {name = "Roof gear 6", url = "old/6.png"}})
    roof_gear_tick()
    roof_gear_tick()
    eq(c.sets, 1)
    eq(#c.decals, 2)
    eq(c.decals[1].name, "mine")
    eq(roof(c), "3")
end)

test("roof_gear_car_back_from_garage", function()
    setup()
    MOCK_HANDS.Red = {gear(3)}
    local c = car("Red")
    roof_gear_tick()
    c.destruct()
    local again = car("Red", {{name = "Roof gear 1", url = "old/1.png"}})
    again.guid = c.guid
    roof_gear_tick()
    eq(roof(again), "3")
end)

test("roof_gear_only_on_track_tiles", function()
    setup()
    MOCK_HANDS.Red = {gear(3)}
    local c = car("Red", {{name = "Roof gear 1", url = "old/1.png"}})
    under = nil
    roof_gear_tick()
    eq(roof(c), nil, "on the table")
    under = mock_object({type = "Tile", name = "R6-Gravel"})
    roof_gear_tick()
    eq(roof(c), nil, "on a dashboard, not a track tile")
    under = tile
    roof_gear_tick()
    eq(roof(c), "3", "on the track")
    under = nil
    c.held_by_color = "Red"
    roof_gear_tick()
    eq(roof(c), "3", "in a player's hand: left as it is")
    c.held_by_color = nil
    roof_gear_tick()
    eq(roof(c), nil, "put down off the track")
end)

test("roof_gear_setting", function()
    setup()
    eq(settings_get("roof_gear"), true)
    MOCK_HANDS.Red = {gear(3)}
    local c = car("Red", {{name = "mine", url = "u"}})
    roof_gear_tick()
    settings_set({key = "roof_gear", value = false})
    roof_gear_tick()
    eq(roof(c), nil)
    eq(#c.decals, 1, "other decals stay")
    settings_set({key = "roof_gear", value = true})
    roof_gear_tick()
    eq(roof(c), "3")
end)

test("roof_gear_runs_by_itself", function()
    setup()
    MOCK_HANDS.Red = {gear(3)}
    local c = car("Red")
    run_waits(1.1)
    eq(roof(c), "3")
end)

test("roof_gear_panel_per_model", function()
    setup()
    MOCK_HANDS.Red = {gear(3)}
    local renault = car("Red")
    local lancia = car("Red", nil, "https://x/abc/lancia_abarth_037.obj")
    local other = car("Red", nil, "https://x/abc/mini_mk2.obj")
    roof_gear_tick()
    eq(roof(renault), "3", "Renault")
    eq(roof(lancia), "3", "Lancia")
    eq(#other.decals, 0, "a car without a roof panel is left alone")
    ok(lancia.decals[1].position[2] < renault.decals[1].position[2], "the Lancia's roof is lower")
    ok(lancia.decals[1].scale[1] < renault.decals[1].scale[1], "and its panel smaller")
end)

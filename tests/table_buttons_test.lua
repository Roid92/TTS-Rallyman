-- target: Global.-1.lua
-- Buttons on the table surface are created once on load and never removed or re-created during
-- play: a client joining later must see the same button list (index order) as the host.

local T

local function load_table()
    T = mock_table_setup()
    T.tile = mock_object({type = "Tile", tags = {"Track Tile"}})
    T.tile_bag_tile = nil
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

local function click_functions()
    local list = {}
    for _, b in ipairs(T.surface.getButtons() or {}) do list[#list + 1] = b.click_function end
    return table.concat(list, ",")
end

local function button(click_function)
    for _, b in ipairs(T.surface.getButtons() or {}) do
        if b.click_function == click_function then return b end
    end
end

test("surface_buttons_never_change", function()
    -- empty table on load: the rate reminder is shown
    T = mock_table_setup()
    mock_object({name = "Red box", tags = {"Box", "Red"}, position = {-40.2, 0.9, -27.5}})
    MOCK_CAST = function() return {} end
    onLoad("")
    local snapshot = click_functions()
    ok(snapshot:find("box_update_time_Red", 1, true), "Update Time is a table button")
    local created = #calls(T.surface, "createButton")

    T.tile = mock_object({type = "Tile", tags = {"Track Tile"}})
    MOCK_CAST = function() return {{hit_object = T.tile}} end
    onObjectSpawned(T.tile)
    local dice = {die({1, 1.2, 2}, 1), die({3, 1.2, 6}, 2)}
    KBS_roll_flat_out("Red", dice[1], nil, false)
    run_waits(1)
    dice_button_click(T.surface, "Blue", false)
    dice_button_click(T.surface, "Red", false)
    KBS_roll_flat_out("Red", dice[1], nil, false)
    run_waits(1)
    box_update_time_Red(T.surface, "Blue", false)
    box_update_time_Red(T.surface, "Blue", true)
    onObjectPickUp("Red", dice[1])
    KBS_roll_flat_out("Blue", dice[1], nil, false)
    run_waits(1)
    cleanTable()

    eq(#calls(T.surface, "removeButton"), 0, "no removeButton")
    eq(#calls(T.surface, "clearButtons"), 0, "no clearButtons")
    eq(#calls(T.surface, "createButton"), created, "no createButton after load")
    eq(click_functions(), snapshot, "same buttons in the same order")
end)

test("hidden_button_is_empty", function()
    load_table()
    onLoad("")
    local b = button("dice_button_click")
    ok(b, "dice button exists from load")
    eq(b.label, ""); eq(b.width, 0); eq(b.height, 0)
end)

test("reminder_hidden_not_removed", function()
    T = mock_table_setup()
    MOCK_CAST = function() return {} end
    onLoad("")
    local b = button("rate_reminder_click")
    ok(b, "reminder exists")
    ok(b.label ~= "", "visible on an empty table")
    onObjectSpawned(mock_object({type = "Tile", tags = {"Track Tile"}}))
    b = button("rate_reminder_click")
    ok(b, "still exists")
    eq(b.label, "")
end)

test("reminder_hidden_from_load_when_track_on_table", function()
    load_table()
    onLoad("")
    local b = button("rate_reminder_click")
    ok(b, "exists even with a track on the table")
    eq(b.label, "")
end)

test("surface_button_x_is_mirrored", function()
    -- TTS object buttons mirror the local X axis: a button at world point W needs local position
    -- {-L.x, L.y, L.z} where L = surface.positionToLocal(W) (see the gear deck Take buttons).
    -- The mock's positionToLocal is the identity.
    load_table()
    local p = table_button_position({5, 1.97, 2})
    eq(p.x, -5); eq(p.y, 1.97); eq(p.z, 2)
end)

-- target: Global.-1.lua
-- Button sizes on the table surface in TTS 2.0.
--
-- TTS 2.0 draws script buttons larger than 14.x. Measured on screenshots (v20.0.x): a button of
-- width W with button scale s takes about W * s * BUTTON_K units of the object it sits on
-- (the same for height). The buttons must not overlap each other or the Gear decks, or the
-- deck takes the click (Take Gear worked only with the camera close).

local BUTTON_K = 0.0021
local SURFACE_SCALE = 96.93        -- the table surface (c86088) is scaled 96.93 in X and Z
local CARD_HALF_LENGTH = 1.5       -- Gear cards at scale 1 are about 2.0 x 3.0 world units
local MIN_GAP = 0.15               -- world units between a button and its neighbour

local T

local function setup()
    mock_reset()
    T = mock_table_setup()
    -- every Gear deck is found under its Take button
    MOCK_CAST = function() return {{hit_object = mock_object({type = "Deck", tags = {"Gear1", "Gear2", "Gear3", "Gear4", "Gear5", "Gear6"}})}} end
    onLoad("")
end

local function button(click_function)
    for _, b in ipairs(T.surface.getButtons() or {}) do
        if b.click_function == click_function then return b end
    end
end

local function scale_of(b) return b.scale.x or b.scale[1] end
local function pos(b) return {x = b.position.x or b.position[1], z = b.position.z or b.position[3]} end

test("update_time_and_display_do_not_touch", function()
    setup()
    for _, color in ipairs({"Red", "Yellow", "Blue", "Green", "Orange", "Purple"}) do
        local u, d = button("box_update_time_" .. color), button("box_time_display_" .. color)
        -- the mock's positionToLocal returns world coordinates, so these positions are world ones
        local half_widths = (u.width * scale_of(u) + d.width * scale_of(d)) * BUTTON_K * SURFACE_SCALE / 2
        local gap = math.abs(pos(d).x - pos(u).x) - half_widths
        ok(gap >= MIN_GAP, color .. ": gap " .. gap)
    end
end)

test("take_gear_buttons_clear_of_decks", function()
    setup()
    for name, info in pairs(gear_return_positions) do
        local b = button("deck_take_card" .. name)
        ok(b, name .. " Take button")
        local half_height = b.height * scale_of(b) * BUTTON_K / 2
        local edge = (math.abs(info.relpos[3] - pos(b).z) - half_height) * SURFACE_SCALE
        ok(edge >= CARD_HALF_LENGTH + MIN_GAP, name .. ": button edge " .. edge .. " from the deck centre")
    end
end)

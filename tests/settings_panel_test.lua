-- target: Settings.3a22c8.lua

local store, set_calls

local function setup(extra_rows, block)
    store = {
        {key = "dice_return", label = "Return dice after roll", value = true},
        {key = "flat_out_seconds", label = "Flat Out seconds button", value = true},
        {key = "auto_time", label = "Auto time update", value = true},
    }
    for i = 1, extra_rows or 0 do
        store[#store + 1] = {key = "extra" .. i, label = "Extra " .. i, value = false}
    end
    set_calls = {}
    Global = {call = function(name, params)
        if name == "settings_list" then return store end
        if name == "settings_set" then
            set_calls[#set_calls + 1] = params
            for _, s in ipairs(store) do if s.key == params.key then s.value = params.value end end
            return true
        end
    end}
    self = mock_object(block or {guid = "3a22c8", name = "Settings",
        position = {-44.095, 1.018, 33.9975}, scale = {8.0, 0.293, 5.0762}})
    onLoad()
    run_waits(1) -- the panel waits a few frames so Global has loaded its settings
end

-- Each setting is a switch: a coloured track button (id = setting_<key>, rounded like every TTS
-- XML button) with a white knob button on the right when ON, on the left when OFF. No caption.
local function switch_xml(id)
    return self.ui_xml:match('<Panel id="' .. id .. '_switch".-</Panel>')
end

local function toggle_is_on(id)
    local knob = switch_xml(id):match('<Button id="' .. id .. '_knob"[^>]*rectAlignment="(%a+)"')
    return knob == "MiddleRight" and "true" or "false"
end

test("panel_builds_row_per_setting", function()
    setup()
    ok(self.ui_xml:find('id="setting_dice_return"', 1, true), "dice_return row")
    ok(self.ui_xml:find('id="setting_flat_out_seconds"', 1, true), "flat_out_seconds row")
    ok(self.ui_xml:find("Return dice after roll", 1, true), "label shown")
    ok(switch_xml("setting_dice_return"):find('<Button id="setting_dice_return" onClick="settings_panel_toggle"', 1, true), "track is a clickable button")
    ok(not self.ui_xml:find("<Toggle", 1, true), "no checkbox")
    eq(toggle_is_on("setting_dice_return"), "true")
    ok(not switch_xml("setting_dice_return"):find("<Text", 1, true), "no caption on the switch")
    ok(switch_xml("setting_dice_return"):find('scale="3 3"', 1, true), "drawn small and scaled up for rounder corners")
end)

test("panel_toggle_calls_global_and_redraws", function()
    setup()
    settings_panel_toggle({color = "Blue"}, "-1", "setting_dice_return")
    eq(#set_calls, 1)
    eq(set_calls[1].key, "dice_return")
    eq(set_calls[1].value, false)
    eq(set_calls[1].color, "Blue")
    eq(toggle_is_on("setting_dice_return"), "false")
    eq(toggle_is_on("setting_flat_out_seconds"), "true")
end)

test("panel_ignores_unknown_id", function()
    setup()
    settings_panel_toggle({color = "Blue"}, "True", "setting_nope")
    eq(#set_calls, 0)
end)

-- The block is a copy of the Super Swapper block (Z scale 5.857 holds a 260-high panel). The
-- block's Z scale grows with the panel height and the panel's Y scale shrinks by the same factor,
-- so the UI fits the block exactly; the block's top edge stays where it is.
local function panel_scale_y() return tonumber(self.ui_xml:match('<Panel scale="[%d.]+,([%d.]+)"')) end

test("block_fits_three_settings", function()
    setup()
    -- the save already has the right size: nothing is changed
    eq(#calls(self, "setScale"), 0)
    ok(math.abs(panel_scale_y() - 0.357 * 260 / 440) < 1e-3, "panel Y scale")
end)

test("block_grows_with_settings_top_edge_kept", function()
    setup(1)   -- 4 settings: panel height 550
    local s = self.getScale()
    ok(math.abs(s.z - 5.857 * 550 / 260 * 8 / 15.621) < 1e-3, "block Z scale (width 8, like the WRC block)")
    eq(s.x, 8.0)
    local top_before = 33.9975 + 5.0762 / 2
    ok(math.abs(self.getPosition().z + s.z / 2 - top_before) < 1e-3, "top edge kept")
    ok(math.abs(panel_scale_y() - 0.357 * 260 / 550) < 1e-3, "panel Y scale")
end)

test("depth_follows_block_width", function()
    -- a block of any width keeps the panel undistorted: depth scales with width
    setup(0, {guid = "3a22c8", name = "Settings", position = {0, 1, 30}, scale = {15.621, 0.293, 5.857}})
    ok(math.abs(self.getScale().z - 5.857 * 440 / 260) < 1e-3, "full-width block (Super Swapper size)")
end)

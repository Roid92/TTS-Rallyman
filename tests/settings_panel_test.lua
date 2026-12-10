-- target: Settings.3a22c8.lua

local store, set_calls

local function setup()
    store = {
        {key = "dice_return", label = "Return dice after roll", value = true},
        {key = "flat_out_seconds", label = "Flat Out seconds button", value = true},
    }
    set_calls = {}
    Global = {call = function(name, params)
        if name == "settings_list" then return store end
        if name == "settings_set" then
            set_calls[#set_calls + 1] = params
            for _, s in ipairs(store) do if s.key == params.key then s.value = params.value end end
            return true
        end
    end}
    self = mock_object({guid = "3a22c8", name = "Settings"})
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

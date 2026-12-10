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

-- Each setting is a switch: a coloured track (id = setting_<key>) with the caption ON/OFF and a
-- white knob on the right when ON, on the left when OFF.
local function switch_xml(id)
    return self.ui_xml:match('<Panel id="' .. id .. '".-</Panel>%s*</Panel>')
end

local function toggle_text(id)
    return switch_xml(id):match("<Text[^>]*>([^<]*)</Text>")
end

local function toggle_is_on(id)
    local knob = switch_xml(id):match('<Panel id="' .. id .. '_knob"[^>]*rectAlignment="(%a+)"')
    return knob == "MiddleRight" and "true" or "false"
end

test("panel_builds_row_per_setting", function()
    setup()
    ok(self.ui_xml:find('id="setting_dice_return"', 1, true), "dice_return row")
    ok(self.ui_xml:find('id="setting_flat_out_seconds"', 1, true), "flat_out_seconds row")
    ok(self.ui_xml:find("Return dice after roll", 1, true), "label shown")
    ok(switch_xml("setting_dice_return"):find('onClick="settings_panel_toggle"', 1, true), "switch is clickable")
    ok(not self.ui_xml:find("<Toggle", 1, true), "no checkbox")
    eq(toggle_text("setting_dice_return"), "ON")
    eq(toggle_is_on("setting_dice_return"), "true")
end)

test("panel_toggle_calls_global_and_redraws", function()
    setup()
    settings_panel_toggle({color = "Blue"}, "-1", "setting_dice_return")
    eq(#set_calls, 1)
    eq(set_calls[1].key, "dice_return")
    eq(set_calls[1].value, false)
    eq(set_calls[1].color, "Blue")
    eq(toggle_text("setting_dice_return"), "OFF")
    eq(toggle_is_on("setting_dice_return"), "false")
    eq(toggle_text("setting_flat_out_seconds"), "ON")
end)

test("panel_ignores_unknown_id", function()
    setup()
    settings_panel_toggle({color = "Blue"}, "True", "setting_nope")
    eq(#set_calls, 0)
end)

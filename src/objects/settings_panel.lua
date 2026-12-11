-- Settings panel object ("Settings", GUID 3a22c8): ON/OFF switches for optional mod features.
-- The settings themselves live in the Global script (src/global/settings.lua); this object
-- only draws one row per setting and forwards clicks to Global.

local ON_COLOR = "#31b32b"
local OFF_COLOR = "#606060"
local ROW_HEIGHT = 110
local TITLE_HEIGHT = 110

local function xml_escape(text)
    return (tostring(text):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"):gsub('"', "&quot;"))
end

local function toggle_id(key) return "setting_" .. key end

-- A switch: coloured track with a white knob (right = ON, left = OFF). Both are XML Buttons so
-- they get the rounded corners of TTS buttons. The corner size of a TTS button is fixed, so the
-- switch is drawn SWITCH_SCALE times smaller and scaled up: the corners grow with it.
-- The track takes the click; the knob, drawn on top, ignores the mouse.
local SWITCH_SCALE = 3
local SWITCH_WIDTH, SWITCH_HEIGHT, KNOB_SIZE, KNOB_GAP = 96, 51, 42, 4.5 -- size on the panel

local function switch_xml(setting)
    local id = toggle_id(setting.key)
    local on = setting.value
    local k = SWITCH_SCALE
    return string.format([[
        <Panel id="%s_switch" preferredWidth="%d" preferredHeight="%d" color="#00000000" raycastTarget="false">
            <Panel width="%g" height="%g" scale="%d %d" color="#00000000" raycastTarget="false">
                <Button id="%s" onClick="settings_panel_toggle" width="%g" height="%g" color="%s"></Button>
                <Button id="%s_knob" rectAlignment="%s" width="%g" height="%g" offsetXY="%g 0" color="#FFFFFF" raycastTarget="false"></Button>
            </Panel>
        </Panel>]], id, SWITCH_WIDTH, SWITCH_HEIGHT,
        SWITCH_WIDTH / k, SWITCH_HEIGHT / k, k, k,
        id, SWITCH_WIDTH / k, SWITCH_HEIGHT / k, on and ON_COLOR or OFF_COLOR,
        id, on and "MiddleRight" or "MiddleLeft", KNOB_SIZE / k, KNOB_SIZE / k, (on and -KNOB_GAP or KNOB_GAP) / k)
end

local function row_xml(setting)
    return string.format([[
    <HorizontalLayout minHeight="%d" spacing="12" padding="24,24,12,12" color="#404040" childAlignment="MiddleLeft" childForceExpandWidth="false" childForceExpandHeight="false">
        <Text flexibleWidth="1" fontSize="36" color="#FFFFFF" alignment="MiddleLeft">%s</Text>
%s
    </HorizontalLayout>
]], ROW_HEIGHT - 10, xml_escape(setting.label), switch_xml(setting))
end

-- The block is a copy of the Super Swapper block: X/Z scale 15.621 x 5.857 holds a panel 660 x 260
-- with panel scale 0.144 x 0.357. The UI scales with the block, so:
--   - a narrower block (the save uses width 8, like the WRC block) gets a proportionally smaller
--     depth, so the whole panel shrinks evenly instead of being squeezed sideways;
--   - a taller panel (more settings) makes the block deeper and the panel's Y scale smaller by the
--     same factor, so the UI still fits the block exactly.
-- The block's top edge (far side) stays put.
local BASE_PANEL_HEIGHT, BASE_BLOCK_SCALE_X, BASE_BLOCK_SCALE_Z, BASE_PANEL_SCALE_Y = 260, 15.621, 5.857, 0.357

local function fit_block(panel_height)
    local k = panel_height / BASE_PANEL_HEIGHT
    local scale = self.getScale()
    local new_z = BASE_BLOCK_SCALE_Z * k * scale.x / BASE_BLOCK_SCALE_X
    if math.abs(scale.z - new_z) > 0.001 then
        local pos = self.getPosition()
        self.setScale({scale.x, scale.y, new_z})
        self.setPosition({pos.x, pos.y, pos.z + scale.z / 2 - new_z / 2})
    end
    return BASE_PANEL_SCALE_Y / k
end

local function build_ui()
    local settings = Global.call("settings_list") or {}
    local rows = {}
    for _, setting in ipairs(settings) do rows[#rows + 1] = row_xml(setting) end
    local height = TITLE_HEIGHT + ROW_HEIGHT * #settings
    local panel_scale_y = fit_block(height)
    self.UI.setXml(string.format([[
<Panel scale="0.144,%.4f" width="660" height="%d" position="0,0,-51" color="#000000">
<VerticalLayout childForceExpandHeight="false" spacing="10">
    <Text minHeight="%d" fontSize="56" color="#FFFFFF">Settings</Text>
%s</VerticalLayout>
</Panel>]], panel_scale_y, height, TITLE_HEIGHT, table.concat(rows)))
end

-- Redraws the panel so every switch shows the current state (caption ON/OFF and its colour).
function settings_panel_refresh()
    build_ui()
end

-- XML onClick handler of a switch: id is "setting_<key>"; a click flips the setting.
function settings_panel_toggle(player, value, id)
    local key = tostring(id or ""):match("^setting_(.+)$")
    if key == nil then return end
    for _, setting in ipairs(Global.call("settings_list") or {}) do
        if setting.key == key then
            Global.call("settings_set", {key = key, value = not setting.value, color = player.color})
            settings_panel_refresh()
            return
        end
    end
end

function onLoad()
    -- Wait a few frames so the Global script has restored saved settings first.
    Wait.frames(build_ui, 10)
end

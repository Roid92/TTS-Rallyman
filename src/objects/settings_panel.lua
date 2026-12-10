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

-- A switch: coloured track with the caption ON/OFF on one side and a white knob on the other
-- (knob right = ON, left = OFF). The whole track is clickable; its children ignore the mouse.
local function switch_xml(setting)
    local id = toggle_id(setting.key)
    local on = setting.value
    return string.format([[
        <Panel id="%s" onClick="settings_panel_toggle" preferredWidth="170" preferredHeight="64" color="%s">
            <Text rectAlignment="%s" width="110" height="64" fontSize="34" fontStyle="Bold" color="#FFFFFF" raycastTarget="false">%s</Text>
            <Panel id="%s_knob" rectAlignment="%s" width="54" height="54" offsetXY="%d 0" color="#FFFFFF" raycastTarget="false"></Panel>
        </Panel>]], id, on and ON_COLOR or OFF_COLOR,
        on and "MiddleLeft" or "MiddleRight", on and "ON" or "OFF",
        id, on and "MiddleRight" or "MiddleLeft", on and -5 or 5)
end

local function row_xml(setting)
    return string.format([[
    <HorizontalLayout minHeight="%d" spacing="12" padding="24,24,12,12" color="#404040" childAlignment="MiddleLeft" childForceExpandWidth="false" childForceExpandHeight="false">
        <Text flexibleWidth="1" fontSize="36" color="#FFFFFF" alignment="MiddleLeft">%s</Text>
%s
    </HorizontalLayout>
]], ROW_HEIGHT - 10, xml_escape(setting.label), switch_xml(setting))
end

local function build_ui()
    local settings = Global.call("settings_list") or {}
    local rows = {}
    for _, setting in ipairs(settings) do rows[#rows + 1] = row_xml(setting) end
    self.UI.setXml(string.format([[
<Panel scale="0.144,0.357" width="660" height="%d" position="0,0,-51" color="#000000">
<VerticalLayout childForceExpandHeight="false" spacing="10">
    <Text minHeight="%d" fontSize="56" color="#FFFFFF">Settings</Text>
%s</VerticalLayout>
</Panel>]], TITLE_HEIGHT + ROW_HEIGHT * #settings, TITLE_HEIGHT, table.concat(rows)))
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

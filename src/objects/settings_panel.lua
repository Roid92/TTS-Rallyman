-- Settings panel object ("Settings", GUID 3a22c8): ON/OFF toggles for optional mod features.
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

local function row_xml(setting)
    return string.format([[
    <HorizontalLayout minHeight="%d" spacing="12" padding="24,24,12,12" color="#404040" childForceExpandWidth="false">
        <Text flexibleWidth="1" fontSize="36" color="#FFFFFF" alignment="MiddleLeft">%s</Text>
        <Toggle id="%s" isOn="%s" onValueChanged="settings_panel_toggle" minWidth="170" toggleWidth="50" toggleHeight="50" fontSize="36" fontStyle="Bold" textColor="%s">%s</Toggle>
    </HorizontalLayout>
]], ROW_HEIGHT - 10, xml_escape(setting.label), toggle_id(setting.key), tostring(setting.value),
        setting.value and ON_COLOR or OFF_COLOR, setting.value and "ON" or "OFF")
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

-- Redraws the panel so every toggle shows the current state (caption ON/OFF and its colour).
function settings_panel_refresh()
    build_ui()
end

-- XML onValueChanged handler of a Toggle: value is "True"/"False", id is "setting_<key>".
function settings_panel_toggle(player, value, id)
    local key = tostring(id or ""):match("^setting_(.+)$")
    if key == nil then return end
    for _, setting in ipairs(Global.call("settings_list") or {}) do
        if setting.key == key then
            local new_value = not setting.value
            if value == "True" or value == true then new_value = true end
            if value == "False" or value == false then new_value = false end
            Global.call("settings_set", {key = key, value = new_value, color = player.color})
            settings_panel_refresh()
            return
        end
    end
end

function onLoad()
    -- Wait a few frames so the Global script has restored saved settings first.
    Wait.frames(build_ui, 10)
end

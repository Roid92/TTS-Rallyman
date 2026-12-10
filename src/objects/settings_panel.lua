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

local function button_id(key) return "setting_" .. key end

local function row_xml(setting)
    return string.format([[
    <HorizontalLayout minHeight="%d" spacing="12" padding="24,24,12,12" color="#404040" childForceExpandWidth="false">
        <Text flexibleWidth="1" fontSize="36" color="#FFFFFF" alignment="MiddleLeft">%s</Text>
        <Button id="%s" onClick="settings_panel_toggle" minWidth="150" fontSize="36" fontStyle="Bold" textColor="#FFFFFF" color="%s">%s</Button>
    </HorizontalLayout>
]], ROW_HEIGHT - 10, xml_escape(setting.label), button_id(setting.key),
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

function settings_panel_refresh()
    for _, setting in ipairs(Global.call("settings_list") or {}) do
        local id = button_id(setting.key)
        self.UI.setAttribute(id, "text", setting.value and "ON" or "OFF")
        self.UI.setAttribute(id, "color", setting.value and ON_COLOR or OFF_COLOR)
    end
end

-- XML onClick handler: id is "setting_<key>".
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

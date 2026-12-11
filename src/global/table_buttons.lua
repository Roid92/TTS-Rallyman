-- Buttons on the table surface that appear and disappear during play.
-- Part of the Global script (loaded via require from src/global/main.lua).
--
-- Multiplayer rule: the button list of the table surface must never change during play.
-- A click from a client reaches the host as "object + button index"; removing a button shifts
-- the indexes of all later buttons, and if a client's list gets out of step with the host's, the
-- client's clicks hit the wrong button or none (seen in game: Take Gear and other buttons stopped
-- working for a joined player, stuck "Take N seconds" buttons, buttons in odd places).
-- So these buttons are created once on load and afterwards only edited: hidden = empty label and
-- zero size, shown = label and size back. Never call removeButton/clearButtons on the surface.
--
-- A button is identified by its click_function, which must be unique on the surface.

TABLE_SURFACE_GUID = "c86088"

local HIDDEN = {label = "", tooltip = "", width = 0, height = 0}

local function surface()
    return getObjectFromGUID(TABLE_SURFACE_GUID)
end

-- Index of the surface button with this click_function, or nil.
function table_button_find(click_function)
    local s = surface()
    if s == nil then return nil end
    for _, button in ipairs(s.getButtons() or {}) do
        if button.click_function == click_function then return button.index end
    end
    return nil
end

-- Button position on the surface for a world point. TTS object buttons mirror the local X axis
-- relative to positionToLocal: the gear deck Take buttons use -relpos.x for the same reason.
function table_button_position(world)
    local p = getObjectFromGUID(TABLE_SURFACE_GUID).positionToLocal(world)
    return {x = -p.x, y = p.y, z = p.z}
end

-- Creates a surface button (only from onLoad code). params.hidden = true creates it hidden.
function table_button_add(params)
    local s = surface()
    if s == nil or table_button_find(params.click_function) ~= nil then return end
    local button = {}
    for k, v in pairs(params) do if k ~= "hidden" then button[k] = v end end
    if params.hidden then
        for k, v in pairs(HIDDEN) do button[k] = v end
    end
    s.createButton(button)
end

-- Edits the button (label, position, color, size, ...) to show it.
function table_button_show(click_function, params)
    local index = table_button_find(click_function)
    if index == nil then return end
    local edit = {index = index}
    for k, v in pairs(params) do edit[k] = v end
    surface().editButton(edit)
end

function table_button_hide(click_function)
    table_button_show(click_function, HIDDEN)
end

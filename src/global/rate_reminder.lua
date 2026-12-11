-- "Please rate the mod" reminder in the middle of the empty table.
-- Part of the Global script (loaded via require from src/global/main.lua).
--
-- The text is a label-only button (width/height 0) on the table surface object, created on load
-- (see table_buttons.lua: table buttons are never removed during play). It is shown on load if
-- no track tile is on the table, and hidden as soon as the first track tile (tag "Track Tile")
-- appears: taken out of a bag or spawned/cloned. It comes back on the next load if the table is
-- empty again.

local RATE_REMINDER = {
    click_function = "rate_reminder_click",
    label = "Enjoying this mod?\nPlease rate it on the Steam Workshop!",
    -- World position of the text centre. Tweak these if it does not sit inside the frame.
    world_position = {x = 0, y = 0.9, z = 2},
    rotation = {0, 0, 180},      -- same orientation as the gear deck "Take" buttons on this surface
    scale = {0.03, 0.03, 0.03},
    font_size = 300,
    font_color = {1, 1, 1, 0.85},
    tooltip = "This message disappears once a track tile is placed.",
}

local rate_reminder_visible = false

function rate_reminder_click() end

function rate_reminder_onload()
    local surface = getObjectFromGUID(TABLE_SURFACE_GUID)
    if surface == nil then return end
    rate_reminder_visible = #getObjectsWithTag("Track Tile") == 0

    local p = RATE_REMINDER.world_position
    table_button_add({
        click_function = RATE_REMINDER.click_function,
        function_owner = Global,
        label          = RATE_REMINDER.label,
        position       = surface.positionToLocal({p.x, p.y, p.z}),
        rotation       = RATE_REMINDER.rotation,
        scale          = RATE_REMINDER.scale,
        width          = 0,
        height         = 0,
        font_size      = RATE_REMINDER.font_size,
        font_color     = RATE_REMINDER.font_color,
        tooltip        = RATE_REMINDER.tooltip,
        hidden         = not rate_reminder_visible,
    })
end

local function rate_reminder_hide()
    if not rate_reminder_visible then return end
    rate_reminder_visible = false
    table_button_hide(RATE_REMINDER.click_function)
end

local function rate_reminder_check(object)
    if rate_reminder_visible and object ~= nil and object.hasTag("Track Tile") then
        rate_reminder_hide()
    end
end

-- A tile taken out of a bag (by hand or by script via takeObject).
function onObjectLeaveContainer(container, object)
    rate_reminder_check(object)
end

-- A tile cloned by GetTile() or spawned in any other way.
function onObjectSpawned(object)
    rate_reminder_check(object)
end

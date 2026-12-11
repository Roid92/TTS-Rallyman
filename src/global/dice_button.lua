-- A button on the table just above the dice, owned by one player (e.g. "Take N seconds").
-- Part of the Global script (loaded via require from src/global/main.lua).
--
-- One such button exists, created hidden on load (see table_buttons.lua: table buttons are never
-- removed during play). It is hidden when clicked by its owner, when any die is picked up, when
-- dice are placed with the Keypad or returned with y, when a new roll starts and on Clean Table.

local DICE_BUTTON = {
    click_function = "dice_button_click",
    height_above_surface = 1.1,   -- above track tiles and the dice standing on them
    offset_z = 1.2,               -- distance beyond (above, on screen) the top-most die
    rotation = {0, 0, 180},       -- same orientation as other buttons on the table surface
    scale = {0.02, 0.02, 0.02},
    width = 1700,
    height = 420,
    font_size = 240,
}

local dice_button_state = nil -- {owner = colour, on_click = function(colour)}

function dice_button_onload()
    table_button_add({
        click_function = DICE_BUTTON.click_function,
        function_owner = Global,
        position       = {0, 0, 0},
        rotation       = DICE_BUTTON.rotation,
        scale          = DICE_BUTTON.scale,
        font_size      = DICE_BUTTON.font_size,
        font_color     = "White",
        hidden         = true,
    })
end

function dice_button_hide()
    if dice_button_state == nil then return end
    dice_button_state = nil
    table_button_hide(DICE_BUTTON.click_function)
end

-- params = {label = string, owner = player colour, dice = array of dice, on_click = function(colour),
--           positions = optional array: where each die ends up (e.g. its spot it is sliding back to)}
function dice_button_show(params)
    dice_button_hide()
    local surface = getObjectFromGUID(TABLE_SURFACE_GUID)
    if surface == nil or #params.dice == 0 then return end

    local positions = params.positions or {}
    local top = nil
    for i, die in ipairs(params.dice) do
        local p = positions[i] or (die ~= nil and die.getPosition()) or nil
        if p and (top == nil or p.z > top.z) then top = p end
    end
    if top == nil then return end
    local world = {top.x, surface.getPosition().y + DICE_BUTTON.height_above_surface, top.z + DICE_BUTTON.offset_z}

    table_button_show(DICE_BUTTON.click_function, {
        label     = params.label,
        position  = surface.positionToLocal(world),
        width     = DICE_BUTTON.width,
        height    = DICE_BUTTON.height,
        color     = Color.fromString(params.owner),
        tooltip   = "Only " .. params.owner .. " can click this.",
    })
    dice_button_state = {owner = params.owner, on_click = params.on_click}
end

function dice_button_click(obj, color, alt_click)
    local state = dice_button_state
    if state == nil then return end
    if color ~= state.owner then
        broadcastToColor("Only " .. state.owner .. " can use this button.", color, broadcast_tint)
        return
    end
    dice_button_hide()
    state.on_click(color)
end

-- Touching any die makes the button stale.
function onObjectPickUp(player_color, object)
    if object ~= nil and object.hasTag("Dice") then dice_button_hide() end
end

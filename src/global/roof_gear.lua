-- Current gear on the roof of the painted cars (tag "Painted Car" + the player colour's tag).
-- Part of the Global script (loaded via require from src/global/main.lua).
--
-- The gear is read from the colour's hand 1 once every ROOF_GEAR_INTERVAL seconds:
--   used (face down) Spare Tire -> 0; one Gear card -> its gear; no Gear card -> 0;
--   2 or more Gear cards -> unclear, the last gear stays until one is left.
-- Only cars standing on a track tile show it; a car taken off the track loses it (once it is put
-- down: a car in a player's hand is left as it is).
-- The hand is not read while the player drags something or Take Gear is moving cards. The gear is shown
-- as a decal that covers the white panel on the roof; other decals on the car are kept.
-- Setting "roof_gear" (default ON); OFF removes the decals and the white panel shows again.

local ROOF_GEAR_INTERVAL = 1
local ROOF_GEAR_TAG = "Painted Car"
local ROOF_GEAR_COLORS = {"Red", "Yellow", "Blue", "Green", "Orange", "Purple"}
local ROOF_GEAR_DECAL = "Roof gear "      -- decal name: this prefix + the gear
local ROOF_GEAR_URL = "https://raw.githubusercontent.com/Roid92/TTS-Rallyman/41b16d91201e2a81b0ec266c3674c57f910f26ab/models/cars/painted/roof_gear/"

-- The roof panel per model (part of the mesh URL): the decal's place in the car's own units.
-- The top of the picture points to the bonnet (-Z), so the digit reads with the bonnet up.
local ROOF_PANELS = {
    renault_5_turbo = {position = {0, 0.2577, 0.1962}, rotation = {86, 180, 0}, scale = {0.3180, 0.4131, 1}},
    lancia_abarth_037 = {position = {0, 0.1610, 0.1184}, rotation = {88, 180, 0}, scale = {0.2337, 0.3032, 1}},
}

local shown = {}      -- colour -> gear shown now (nil = not known yet)
local painted = {}    -- car GUID -> {car =, gear =} set on it (gear false = no decal)

-- Gear in the colour's hand 1, or nil if it is unclear (2 or more Gear cards).
function roof_gear_in_hand(color)
    local gear, count = 0, 0
    for _, obj in ipairs(hand_objects(color, "first")) do
        if is_used_spare_tire(obj) then return 0 end
        if is_gear_card(obj) then
            count = count + 1
            gear = gear_card_number(obj)
        end
    end
    if count > 1 then return nil end
    return gear
end

local function roof_panel(car)
    local custom = car.getCustomObject()
    local mesh = type(custom) == "table" and custom.mesh or ""
    for model, panel in pairs(ROOF_PANELS) do
        if mesh:find(model, 1, true) then return panel end
    end
    return nil
end

-- Shows a gear on the car's roof; false removes it.
local function paint_roof(car, gear)
    local panel = roof_panel(car)
    if panel == nil then return end
    local decals, had = {}, false
    for _, decal in ipairs(car.getDecals() or {}) do
        if tostring(decal.name):sub(1, #ROOF_GEAR_DECAL) == ROOF_GEAR_DECAL then
            had = true
        else
            decals[#decals + 1] = decal
        end
    end
    if gear then
        decals[#decals + 1] = {
            name = ROOF_GEAR_DECAL .. gear,
            url = ROOF_GEAR_URL .. gear .. ".png",
            position = panel.position,
            rotation = panel.rotation,
            scale = panel.scale,
        }
    elseif not had then
        return
    end
    car.setDecals(decals)
end

local function on_track(car)
    local tiles = ray_scan(car.getPosition(), {"Track Tile"})
    return tiles ~= nil and #tiles > 0
end

function roof_gear_tick()
    local on = settings_get("roof_gear")
    local seen = {}
    local cars = getObjectsWithTag(ROOF_GEAR_TAG) or {}
    if #cars > 0 then
        for _, color in ipairs(ROOF_GEAR_COLORS) do
            if on and not hands_busy(color) then
                local gear = roof_gear_in_hand(color)
                if gear ~= nil then shown[color] = gear end
            end
        end
    end
    for _, car in ipairs(cars) do
        for _, color in ipairs(ROOF_GEAR_COLORS) do
            if car.hasTag(color) then
                local want = on and shown[color]
                if on and car.held_by_color ~= nil then
                    want = nil                      -- being moved: leave it as it is
                elseif on and not on_track(car) then
                    want = false
                end
                local guid = car.getGUID()
                local last = painted[guid]
                -- a car that went into a garage and came out again is a new object with old decals
                if last == nil or last.car ~= car then last = {car = car} end
                if want ~= nil and last.gear ~= want then
                    paint_roof(car, want)
                    last.gear = want
                end
                seen[guid] = last
                break
            end
        end
    end
    painted = seen
end

function roof_gear_onload()
    shown = {}
    painted = {}
    Wait.time(roof_gear_tick, ROOF_GEAR_INTERVAL, -1)
end

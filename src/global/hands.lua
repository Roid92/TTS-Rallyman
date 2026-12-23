-- A player's hands: hand 1 (current Gear card, SISU, Spare Tire, Second tokens) and hand 2
-- (earlier Gear cards and a used Spare Tire), right behind hand 1.
-- Part of the Global script (loaded via require from src/global/main.lua).
--
-- Hands are told apart by distance from the table centre (hand 1 is the closer one), not by
-- the TTS hand index, which depends on the order the zones were created in.

local GEAR_TAGS = {"Gear1", "Gear2", "Gear3", "Gear4", "Gear5", "Gear6"}
local HAND_EDGE_MARGIN = 1   -- cards go this far inside the right edge, clear of the neighbour

-- {first = {index, position, scale}, second = {...} or nil} or nil if the colour has no hand.
function player_hands(color)
    local player = Player[color]
    if player == nil then return nil end
    local count = player.getHandCount and player.getHandCount() or 0
    local hands = {}
    for i = 1, count do
        local t = player.getHandTransform(i)
        if t ~= nil then
            hands[#hands + 1] = {index = i, position = t.position, scale = t.scale}
        end
    end
    if #hands == 0 then return nil end
    local function dist(h) return h.position.x * h.position.x + h.position.z * h.position.z end
    table.sort(hands, function(a, b)
        if dist(a) ~= dist(b) then return dist(a) < dist(b) end
        return a.index < b.index
    end)
    return {first = hands[1], second = hands[2]}
end

-- Objects in the colour's hand 1 ("first") or hand 2 ("second").
function hand_objects(color, which)
    local hands = player_hands(color)
    local hand = hands and hands[which]
    if hand == nil then return {} end
    return Player[color].getHandObjects(hand.index) or {}
end

-- X of the right edge of a hand, inside the zone by HAND_EDGE_MARGIN.
function hand_right_edge_x(hand)
    local half = (hand.scale and hand.scale.x or 15) / 2
    return hand.position.x + half - HAND_EDGE_MARGIN
end

function is_gear_card(obj)
    if obj == nil or obj.type ~= "Card" then return false end
    for _, tag in ipairs(GEAR_TAGS) do
        if obj.hasTag(tag) then return true end
    end
    return false
end

-- 1..6 for a Gear card, else nil.
function gear_card_number(obj)
    for gear, tag in ipairs(GEAR_TAGS) do
        if obj.hasTag(tag) then return gear end
    end
    return nil
end

function is_used_spare_tire(obj)
    return obj ~= nil and obj.hasTag("Spare Tire Card") and obj.is_face_down == true
end

-- True while the hands may be half-way through a change: the player is dragging something or
-- Take Gear is still moving cards between the hands.
function hands_busy(color)
    if gear_take_locked and gear_take_locked[color] then return true end
    local ok, holding = pcall(function() return Player[color].getHoldingObjects() end)
    return ok and type(holding) == "table" and #holding > 0
end

-- Before a new Gear card: moves the previous Gear card and a used Spare Tire from hand 1 to the
-- right edge of hand 2, keeping their side. Returns false (and tells everyone) if hand 1 holds
-- 2 or more Gear cards, else true and the list of moved cards. Without hand 2 nothing is checked
-- or moved.
function hands_make_room_for_gear(color)
    local hands = player_hands(color)
    if hands == nil or hands.second == nil then return true, {} end

    local gears, to_move = 0, {}
    for _, obj in ipairs(hand_objects(color, "first")) do
        if is_gear_card(obj) then
            gears = gears + 1
            to_move[#to_move + 1] = obj
        elseif is_used_spare_tire(obj) then
            to_move[#to_move + 1] = obj
        end
    end
    if gears >= 2 then
        broadcastToAll(color .. ": You have " .. gears .. " Gear cards in your current hand. Keep only the"
            .. " current one there (move the others to your second hand), then take a new card.", broadcast_tint)
        return false
    end

    local p = hands.second.position
    local x = hand_right_edge_x(hands.second) - 0.1 * (#to_move - 1)
    for _, obj in ipairs(to_move) do
        obj.setPosition({x, p.y + 2, p.z})   -- no setRotation: the card keeps its side
        x = x + 0.1
    end
    return true, to_move
end

-- True if obj is in the colour's hand 1.
function in_first_hand(color, obj)
    if obj == nil then return false end
    local guid = obj.getGUID()
    for _, o in ipairs(hand_objects(color, "first")) do
        if o.getGUID() == guid then return true end
    end
    return false
end

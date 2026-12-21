-- Super Swapper: seats the clicker on a colour or swaps two seated players (UI in super_swapper.xml).
function onLoad()
    swapcards = false --Swap cards when swapping colors?
end
function swapPlayerWhite(player)
    swapPlayers(player, "White")
end

function swapPlayerRed(player)
    swapPlayers(player, "Red")
end

function swapPlayerOrange(player)
    swapPlayers(player, "Orange")
end

function swapPlayerYellow(player)
    swapPlayers(player, "Yellow")
end

function swapPlayerGreen(player)
    swapPlayers(player, "Green")
end

function swapPlayerBlue(player)
    swapPlayers(player, "Blue")
end

function swapPlayerPurple(player)
    swapPlayers(player, "Purple")
end

function swapPlayerPink(player)
    swapPlayers(player, "Pink")
end
function swapPlayerTeal(player)
    swapPlayers(player, "Teal")
end
function swapPlayerBrown(player)
    swapPlayers(player, "Brown")
end

-- a = the clicking player (any colour, also Grey spectators and the Black Game Master),
-- bColor = the colour clicked on the panel.
-- Free seat: the clicker just sits there. Taken seat: two seated players swap; a spectator or
-- the GM is not allowed to push a player out of the seat (or hand them the GM seat).
function swapPlayers(a, bColor)
    local aColor = a.color
    if aColor == bColor then return end

    local b = Player[bColor]
    if b.getHandCount() == 0 then
        broadcastToColor(bColor .. " seat is not available", aColor)
        return
    end

    if not b.seated then
        a.changeColor(bColor)
        return
    end

    if aColor == "Grey" or aColor == "Black" then
        broadcastToColor(bColor .. " is taken by " .. tostring(b.steam_name) .. ".", aColor)
        return
    end

    local aID, bID = a.steam_id, b.steam_id
    local aHandObjects = swapcards and a.getHandObjects() or {}
    local bHandObjects = swapcards and b.getHandObjects() or {}

    a.changeColor("Grey")
    b.changeColor("Grey")

    if swapcards then
        for _, obj in ipairs(aHandObjects) do obj.deal(1, bColor) end
        Wait.time(function()
            for _, obj in ipairs(bHandObjects) do obj.deal(1, aColor) end
        end, 0.2)
    end

    -- Both are spectators now: seat each on the other's colour.
    Wait.time(function()
        for _, spectator in pairs(Player.getSpectators()) do
            if spectator.steam_id == aID then spectator.changeColor(bColor) end
        end
        for _, spectator in pairs(Player.getSpectators()) do
            if spectator.steam_id == bID then spectator.changeColor(aColor) end
        end
    end, 0.4)
end

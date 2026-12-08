-- Tile bag: The Climb expansion (tiles 325, 326, 418, 419).
local CLIMB_TILES = {["325"] = true, ["326"] = true, ["418"] = true, ["419"] = true}

require("src/lib/tile_bag").install("The Climb", function(name)
    return CLIMB_TILES[name:sub(1, 3)] == true
end)

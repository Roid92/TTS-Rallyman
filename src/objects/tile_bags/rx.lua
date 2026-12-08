-- Tile bag: RX expansion (tiles 4xx, except 418/419 which belong to The Climb).
require("src/lib/tile_bag").install("RX", function(name)
    local number = name:sub(1, 3)
    return name:sub(1, 1) == "4" and number ~= "418" and number ~= "419"
end)

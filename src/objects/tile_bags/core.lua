-- Tile bag: Core game (tiles 2xx).
require("src/lib/tile_bag").install("Core", function(name)
    return name:sub(1, 1) == "2"
end)

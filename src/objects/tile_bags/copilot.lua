-- Tile bag: Copilot expansion (tiles 9xx).
require("src/lib/tile_bag").install("CoPilot", function(name)
    return name:sub(1, 1) == "9"
end)

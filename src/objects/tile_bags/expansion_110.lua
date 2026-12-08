-- Tile bag: 110% expansion (tiles 3xx, except 325/326 which belong to The Climb).
require("src/lib/tile_bag").install("110%", function(name)
    local number = name:sub(1, 3)
    return name:sub(1, 1) == "3" and number ~= "325" and number ~= "326"
end)

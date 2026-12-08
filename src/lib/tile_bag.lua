-- Shared behaviour for tile bags (Core, 110%, RX, Copilot, The Climb).
--
-- Usage in a bag script:
--   require("src/lib/tile_bag").install("Core", function(name) return name:sub(1, 1) == "2" end)
--
-- Defines the bag's global functions:
--   resetTable()            - unlock and put back into this bag all table objects whose name matches
--   tryObjectEnter(object)  - only accept objects with a matching tag (see Global bag_tryObjectEnter)

local TileBag = {}

function TileBag.install(label, belongsHere)
    function resetTable()
        print("Cleaning " .. label .. " Tiles")
        for _, tile in ipairs(getObjects()) do
            if belongsHere(tile.getName()) then
                tile.setLock(false)
                self.putObject(tile)
            end
        end
    end

    function tryObjectEnter(entering_object)
        return Global.call('bag_tryObjectEnter', {bag = self, entering_object = entering_object})
    end
end

return TileBag

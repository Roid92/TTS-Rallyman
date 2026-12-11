-- Tile bags: entry filter and sorting.
-- Part of the Global script (loaded via require from src/global/main.lua).

function bag_tryObjectEnter(info_table)
    local entering_object, bag
    entering_object= info_table.entering_object
    bag=info_table.bag
    if entering_object.hasMatchingTag( bag) and entering_object.type ~= "Bag" then
        return true
    else
        return false
    end
end

function sort_tileBags()
    local bag_list, bag, unsorted, tiles, tile_name, sortednames, pos, rot, count, tilename
    bag_list = {coreGame , onehundretten  , theclimb , rx , copilot}
    for b =1, 5 do
        bag = bag_list[b]
        if bag ~= nil then
            unsorted ={}
            tiles = bag.getObjects()
            for t=1, #tiles do
                tile_name = tiles[t].name
                if unsorted[tile_name] == nil then unsorted[tile_name] = tiles[t].guid end
            end

            sortednames = {}
            for n in pairs(unsorted) do table.insert(sortednames, n) end
            table.sort(sortednames)

            pos = bag.getPosition()
            rot = {0,270,0}
            count = #bag.getObjects()
            for x= #bag.getObjects(), 1, -1 do
                tilename = sortednames[count + 1 - x]
                bag.takeObject({
                    position    = {pos.x, pos.y + 2 + x, pos.z},
                    rotation    = rot,
                    guid        = unsorted[tilename],
                    callback_function = function (spawnobj) sort_tileBags_callback(spawnobj) end,
                    smooth = false,
                })
            end
        end
    end
end

function sort_tileBags_callback(obj)
    local newobj
    if obj.getStateId() == 2 then
        newobj = obj.setState(1)
    end
end

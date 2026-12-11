-- Utilities: physics ray scan, dashboard snap points, no-op button handler.
-- Part of the Global script (loaded via require from src/global/main.lua).

function ray_scan(pos, tag_list)
    local scan_origin, scan_objects, list, scan_found
    scan_origin = {
        x = pos.x,
        y = 0,
        z = pos.z
    }
    scan_objects = Physics.cast({
        origin = scan_origin,
        direction = {0, 1, 0},
        type = 2,
        size = {0.1, 0.01, 0.1},
        orientation = {0, 0, 0},
        max_distance = 4,
        debug = scandebug,
    })
    list = {}
    for x = 1, #scan_objects do
        if scan_objects[x].hit_object.getGUID() == "c86088" then
        else
            scan_found = false
            for t = 1, #tag_list do
                if tag_list[t] == "TILE" and (scan_objects[x].hit_object.type == "Tile") and scan_found == false then
                    table.insert(list, scan_objects[x].hit_object)
                    scan_found = true
                elseif tag_list[t] == "CARD" and
                    (scan_objects[x].hit_object.type == "Card" or scan_objects[x].hit_object.type == "Deck") and scan_found == false then
                    table.insert(list, scan_objects[x].hit_object)
                    scan_found = true
                elseif scan_objects[x].hit_object.hasTag(tag_list[t]) and scan_found == false then
                    table.insert(list, scan_objects[x].hit_object)
                    scan_found = true
                end
            end
        end
    end
    return list
end

function dashboard_snapsetup(obj)
    local statenew, snaplist, wearlist, point
    statenew= obj.getStateId()
    if statenew >= 4 then
        snaplist = {}
        wearlist = {{0.05, 0.2, -0.38}, {0.38, 0.2, -0.38},  {0.7, 0.2, -0.38}}
        for x=1, #wearlist do
            point = { position = wearlist[x], rotation = {0,0,0}, rotation_snap = true,  tags = {"Wear Marker"} }
            table.insert(snaplist, point)
        end
        obj.setSnapPoints(snaplist)
    end
end

function nulfunc()
end

-- Rekee.net track import.
-- Part of the Global script (loaded via require from src/global/main.lua).

-- Functions to import Rekee (Fixed: hex row parity, duplicates, and auto-cloning missing single-copy tiles like 326A+326B)
function input_rekee(obj, color, input, stillEditing)
    if not stillEditing then
        if input == nil or string.len(input) < 20 then
            broadcastToAll("Paste text from Rekee.net download file into this field.", broadcast_tint)
            return
        end

        local ok, data = pcall(function() return JSON.decode(input) end)
        if not ok or type(data) ~= "table" then
            broadcastToAll("Invalid JSON. Paste clean text from Rekee.net file.", broadcast_tint)
            return
        end

        local tiles = data.tiles or data.Tuiles
        if type(tiles) ~= "table" or #tiles == 0 then
            broadcastToAll("No tiles found in Rekee data.", broadcast_tint)
            return
        end

        cleanTable()

        local rekee_list = {}
        local xmin, xmax = 1000, -1000
        local ymin, ymax = 1000, -1000

        for idx, t in ipairs(tiles) do
            local raw_id = t.tuileId or t.TuileId or t.id or t.tileId
            local xcolumn = tonumber(t.x or t.X)
            local yrow = tonumber(t.y or t.Y)
            local rot_0 = tonumber(t.orientation or t.Orientation or t.rotation or 0)

            if raw_id and xcolumn and yrow then
                local tilename_0 = string.lower(tostring(raw_id))
                if xcolumn < xmin then xmin = xcolumn end
                if xcolumn > xmax then xmax = xcolumn end
                if yrow < ymin then ymin = yrow end
                if yrow > ymax then ymax = yrow end

                local rot_360 = (rot_0 - 2) * 60 + 30

                table.insert(rekee_list, {
                    tilename_0 = tilename_0,
                    xcolumn = xcolumn,
                    yrow = yrow,
                    rot_360 = rot_360
                })
            end
        end

        local y_row_offset = ymax - 2
        local x_column_offset = xmin - math.floor((xmin - xmax) / 2)
        local xoffset = 5.4
        local zoffset = 4.7

        -- Small delay after cleanTable so bags finish absorbing any previous tiles
        Wait.frames(function()
            for _, item in ipairs(rekee_list) do
                local xcolumn = x_column_offset - item.xcolumn
                local zrow = y_row_offset - item.yrow
                local pos
                if math.floor(item.yrow % 2) == 0 then
                    pos = {xcolumn * xoffset, 0.87, zrow * zoffset}
                else
                    pos = {xcolumn * xoffset - xoffset * 0.5, 0.87, zrow * zoffset}
                end

                GetTile({
                    Number = item.tilename_0,
                    location = pos,
                    rotation = {0, item.rot_360, 0},
                })
            end
            broadcastToAll("Import from Rekee.net complete (" .. #rekee_list .. " tiles).", broadcast_tint)
        end, 5)
    end
end

-- Helper function called by external Stage Selector / Track objects on the table:
-- Usage: Global.call("loadRekeeTrack", { json = "...", color = player.color })
function loadRekeeTrack(params)
    local trackJson = type(params) == "table" and params.json or params
    local playerColor = type(params) == "table" and params.color or "White"
    input_rekee(nil, playerColor, trackJson, false)
end

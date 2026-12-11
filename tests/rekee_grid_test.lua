-- target: Global.-1.lua
-- data: src/data/wrc_stages.lua
-- Imported Rekee tracks must lie on the TTS hex grid of the table (alternate rows offset by half
-- a hex), so a tile moved by a player snaps back in line with the rest of the track.

local XSTEP, ZSTEP = 5.4, 4.7

local function stages()
    local list = {}
    for _, round in ipairs(TEST_DATA) do
        for _, ss in ipairs(round.ss) do
            local data = JSON.decode(ss.code)
            local tiles = {}
            for _, t in ipairs(data.Tuiles) do tiles[#tiles + 1] = {xcolumn = t.X, yrow = t.Y} end
            list[#list + 1] = {name = data.Name, tiles = tiles}
        end
    end
    return list
end

local function is_int(v) return math.abs(v - math.floor(v + 0.5)) < 1e-6 end

test("all_wrc_stages_on_grid", function()
    local list = stages()
    eq(#list, 24, "24 stages")
    local off = {}
    for _, st in ipairs(list) do
        local offsets = rekee_offsets(st.tiles)
        for _, t in ipairs(st.tiles) do
            local p = rekee_tile_position(t, offsets)
            local row, col = p[3] / ZSTEP, p[1] / XSTEP
            local on = is_int(row) and ((math.floor(row + 0.5) % 2 == 0 and is_int(col)) or
                                        (math.floor(row + 0.5) % 2 == 1 and is_int(col + 0.5)))
            if not on then off[#off + 1] = st.name; break end
        end
    end
    eq(table.concat(off, ", "), "", "stages off the grid")
end)

test("even_bottom_row_unchanged", function()
    for _, st in ipairs(stages()) do
        local xmin, xmax, ymax = 1000, -1000, -1000
        for _, t in ipairs(st.tiles) do
            xmin = math.min(xmin, t.xcolumn); xmax = math.max(xmax, t.xcolumn); ymax = math.max(ymax, t.yrow)
        end
        if ymax % 2 == 0 then
            local offsets = rekee_offsets(st.tiles)
            for _, t in ipairs(st.tiles) do
                -- the formula used before the fix
                local xcolumn = (xmin - math.floor((xmin - xmax) / 2)) - t.xcolumn
                local zrow = (ymax - 2) - t.yrow
                local x = xcolumn * XSTEP - ((t.yrow % 2 == 0) and 0 or XSTEP * 0.5)
                local p = rekee_tile_position(t, offsets)
                ok(math.abs(p[1] - x) < 1e-6 and math.abs(p[3] - zrow * ZSTEP) < 1e-6, st.name .. " unchanged")
            end
        end
    end
end)

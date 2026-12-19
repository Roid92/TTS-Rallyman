-- Stage times panel: the times of all colours for the current special stage in one place.
-- Part of the Global script (loaded via require from src/global/main.lua).
--
-- The panel shows what the time displays at the player boxes show (player_times in
-- player_boxes.lua): a table ranked from the best time with the gap to the row above, and a
-- read-only field with one line per colour in a fixed order, as H:MM:SS, for pasting into the
-- championship Google Sheet (TTS has no clipboard API: the player selects and presses Ctrl+C).

STAGE_TIMES_COLORS = {"Red", "Yellow", "Blue", "Green", "Orange", "Purple"}

-- Seconds of a display label ("2:31" -> 151, "-0:05" -> -5); nil for "-" or anything else.
function time_label_seconds(label)
    if type(label) ~= "string" then return nil end
    local sign, m, s = label:match("^(%-?)(%d+):(%d%d)$")
    if not m then return nil end
    local total = tonumber(m) * 60 + tonumber(s)
    return sign == "-" and -total or total
end

local function seconds_of(times, color)
    local t = times[color]
    return type(t) == "table" and time_label_seconds(t.label) or nil
end

-- Colours with a time, best first; ties keep the fixed colour order.
-- Each row: {color =, label =, gap = "(+0:14)" to the row above, leader = "[+0:31]" to the
-- first row; gap and leader are nil for the first row}.
function stage_times_ranking(times)
    local rows = {}
    for i, color in ipairs(STAGE_TIMES_COLORS) do
        local seconds = seconds_of(times, color)
        if seconds then
            rows[#rows + 1] = {color = color, label = times[color].label, seconds = seconds, order = i}
        end
    end
    table.sort(rows, function(a, b)
        if a.seconds ~= b.seconds then return a.seconds < b.seconds end
        return a.order < b.order
    end)
    for i, row in ipairs(rows) do
        if i > 1 then
            row.gap = "(+" .. time_label(row.seconds - rows[i - 1].seconds) .. ")"
            row.leader = "[+" .. time_label(row.seconds - rows[1].seconds) .. "]"
        end
    end
    return rows
end

local function hms(total)
    local sign = total < 0 and "-" or ""
    total = math.abs(total)
    return string.format("%s%d:%02d:%02d", sign, math.floor(total / 3600), math.floor(total % 3600 / 60), total % 60)
end

-- Six lines in the fixed colour order: H:MM:SS, or an empty line for a colour without a time.
function stage_times_copy_text(times)
    local lines = {}
    for i, color in ipairs(STAGE_TIMES_COLORS) do
        local seconds = seconds_of(times, color)
        lines[i] = seconds and hms(seconds) or ""
    end
    return table.concat(lines, "\n")
end

---------------------------------------------------------------- screen panel (src/global/ui.xml)

local ROWS = #STAGE_TIMES_COLORS
-- TTS player colours (XML UI does not know colour names like "Orange").
local COLOR_HEX = {Red = "#DA1A18", Yellow = "#E7E52C", Blue = "#1F87FF",
                   Green = "#31B32B", Orange = "#F4641D", Purple = "#A020F0"}
local ui_ready = false     -- Global UI is not ready during onLoad: refreshes wait for it
local opened = {}          -- steam_id -> true: players who have the panel open
local copy_opened = {}     -- steam_id -> true: players who also have the copy window open

-- Writes the current times into the panel. Called whenever a time display changes.
function stage_times_refresh()
    if not ui_ready then return end
    local ranking = stage_times_ranking(player_times)
    for i = 1, ROWS do
        local row = ranking[i]
        UI.setAttribute("stage_times_row_" .. i, "active", row ~= nil)
        if row then
            UI.setValue("stage_times_place_" .. i, tostring(i))
            UI.setValue("stage_times_color_" .. i, row.color)
            UI.setAttribute("stage_times_color_" .. i, "color", COLOR_HEX[row.color])
            UI.setValue("stage_times_time_" .. i, row.label)
            UI.setValue("stage_times_gap_" .. i, row.gap or "")
            UI.setValue("stage_times_leader_" .. i, row.leader or "")
        end
    end
    -- InputField shows its "text" attribute (UI.setValue leaves it empty in TTS)
    UI.setAttribute("stage_times_copy", "text", stage_times_copy_text(player_times))
end

-- Colours where the players of a set (steam_id -> true) sit now. XML visibility only knows
-- colours, so it is recomputed whenever someone changes seat or leaves: windows follow the player.
local function visible_colors(set)
    local colors, seen = {}, {}
    local function add(list)
        for _, p in ipairs(list or {}) do
            if set[p.steam_id] and p.color and not seen[p.color] then
                seen[p.color] = true
                colors[#colors + 1] = p.color
            end
        end
    end
    add(Player.getPlayers())
    add(Player.getSpectators())
    return colors
end

local function show_window(id, set)
    local colors = visible_colors(set)
    if #colors == 0 then
        UI.setAttribute(id, "active", false)  -- visibility "" would mean everyone
    else
        UI.setAttribute(id, "visibility", table.concat(colors, "|"))
        UI.setAttribute(id, "active", true)
    end
end

local function show_panel()
    if not ui_ready then return end
    show_window("stage_times_panel", opened)
    show_window("stage_times_copy_panel", copy_opened)
end

-- "Times" button (XML onClick): opens or closes the panel for the clicking player only.
-- Closing it closes the player's copy window too.
function stage_times_toggle(player)
    local id = player and player.steam_id
    if id == nil then return end
    opened[id] = not opened[id] or nil
    if not opened[id] then copy_opened[id] = nil end
    show_panel()
end

-- Button at the bottom of the panel (XML onClick): opens or closes the copy window above it.
function stage_times_copy_toggle(player)
    local id = player and player.steam_id
    if id == nil or not opened[id] then return end
    copy_opened[id] = not copy_opened[id] or nil
    show_panel()
end

-- The player list may still show the old seat while the event runs: recompute a frame later.
function onPlayerChangeColor()
    Wait.frames(show_panel, 1)
end

function onPlayerDisconnect(player)
    if player and player.steam_id then
        opened[player.steam_id] = nil
        copy_opened[player.steam_id] = nil
    end
    Wait.frames(show_panel, 1)
end

function stage_times_onload()
    opened = {}
    copy_opened = {}
    ui_ready = false
    Wait.condition(function()
        ui_ready = true
        show_panel()
        stage_times_refresh()
    end, function() return not UI.loading end)
end

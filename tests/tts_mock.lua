-- Minimal mock of the Tabletop Simulator Lua API for tests (see run.js).
-- Objects use TTS-style dot calls (obj.method(...)), like real TTS objects.

---------------------------------------------------------------- test framework
local TESTS = {}
function test(name, fn) TESTS[#TESTS + 1] = {name = name, fn = fn} end

local function show(v)
    if type(v) == "table" then
        local parts = {}
        for k, x in pairs(v) do parts[#parts + 1] = tostring(k) .. "=" .. tostring(x) end
        table.sort(parts)
        return "{" .. table.concat(parts, ",") .. "}"
    end
    return tostring(v)
end

function eq(actual, expected, msg)
    if actual ~= expected then
        error((msg and (msg .. ": ") or "") .. "expected " .. show(expected) .. ", got " .. show(actual), 2)
    end
end

function ok(cond, msg)
    if not cond then error(msg or "condition is false", 2) end
end

---------------------------------------------------------------- vectors
function vec(x, y, z)
    if type(x) == "table" then
        return vec(x.x or x[1] or 0, x.y or x[2] or 0, x.z or x[3] or 0)
    end
    return {x = x, y = y, z = z, [1] = x, [2] = y, [3] = z}
end

---------------------------------------------------------------- chat / log
CHAT = {}
local function chat(fn, text, color, to)
    CHAT[#CHAT + 1] = {fn = fn, text = tostring(text), color = color, to = to}
end
function print(...)
    local parts = {}
    for i = 1, select("#", ...) do parts[#parts + 1] = tostring((select(i, ...))) end
    chat("print", table.concat(parts, " "))
end
function log(v) chat("log", show(v)) end
function printToAll(text, color) chat("printToAll", text, color) end
function broadcastToAll(text, color) chat("broadcastToAll", text, color) end
function broadcastToColor(text, to, color) chat("broadcastToColor", text, color, to) end

function last_chat() return CHAT[#CHAT] end

---------------------------------------------------------------- objects
MOCK_OBJECTS = {}
local next_guid = 0

-- TTS object properties that read as nil when unset (not methods).
MOCK_PROPERTIES = {held_by_color = true, locked = true, destroyed = true, interactable = true, is_face_down = true}

function mock_object(def)
    def = def or {}
    next_guid = next_guid + 1
    local o = {
        guid = def.guid or string.format("m%05d", next_guid),
        name = def.name or "",
        tags = {},
        position = vec(def.position or {0, 1, 0}),
        rotation = vec(def.rotation or {0, 0, 0}),
        scale = vec(def.scale or {1, 1, 1}),
        gm_notes = def.gm_notes or "",
        value = def.value or 1,
        type = def.type or "Generic",
        resting = def.resting ~= false,
        held_by_color = nil,
        is_face_down = def.is_face_down,
        quantity = def.quantity or -1,
        buttons = {},
        calls = {},          -- name -> list of argument lists
        contents = def.contents or {},
        contains_name = def.contains_name,
        on_randomize = def.on_randomize,
        randomize_count = 0,
        ui_xml = "",
        ui_attrs = {},
    }
    for _, t in ipairs(def.tags or {}) do o.tags[t] = true end

    local function record(name, ...)
        o.calls[name] = o.calls[name] or {}
        table.insert(o.calls[name], {...})
    end

    local methods = {}
    function methods.getGUID() return o.guid end
    function methods.getName() return o.name end
    function methods.setName(n) o.name = n end
    function methods.getGMNotes() return o.gm_notes end
    function methods.hasTag(t) return o.tags[t] == true end
    function methods.getQuantity() return o.quantity end
    function methods.getTags()
        local list = {}
        for t in pairs(o.tags) do list[#list + 1] = t end
        table.sort(list)
        return list
    end
    function methods.hasMatchingTag(other)
        for t in pairs(o.tags) do if other.hasTag(t) then return true end end
        return false
    end
    function methods.getPosition() return vec(o.position) end
    function methods.setPosition(p) record("setPosition", vec(p)); o.position = vec(p) end
    function methods.setPositionSmooth(p, collide, fast)
        record("setPositionSmooth", vec(p), collide, fast)
        o.position = vec(p)
    end
    function methods.getRotation() return vec(o.rotation) end
    function methods.getScale() return vec(o.scale) end
    function methods.setScale(s) record("setScale", vec(s)); o.scale = vec(s) end
    function methods.setRotation(r) record("setRotation", vec(r)); o.rotation = vec(r) end
    function methods.getValue() return o.value end
    function methods.setValue(v) record("setValue", v); o.value = v end
    function methods.randomize(color)
        o.randomize_count = o.randomize_count + 1
        record("randomize", color)
        if o.on_randomize then o.on_randomize(o) end
    end
    function methods.positionToLocal(p) return vec(p) end
    function methods.positionToWorld(p) return vec(p) end
    function methods.getStateId() return 1 end
    function methods.getObjects() return o.contents end
    function methods.setLock(v) o.locked = v end
    function methods.getLock() return o.locked end
    function methods.destruct() o.destroyed = true; mock_unregister(o) end

    function methods.createButton(b)
        record("createButton", b)
        local copy = {}
        for k, v in pairs(b) do copy[k] = v end
        copy.index = #o.buttons
        o.buttons[#o.buttons + 1] = copy
        return true
    end
    function methods.getButtons()
        if #o.buttons == 0 then return nil end
        local list = {}
        for i, b in ipairs(o.buttons) do b.index = i - 1; list[i] = b end
        return list
    end
    function methods.removeButton(index)
        record("removeButton", index)
        table.remove(o.buttons, index + 1)
        for i, b in ipairs(o.buttons) do b.index = i - 1 end
        return true
    end
    function methods.editButton(params)
        record("editButton", params)
        local b = o.buttons[params.index + 1]
        for k, v in pairs(params) do b[k] = v end
        return true
    end

    function methods.takeObject(params)
        params = params or {}
        record("takeObject", params)
        -- a deck whose contents list GUIDs of existing mock objects hands out its top card
        local top = o.contents[1]
        local card = top and top.guid and getObjectFromGUID(top.guid)
        if card then
            table.remove(o.contents, 1)
            card.position = vec(params.position or o.position)
            if params.callback_function then params.callback_function(card) end
            return card
        end
        local taken = mock_object({name = o.contains_name or "taken", position = params.position or o.position})
        if params.callback_function then params.callback_function(taken) end
        return taken
    end
    -- deal(n, color, hand_index): like TTS, the top cards leave the container at once and go straight
    -- into that hand (no flight across the table).
    function methods.deal(n, color, hand_index)
        record("deal", n, color, hand_index)
        local hand = Player[color] and Player[color].getHandTransform(hand_index or 1)
        for _ = 1, n or 1 do
            local top = o.contents[1]
            local card = top and top.guid and getObjectFromGUID(top.guid)
            if not card then break end
            table.remove(o.contents, 1)
            if hand then card.position = vec(hand.position) end
        end
        return true
    end
    function methods.putObject(obj) record("putObject", obj); return obj end

    o.UI = {
        setXml = function(x) o.ui_xml = x; o.ui_attrs = {} end,
        getXml = function() return o.ui_xml end,
        setAttribute = function(id, attr, value)
            o.ui_attrs[id] = o.ui_attrs[id] or {}
            o.ui_attrs[id][attr] = value
        end,
        getAttribute = function(id, attr) return (o.ui_attrs[id] or {})[attr] end,
        setValue = function(id, value) o.ui_values = rawget(o, "ui_values") or {}; o.ui_values[id] = value end,
        getValue = function(id) return (rawget(o, "ui_values") or {})[id] end,
    }

    setmetatable(o, {
        __index = function(_, k)
            if methods[k] then return methods[k] end
            if MOCK_PROPERTIES[k] then return nil end -- unset property (e.g. held_by_color)
            -- Unknown API calls are recorded and return nil, so legacy code paths do not crash.
            return function(...) record(k, ...) end
        end,
    })
    MOCK_OBJECTS[#MOCK_OBJECTS + 1] = o
    return o
end

function mock_unregister(o)
    for i, x in ipairs(MOCK_OBJECTS) do
        if x == o then table.remove(MOCK_OBJECTS, i); return end
    end
end

function calls(o, name) return o.calls[name] or {} end

function getObjectFromGUID(guid)
    for _, o in ipairs(MOCK_OBJECTS) do if o.guid == guid then return o end end
    return nil
end

function getObjects()
    local list = {}
    for i, o in ipairs(MOCK_OBJECTS) do list[i] = o end
    return list
end

function getObjectsWithTag(tag)
    local list = {}
    for _, o in ipairs(MOCK_OBJECTS) do if o.tags[tag] then list[#list + 1] = o end end
    return list
end

function getObjectsWithAllTags(tags)
    local list = {}
    for _, o in ipairs(MOCK_OBJECTS) do
        local all = true
        for _, t in ipairs(tags) do if not o.tags[t] then all = false end end
        if all then list[#list + 1] = o end
    end
    return list
end

---------------------------------------------------------------- Physics
-- Tests set MOCK_CAST = function(params) return {{hit_object = obj}, ...} end
MOCK_CAST = nil
Physics = {cast = function(params)
    if MOCK_CAST then return MOCK_CAST(params) end
    return {}
end}

---------------------------------------------------------------- Wait (fake time)
MOCK_TIME = 0
local WAITS = {}
local wait_id = 0

local function add_wait(w)
    wait_id = wait_id + 1
    w.id = wait_id
    w.created = MOCK_TIME
    WAITS[#WAITS + 1] = w
    return wait_id
end

Wait = {
    frames = function(fn, n) return add_wait({due = MOCK_TIME + (n or 1) / 60, fn = fn}) end,
    -- repetitions: like TTS, -1 = forever, n = n times in total (default 1)
    time = function(fn, s, repetitions)
        return add_wait({due = MOCK_TIME + (s or 0), fn = fn, interval = s or 0, reps = repetitions or 1})
    end,
    condition = function(fn, cond, timeout, timeout_fn)
        return add_wait({fn = fn, cond = cond, timeout = timeout, timeout_fn = timeout_fn})
    end,
    stop = function(id)
        for i, w in ipairs(WAITS) do if w.id == id then table.remove(WAITS, i); return end end
    end,
}

-- Advances fake time in 0.05 s steps, running due timers and satisfied conditions.
function run_waits(seconds)
    local stop = MOCK_TIME + (seconds or 0)
    repeat
        local progressed = true
        while progressed do
            progressed = false
            for i, w in ipairs(WAITS) do
                local fire, fn = false, nil
                if w.cond then
                    if w.cond() then fire, fn = true, w.fn
                    elseif w.timeout and MOCK_TIME >= w.created + w.timeout then fire, fn = true, w.timeout_fn end
                elseif MOCK_TIME >= w.due then
                    fire, fn = true, w.fn
                end
                if fire then
                    if w.reps and w.reps ~= 1 then
                        w.due = w.due + math.max(w.interval, 0.05)   -- repeating timer stays queued
                        if w.reps > 1 then w.reps = w.reps - 1 end
                    else
                        table.remove(WAITS, i)
                    end
                    if fn then fn() end
                    progressed = true
                    break
                end
            end
        end
        if MOCK_TIME >= stop then break end
        MOCK_TIME = math.min(stop, MOCK_TIME + 0.05)
    until false
end

---------------------------------------------------------------- Players
MOCK_NO_HAND = {}
MOCK_HANDS = {}              -- colour -> objects in hand 1 (the zone at z = -37)
MOCK_HANDS2 = {}             -- colour -> objects in hand 2 (the zone at z = -43)
MOCK_SECOND_HAND = {}        -- colour -> true: the colour also has the zone at z = -43
MOCK_HOLDING = {}            -- colour -> objects the player is holding (dragging)
MOCK_PLAYERS = {}            -- connected players: {steam_id =, color =}; Grey = spectator
MOCK_HAND_ORDER_SWAPPED = {} -- colour -> true: TTS hand index 1 is the z = -43 zone
local HAND_X = {Red = -38.8, Yellow = -23.4, Blue = -7.9, Green = 7.4, Orange = 22.8, Purple = 38.1}

-- Hand zones of a colour in TTS index order.
local function mock_hand_zones(color)
    if MOCK_NO_HAND[color] or not HAND_X[color] then return {} end
    local zones = {{z = -37, objects = function() return MOCK_HANDS[color] or {} end}}
    if MOCK_SECOND_HAND[color] then
        local second = {z = -43, objects = function() return MOCK_HANDS2[color] or {} end}
        if MOCK_HAND_ORDER_SWAPPED[color] then table.insert(zones, 1, second) else zones[2] = second end
    end
    return zones
end

Player = setmetatable({
    getSpectators = function()
        local r = {}
        for _, p in ipairs(MOCK_PLAYERS) do if p.color == "Grey" then r[#r + 1] = p end end
        return r
    end,
    getPlayers = function()
        local r = {}
        for _, p in ipairs(MOCK_PLAYERS) do if p.color ~= "Grey" then r[#r + 1] = p end end
        return r
    end,
}, {__index = function(_, color)
    local seated_player
    for _, p in ipairs(MOCK_PLAYERS) do if p.color == color then seated_player = p end end
    return {
        color = color,
        seated = seated_player ~= nil,
        steam_id = seated_player and seated_player.steam_id,
        steam_name = seated_player and seated_player.steam_name or color .. " player",
        getHandTransform = function(i)
            local zone = mock_hand_zones(color)[i or 1]
            if zone == nil then return nil end
            return {position = vec(HAND_X[color], 3, zone.z), rotation = vec(0, 0, 0), scale = vec(15, 5, 6)}
        end,
        getHandObjects = function(i)
            local zone = mock_hand_zones(color)[i or 1]
            return zone and zone.objects() or {}
        end,
        getHandCount = function() return #mock_hand_zones(color) end,
        getHoldingObjects = function() return MOCK_HOLDING[color] or {} end,
        getPointerPosition = function() return vec(0, 1, 0) end,
        changeColor = function(new_color) if seated_player then seated_player.changeColor(new_color) end end,
    }
end})

-- A connected player (also what Player.getPlayers/getSpectators and XML onClick hand out).
function mock_player(steam_id, color)
    local p = {steam_id = steam_id, steam_name = "Player " .. steam_id, color = color}
    function p.changeColor(new_color) p.color = new_color end
    MOCK_PLAYERS[#MOCK_PLAYERS + 1] = p
    return p
end

---------------------------------------------------------------- misc globals
Color = {fromString = function(name) return {name = name} end}
function stringColorToRGB(name) return {name = name} end
function addHotkey() end

local function json_encode(v)
    local t = type(v)
    if t == "table" then
        if #v > 0 or next(v) == nil then
            local parts = {}
            for i = 1, #v do parts[i] = json_encode(v[i]) end
            return "[" .. table.concat(parts, ",") .. "]"
        end
        local keys = {}
        for k in pairs(v) do keys[#keys + 1] = tostring(k) end
        table.sort(keys)
        local parts = {}
        for _, k in ipairs(keys) do parts[#parts + 1] = string.format("%q", k) .. ":" .. json_encode(v[k]) end
        return "{" .. table.concat(parts, ",") .. "}"
    elseif t == "string" then
        return '"' .. v:gsub('\\', '\\\\'):gsub('"', '\\"'):gsub('\n', '\\n') .. '"'
    elseif t == "number" or t == "boolean" then
        return tostring(v)
    end
    return "null"
end

local function json_decode(s)
    local pos = 1
    local function ws() pos = s:find("[^%s]", pos) or #s + 1 end
    local value
    local function str()
        local out, i = {}, pos + 1
        while true do
            local c = s:sub(i, i)
            if c == "" then error("unterminated string") end
            if c == '"' then pos = i + 1; return table.concat(out) end
            if c == "\\" then
                local n = s:sub(i + 1, i + 1)
                out[#out + 1] = ({n = "\n", t = "\t", r = "\r"})[n] or n
                i = i + 2
            else
                out[#out + 1] = c; i = i + 1
            end
        end
    end
    function value()
        ws()
        local c = s:sub(pos, pos)
        if c == "{" then
            local obj = {}
            pos = pos + 1; ws()
            if s:sub(pos, pos) == "}" then pos = pos + 1; return obj end
            while true do
                ws(); if s:sub(pos, pos) ~= '"' then error("bad key") end
                local k = str(); ws()
                if s:sub(pos, pos) ~= ":" then error("expected :") end
                pos = pos + 1
                obj[k] = value(); ws()
                local d = s:sub(pos, pos); pos = pos + 1
                if d == "}" then return obj end
                if d ~= "," then error("expected ,") end
            end
        elseif c == "[" then
            local arr = {}
            pos = pos + 1; ws()
            if s:sub(pos, pos) == "]" then pos = pos + 1; return arr end
            while true do
                arr[#arr + 1] = value(); ws()
                local d = s:sub(pos, pos); pos = pos + 1
                if d == "]" then return arr end
                if d ~= "," then error("expected ,") end
            end
        elseif c == '"' then return str()
        elseif s:sub(pos, pos + 3) == "true" then pos = pos + 4; return true
        elseif s:sub(pos, pos + 4) == "false" then pos = pos + 5; return false
        elseif s:sub(pos, pos + 3) == "null" then pos = pos + 4; return nil
        else
            local num = s:match("^-?%d+%.?%d*[eE]?[-+]?%d*", pos)
            if not num or num == "" then error("unexpected character at " .. pos) end
            pos = pos + #num
            return tonumber(num)
        end
    end
    local result = value()
    ws()
    if pos <= #s then error("trailing characters") end
    return result
end

JSON = {encode = json_encode, decode = json_decode}

-- The Global script's own object. Object-script tests replace Global with their own fake.
Global = setmetatable({}, {__index = function(_, k)
    if k == "call" then return function(name, params) return _G[name](params) end end
    if k == "getVar" then return function(name) return _G[name] end end
    if k == "setVar" then return function(name, v) _G[name] = v end end
    return function() end
end})
self = Global

-- The Global XML UI (the global UI table of the Global script).
MOCK_UI = {attrs = {}, values = {}}
UI = {
    loading = false,
    setXml = function(x) MOCK_UI.xml = x end,
    getXml = function() return MOCK_UI.xml end,
    setAttribute = function(id, attr, value)
        MOCK_UI.attrs[id] = MOCK_UI.attrs[id] or {}
        MOCK_UI.attrs[id][attr] = value
    end,
    getAttribute = function(id, attr) return (MOCK_UI.attrs[id] or {})[attr] end,
    setValue = function(id, value) MOCK_UI.values[id] = value end,
    getValue = function(id) return MOCK_UI.values[id] end,
}

---------------------------------------------------------------- table setup
function mock_reset()
    MOCK_UI = {attrs = {}, values = {}}
    UI.loading = false
    MOCK_PLAYERS = {}
    MOCK_OBJECTS = {}
    CHAT = {}
    WAITS = {}
    MOCK_TIME = 0
    MOCK_CAST = nil
    MOCK_NO_HAND = {}
    MOCK_HANDS = {}
    MOCK_HANDS2 = {}
    MOCK_SECOND_HAND = {}
    MOCK_HOLDING = {}
    MOCK_HAND_ORDER_SWAPPED = {}
end

-- Objects that the Global script expects on the table.
function mock_table_setup()
    local t = {}
    t.surface = mock_object({guid = "c86088", name = "Dirt_table_surface", position = {0, 0.87, 0}, type = "Tile"})
    t.panel = mock_object({guid = "4e93a3", name = "Control panel"})
    t.five = mock_object({guid = "50bf9b", name = "Five second tokens", type = "Infinite", contains_name = "5 seconds"})
    t.three = mock_object({guid = "39ccc6", name = "Three Second tokens", type = "Infinite", contains_name = "3 seconds"})
    t.one = mock_object({guid = "e331d0", name = "One second tokens", type = "Infinite", contains_name = "1 second"})
    return t
end

---------------------------------------------------------------- runner hook
function mock_run_tests()
    local results = {}
    for _, t in ipairs(TESTS) do
        mock_reset()
        local okay, err = pcall(t.fn)
        results[#results + 1] = {name = t.name, ok = okay, msg = okay and "" or tostring(err)}
    end
    return json_encode(results)
end

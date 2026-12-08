-- Shared helpers for track preset boards (Rally 1, Rally 7, The Climb, Auto Tour, ISGOYTRA).
--
-- Usage in a preset script:
--   local TrackPreset = require("src/lib/track_preset")
--   TrackPreset.createButtons({ {click_function = "SS1", label = "SS1", position = {...}, ...}, ... })
--   function SS1() TrackPreset.build(SS1_TILES) end
--
-- Tile entry format: {Number = '201a', location = {x, y, z}, rotation = {0, deg, 0}}

local TrackPreset = {}

-- Defaults shared by all preset buttons; any field can be overridden per button.
local BUTTON_DEFAULTS = {
    height = 300,
    width = 600,
    scale = {0.3, 0.2, 0.3},
    font_size = 250,
    color = {0, 1, 0, 1},
}

function TrackPreset.createButtons(buttons)
    for _, params in ipairs(buttons) do
        local button = {function_owner = self}
        for key, value in pairs(BUTTON_DEFAULTS) do button[key] = value end
        for key, value in pairs(params) do button[key] = value end
        self.createButton(button)
    end
end

-- Clears the table and lays out the given tiles via the Global script.
function TrackPreset.build(tiles)
    Global.call('cleanTable')
    for _, tile in ipairs(tiles) do
        Global.call('GetTile', tile)
    end
end

return TrackPreset

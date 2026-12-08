-- Track preset board: Rally 7 (SS1-SS3).
-- Each button clears the table and lays out a fixed track (see src/lib/track_preset.lua).

local TrackPreset = require("src/lib/track_preset")

local SS1_TILES = {
    {Number = '201a',location = {-16.2, 0.87 , -0.001},   rotation = {0, 150, 0}},
    {Number = '301a',location = {16.199, 0.87 , -9.401},   rotation = {0, 150, 0}},
    {Number = '302a',location = {-13.5, 0.87 , -4.701},   rotation = {0, 150, 0}},
    {Number = '308a',location = {-5.4, 0.87 , -9.401},   rotation = {0, 30, 0}},
    {Number = '310a',location = {0, 0.87 , -9.401},   rotation = {0, 30, 0}},
    {Number = '312a',location = {2.699, 0.87 , -4.701},   rotation = {0, 210, 0}},
    {Number = '313a',location = {5.399, 0.87 , -9.401},   rotation = {0, 30, 0}},
    {Number = '315a',location = {-2.7, 0.87 , -4.701},   rotation = {0, 210, 0}},
    {Number = '320a',location = {8.099, 0.87 , -4.701},   rotation = {0, 210, 0}},
    {Number = '322a',location = {13.499, 0.87 , -4.701},   rotation = {0, 270, 0}},
    {Number = '323a',location = {-10.8, 0.87 , -9.401},   rotation = {0, 90, 0}},
    {Number = '901a',location = {-10.8, 0.87 , -0.001},   rotation = {0, 330, 0}},
    {Number = '902a',location = {-8.1, 0.87 , -14.101},   rotation = {0, 330, 0}},
    {Number = '903a',location = {10.799, 0.87 , -9.401},   rotation = {0, 330, 0}},
    {Number = '904a',location = {-8.1, 0.87 , -4.701},   rotation = {0, 330, 0}},
    {Number = '905a',location = {-5.4, 0.87 , 0},   rotation = {0, 30, 0}},
}

local SS2_TILES = {
    {Number = '201b',location = {10.799, 0.87 , -9.401},   rotation = {0, 30, 0}},
    {Number = '301a',location = {-10.801, 0.87 , -9.401},   rotation = {0, 150, 0}},
    {Number = '302a',location = {13.476, 0.87 , -4.692},   rotation = {0, 30, 0}},
    {Number = '306a',location = {-8.1, 0.87 , -4.701},   rotation = {0, 90, 0}},
    {Number = '315a',location = {-13.5, 0.87 , -4.701},   rotation = {0, 150, 0}},
    {Number = '316a',location = {-2.701, 0.87 , -4.7},   rotation = {0, 30, 0}},
    {Number = '317a',location = {16.199, 0.87 , 0},   rotation = {0, 330, 0}},
    {Number = '319a',location = {0, 0.87 , 0},   rotation = {0, 210, 0}},
    {Number = '320a',location = {8.099, 0.87 , 4.7},   rotation = {0, 210, 0}},
    {Number = '321a',location = {13.499, 0.87 , 4.7},   rotation = {0, 270, 0}},
    {Number = '324a',location = {5.395, 0.87 , 0.002},   rotation = {0, 30, 0}},
    {Number = '901b',location = {8.061, 0.87 , -4.678},   rotation = {0, 90, 0}},
    {Number = '902a',location = {-0.013, 0.87 , -9.385},   rotation = {0, 90, 0}},
    {Number = '903a',location = {-5.426, 0.87 , -9.399},   rotation = {0, 90, 0}},
    {Number = '904b',location = {10.798, 0.87 , 0},   rotation = {0, 90, 0}},
    {Number = '905a',location = {2.698, 0.87 , -4.7},   rotation = {0, 90, 0}},
}

local SS3_TILES = {
    {Number = '301a',location = {-5.359, 0.87 , -9.401},   rotation = {0, 150, 0}},
    {Number = '302a',location = {10.815, 0.87 , -0.024},   rotation = {0, 150, 0}},
    {Number = '309a',location = {-2.671, 0.87 , -4.697},   rotation = {0, 270, 0}},
    {Number = '310a',location = {-0.007, 0.87 , -0.005},   rotation = {0, 150, 0}},
    {Number = '311a',location = {-0.001, 0.87 , -9.401},   rotation = {0, 30, 0}},
    {Number = '313a',location = {-8.1, 0.87 , -4.701},   rotation = {0, 150, 0}},
    {Number = '317a',location = {5.399, 0.87 , 0},   rotation = {0, 270, 0}},
    {Number = '318a',location = {13.499, 0.87 , -4.701},   rotation = {0, 330, 0}},
    {Number = '319a',location = {8.109, 0.87 , -4.717},   rotation = {0, 90, 0}},
    {Number = '320a',location = {2.699, 0.87 , -4.701},   rotation = {0, 330, 0}},
    {Number = '901a',location = {8.099, 0.87 , 4.7},   rotation = {0, 90, 0}},
    {Number = '902a',location = {-5.4, 0.87 , 0},   rotation = {0, 90, 0}},
    {Number = '903a',location = {-10.8, 0.87 , -9.401},   rotation = {0, 90, 0}},
    {Number = '904b',location = {2.699, 0.87 , 4.7},   rotation = {0, 90, 0}},
    {Number = '905a',location = {5.399, 0.87 , -9.401},   rotation = {0, 90, 0}},
}

function onload()
    TrackPreset.createButtons({
        {click_function = "SS1", label = "SS1", position = {0.65, 0.3, -0.3}, scale = {0.4, 0.2, 0.4}},
        {click_function = "SS2", label = "SS2", position = {-0.45, 0.3, 0.2}, scale = {0.4, 0.2, 0.4}},
        {click_function = "SS3", label = "SS3", position = {0.35, 0.3, 0.71}, scale = {0.4, 0.2, 0.4}},
    })
end

function SS1() TrackPreset.build(SS1_TILES) end
function SS2() TrackPreset.build(SS2_TILES) end
function SS3() TrackPreset.build(SS3_TILES) end

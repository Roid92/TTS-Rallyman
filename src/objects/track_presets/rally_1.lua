-- Track preset board: Rally 1 (SS1-SS3).
-- Each button clears the table and lays out a fixed track (see src/lib/track_preset.lua).

local TrackPreset = require("src/lib/track_preset")

local SS1_TILES = {
    {Number = '201a',location = {13.499, 0.87 , 4.7},   rotation = {0, 270, 0}},
    {Number = '202a',location = {-0.001, 0.87 , -9.401},   rotation = {0, 30, 0}},
    {Number = '203a',location = {8.092, 0.87 , 4.674},   rotation = {0, 90, 0}},
    {Number = '205a',location = {-2.7, 0.87 , -4.701},   rotation = {0, 90, 0}},
    {Number = '208a',location = {-5.4, 0.87 , -0.001},   rotation = {0, 30, 0}},
    {Number = '210b',location = {2.7, 0.87 , -4.702},   rotation = {0, 270, 0}},
    {Number = '213a',location = {-10.8, 0.87 , 0},   rotation = {0, 150, 0}},
    {Number = '216a',location = {-2.685, 0.87 , 4.685},   rotation = {0, 210, 0}},
    {Number = '217a',location = {2.705, 0.87 , 4.676},   rotation = {0, 210, 0}},
    {Number = '219a',location = {0.009, 0.87 , -0.033},   rotation = {0, 30, 0}},
    {Number = '227a',location = {-8.1, 0.87 , -4.701},   rotation = {0, 90, 0}},
    {Number = '901a',location = {-5.4, 0.87 , -9.401},   rotation = {0, 90, 0}},
    {Number = '902a',location = {-8.1, 0.87 , 4.7},   rotation = {0, 90, 0}},
    {Number = '903a',location = {5.399, 0.87 , -9.401},   rotation = {0, 90, 0}},
    {Number = '904a',location = {8.099, 0.87 , -4.701},   rotation = {0, 90, 0}},
    {Number = '905a',location = {5.399, 0.87 , -0.002},   rotation = {0, 90, 0}},
}

local SS2_TILES = {
    {Number = '201a',location = {-13.5, 0.87 , -4.701},   rotation = {0, 90, 0}},
    {Number = '202a',location = {2.699, 0.87 , -14.101},   rotation = {0, 330, 0}},
    {Number = '203a',location = {-8.1, 0.87 , -4.701},   rotation = {0, 90, 0}},
    {Number = '205a',location = {5.399, 0.87 , -0.001},   rotation = {0, 90, 0}},
    {Number = '208a',location = {8.099, 0.87 , -4.701},   rotation = {0, 30, 0}},
    {Number = '210b',location = {5.399, 0.87 , -9.401},   rotation = {0, 330, 0}},
    {Number = '213a',location = {10.799, 0.87 , 0},   rotation = {0, 270, 0}},
    {Number = '216a',location = {2.699, 0.87 , -4.701},   rotation = {0, 150, 0}},
    {Number = '217a',location = {0, 0.87 , 0},   rotation = {0, 210, 0}},
    {Number = '219a',location = {0, 0.87 , -9.401},   rotation = {0, 150, 0}},
    {Number = '227a',location = {-2.7, 0.87 , -4.701},   rotation = {0, 30, 0}},
    {Number = '901b',location = {-5.4, 0.87 , 0},   rotation = {0, 330, 0}},
    {Number = '902a',location = {13.499, 0.87 , -4.701},   rotation = {0, 330, 0}},
    {Number = '903a',location = {-10.8, 0.87 , 0},   rotation = {0, 330, 0}},
    {Number = '904b',location = {-5.4, 0.87 , -9.401},   rotation = {0, 330, 0}},
    {Number = '905a',location = {10.799, 0.87 , -9.401},   rotation = {0, 330, 0}},
}

local SS3_TILES = {
    {Number = '202b',location = {0, 0.87 , -9.401},   rotation = {0, 210, 0}},
    {Number = '203a',location = {-5.4, 0.87 , -9.401},   rotation = {0, 210, 0}},
    {Number = '205a',location = {5.399, 0.87 , 0},   rotation = {0, 150, 0}},
    {Number = '208a',location = {2.699, 0.87 , -4.701},   rotation = {0, 210, 0}},
    {Number = '210a',location = {2.699, 0.87 , 4.7},   rotation = {0, 210, 0}},
    {Number = '213a',location = {-2.7, 0.87 , 4.7},   rotation = {0, 210, 0}},
    {Number = '216a',location = {8.099, 0.87 , -4.701},   rotation = {0, 330, 0}},
    {Number = '217a',location = {-2.7, 0.87 , -4.701},   rotation = {0, 330, 0}},
    {Number = '219a',location = {0, 0.87 , -0.001},   rotation = {0, 30, 0}},
    {Number = '227a',location = {-5.4, 0.87 , 0},   rotation = {0, 150, 0}},
    {Number = '901a',location = {-8.1, 0.87 , -4.701},   rotation = {0, 210, 0}},
    {Number = '902a',location = {10.799, 0.87 , 0},   rotation = {0, 210, 0}},
    {Number = '903a',location = {5.399, 0.87 , -9.401},   rotation = {0, 210, 0}},
    {Number = '904b',location = {0, 0.87 , 9.4},   rotation = {0, 210, 0}},
    {Number = '905a',location = {-8.1, 0.87 , 4.7},   rotation = {0, 210, 0}},
}

function onload()
    TrackPreset.createButtons({
        {click_function = "SS1", label = "SS1", position = {0.6, 0.3, -0.4}},
        {click_function = "SS2", label = "SS2", position = {0.5, 0.3, 0.5}},
        {click_function = "SS3", label = "SS3", position = {0.1, 0.3, 0.7}},
    })
end

function SS1() TrackPreset.build(SS1_TILES) end
function SS2() TrackPreset.build(SS2_TILES) end
function SS3() TrackPreset.build(SS3_TILES) end

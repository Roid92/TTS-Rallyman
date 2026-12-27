-- Global script entry point.
-- In TTS the Global script is a stub: require("src/global/main")
-- All modules below only define global functions; nothing runs until onLoad.

require("src/global/settings")
require("src/global/setup_panel")
require("src/global/gear_decks")
require("src/global/track_builder")
require("src/global/rekee_import")
require("src/global/dice_return")
require("src/global/table_buttons")
require("src/global/hands")
require("src/global/auto_time")
require("src/global/roof_gear")
require("src/global/soft_tires")
require("src/global/second_tokens")
require("src/global/dice_button")
require("src/global/hotkeys_dice")
require("src/global/player_boxes")
require("src/global/stage_times")
require("src/global/tile_bags")
require("src/global/utils")
require("src/global/rate_reminder")

-- onLoad function sets up the button panel, input and loads required bags
function onLoad(save_state)
    local saved = game_state_decode(save_state)
    settings_load_table(saved.settings)
    clean_table_right_click_overide = false --- Default is false. When true, right clicking "Clean table button" will only unlock tiles.
    scandebug = false -- When true, Physics.cast rays are drawn in game (for testing ray_scan).
    broadcast_tint = "White" -- the colour of every on-screen message from the scripts
    gear_return_positions ={ --Starting position for Gear Decks
        Gear1={pos={-5.428, 0.89, -22.83}, color = {0.259, 0.678, 0.294}, relpos= {-0.056, -0.118, 0.235}},
        Gear2={pos={-3.117, 0.89, -22.83}, color = {0.753, 0.843, 0.192}, relpos= {-0.033, -0.147, 0.235}},
        Gear3={pos={-0.808, 0.89, -22.83}, color = {0.898, 0.761, 0.169}, relpos= {-0.009, -0.175, 0.235}},
        Gear4={pos={ 1.503, 0.89, -22.83}, color = {0.925, 0.604, 0.133}, relpos= { 0.015, -0.195, 0.235}},
        Gear5={pos={ 3.813, 0.89, -22.83}, color = {0.867, 0.349, 0.161}, relpos= { 0.039, -0.224, 0.235}},
        Gear6={pos={ 6.122, 0.89, -22.83}, color = {0.824, 0.157, 0.156}, relpos= { 0.063, -0.195, 0.235}},
    }

    -- get required bags by GUID
    coreGame = getObjectFromGUID("f87580") -- CoreGame
    onehundretten = getObjectFromGUID("a760ed") -- Expansion 110%
    theclimb = getObjectFromGUID("c11c98") -- Expansion The Climb
    rx = getObjectFromGUID("2077ac") -- Expansion RX
    copilot = getObjectFromGUID("c45959") -- Expansion Copilot

    single_tile_spawn_pos = {-37.80, 5, 0} -- default tile spawn location for signle tiles.
    gButtonPanel_buttons_onload() --Setup GButtonPanel and
    hotkey_onload()
    stage_times_onload() -- before the time displays: they refresh the panel once its UI has loaded
    player_box_onload()
    player_times_load(saved.times)
    auto_time_onload()
    roof_gear_onload()
    soft_tires_onload()
    randomize_decks_onload()
    dice_button_onload()
    rate_reminder_onload()

    printToAll("------------------------ \nRallyman: DIRT\n------------------------",broadcast_tint)
end

-- Saved with the game; restored by onLoad(save_state).
function onSave()
    return JSON.encode({settings = settings_state(), times = player_times_state()})
end

-- target: WRC by Roid.695c75.lua
-- Every on-screen message from the scripts is white.

test("wrc_loading_message_is_white", function()
    mock_reset()
    Global = {call = function() end}
    self = mock_object({guid = "695c75", name = "WRC by Roid"})
    if onLoad then onLoad() end
    loadSelectedTrack({color = "Red"})
    eq(last_chat().color, "White")
end)

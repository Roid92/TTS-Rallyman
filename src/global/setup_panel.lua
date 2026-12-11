-- Setup panel: tile number input, Clean Table button, Rekee.net import field.
-- Part of the Global script (loaded via require from src/global/main.lua).

function gButtonPanel_buttons_onload()
    local gButtonPanel, input, button, input2
    -- Panel with setup buttons
    math.randomseed(os.time())
    -- get the button panel object by GUID
    gButtonPanel = getObjectFromGUID("4e93a3")
    -- create input field for tile number
    input = {}
    input.input_function = "input_func"
    input.function_owner = self
    input.label = "Tile No."
    input.alignment = 3
    input.position = {0.25, 0.5, -0.3}
    input.width = 1300
    input.scale = {0.15, 0.2, 0.3}
    input.height = 300
    input.font_size = 250
    input.tooltip = "Type tile number like '205a' into this field."

    gButtonPanel.createInput(input)

    -- create button to clean table
    button = {}
    button.click_function = "cleanTable"
    button.function_owner = self
    button.label = "Clean Table"
    button.alignment = 3
    button.position = {0.25, 0.5, 0.4}
    button.width = 1300
    button.scale = {0.15, 0.2, 0.3}
    button.height = 300
    button.font_size = 250
    button.tooltip = "Click to remove all tiles from the map."

    gButtonPanel.createButton(button)

    ----- input_rekee field
    input2 = {}
    input2.input_function = "input_rekee"
    input2.function_owner = self
    input2.label = "Paste Rekee Text\ninto this field."
    input2.alignment = 3
    input2.position = {-0.25, 0.5, -0.1}
    input2.width = 1300
    input2.scale = {0.15, 0.2, 0.3}
    input2.height = 1000
    input2.font_size = 70
    input2.tooltip = "Paste text from Rekee.net download file into this field.\n\nCreate track. Download file (rtg). Copy & Paste contents of file into this field."
    gButtonPanel.createInput(input2)

    -- create label for Rekee.net import.
    button = {}
    button.click_function = "nulfunc"
    button.function_owner = self
    button.label = "Import\nRekee.net"
    button.alignment = 3
    button.position = {-0.25, 0.5, 0.3}
    button.width = 0
    button.scale = {0.15, 0.2, 0.3}
    button.height = 0
    button.font_size = 250
    button.tooltip = "Paste text into field above."
    gButtonPanel.createButton(button)
end

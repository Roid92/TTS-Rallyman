-- AutoTour 1 SS3
function onload()
    createButtons()
end

function createButtons()
    self.createButton({
        click_function = "SS3",
        function_owner = self,
        position = {0.2, 0.3, 0.6},
        height = 300,
        width = 600,
        scale = {0.3, 0.2, 0.3},
        font_size = 250,
        color = {0, 1, 0, 1},
        label = "SS3"
    })
end

function SS3()
    Global.call('cleanTable')
    TileList = {
      {Number = '202b',location = {-0.031, 0.87 , -0.015},   rotation = {0, 330, 0}},
      {Number = '203b',location = {-8.102, 0.87 , -4.701},   rotation = {0, 270, 0}},
      {Number = '212b',location = {5.399, 0.87 , -9.401},   rotation = {0, 30, 0}},
      {Number = '215b',location = {-2.725, 0.87 , -4.726},   rotation = {0, 270, 0}},
      {Number = '410b',location = {8.099, 0.87 , -4.701},   rotation = {0, 270, 0}},
      {Number = '414b',location = {2.699, 0.87 , -4.701},   rotation = {0, 150, 0}},
      {Number = '901a',location = {2.699, 0.87 , 4.7},   rotation = {0, 150, 0}},
      {Number = '902b',location = {-2.7, 0.87 , 4.7},   rotation = {0, 150, 0}},
      {Number = '903a',location = {5.399, 0.87 , 0},   rotation = {0, 150, 0}},
      {Number = '904a',location = {-5.402, 0.87 , -0.001},   rotation = {0, 90, 0}},
      {Number = '905a',location = {10.799, 0.87 , -9.401},   rotation = {0, 150, 0}},
    }

    for _, Tile in ipairs(TileList) do
        Global.call('GetTile', Tile)
    end
end
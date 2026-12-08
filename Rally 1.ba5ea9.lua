--Rally 1
function onload()
    createButtons()
end

function createButtons()
    self.createButton({
        click_function = "SS1",
        function_owner = self,
        position = {0.6, 0.3, -0.4},
        height = 300,
        width = 600,
        scale = {0.3, 0.2, 0.3},
        font_size = 250,
        color = {0, 1, 0, 1},
        label = "SS1"
    })
    self.createButton({
        click_function = "SS2",
        function_owner = self,
        position = {0.5, 0.3, 0.5},
        height = 300,
        width = 600,
        scale = {0.3, 0.2, 0.3},
        font_size = 250,
        color = {0, 1, 0, 1},
        label = "SS2"
    })
    self.createButton({
        click_function = "SS3",
        function_owner = self,
        position = {0.1, 0.3, 0.7},
        height = 300,
        width = 600,
        scale = {0.3, 0.2, 0.3},
        font_size = 250,
        color = {0, 1, 0, 1},
        label = "SS3"
    })

end

function SS1()
    Global.call('cleanTable')
    TileList = {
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
    for _, Tile in ipairs(TileList) do
        Global.call('GetTile', Tile)
    end
end

function SS2()
    Global.call('cleanTable')
    TileList = {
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
    for _, Tile in ipairs(TileList) do
        Global.call('GetTile', Tile)
    end
end

function SS3()
    Global.call('cleanTable')
    TileList = {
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
    for _, Tile in ipairs(TileList) do
        Global.call('GetTile', Tile)
    end
end
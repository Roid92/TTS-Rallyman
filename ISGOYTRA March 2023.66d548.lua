-- Rally 1
function onload()
    createButtons()
end

function createButtons()
    self.createButton({
        click_function = "all",
        function_owner = self,
        position = {0.3, 0.3, -0.8},
        height = 300,
        width = 600,
        scale = {0.3, 0.2, 0.3},
        font_size = 250,
        color = {0, 1, 0, 1},
        label = "All"
    })
    self.createButton({
        click_function = "SS1",
        function_owner = self,
        position = {-0.9, 0.3, 0.6},
        height = 300,
        width = 800,
        scale = {0.3, 0.2, 0.3},
        font_size = 250,
        color = {0, 1, 0, 1},
        label = "Stage 1"
    })
    self.createButton({
        click_function = "SS2",
        function_owner = self,
        position = {-0.9, 0.3, 0.8},
        height = 300,
        width = 800,
        scale = {0.3, 0.2, 0.3},
        font_size = 250,
        color = {0, 1, 0, 1},
        label = "Stage 2"
    })
    self.createButton({
        click_function = "SS3",
        function_owner = self,
        position = {0.3, 0.3, 0.6},
        height = 300,
        width = 800,
        scale = {0.3, 0.2, 0.3},
        font_size = 250,
        color = {0, 1, 0, 1},
        label = "Stage 3"
    })
    self.createButton({
        click_function = "SS4",
        function_owner = self,
        position = {0.3, 0.3, 0.8},
        height = 300,
        width = 800,
        scale = {0.3, 0.2, 0.3},
        font_size = 250,
        color = {0, 1, 0, 1},
        label = "Stage 4"
    })

end

function all()
    Global.call('cleanTable')
    TileList = {
      {Number = '202b',location = {-8.101, 0.87 , -14.103},   rotation = {0, 210, 0}},
      {Number = '203a',location = {5.376, 0.87 , 9.397},   rotation = {0, 150, 0}},
      {Number = '204b',location = {-8.101, 0.87 , 14.101},   rotation = {0, 210, 0}},
      {Number = '207b',location = {-2.7, 0.87 , 4.7},   rotation = {0, 210, 0}},
      {Number = '208b',location = {-10.8, 0.87 , 9.4},   rotation = {0, 150, 0}},
      {Number = '209a',location = {-5.401, 0.87 , 18.801},   rotation = {0, 210, 0}},
      {Number = '210a',location = {-2.727, 0.87 , 14.104},   rotation = {0, 150, 0}},
      {Number = '215a',location = {5.399, 0.87 , -9.401},   rotation = {0, 270, 0}},
      {Number = '217a',location = {-0.03, 0.87 , 18.802},   rotation = {0, 270, 0}},
      {Number = '218a',location = {2.699, 0.87 , -4.701},   rotation = {0, 210, 0}},
      {Number = '219a',location = {8.098, 0.87 , -4.701},   rotation = {0, 330, 0}},
      {Number = '221a',location = {-0.002, 0.87 , 9.399},   rotation = {0, 330, 0}},
      {Number = '223a',location = {-8.1, 0.87 , 4.7},   rotation = {0, 330, 0}},
      {Number = '224a',location = {-10.8, 0.87 , 0},   rotation = {0, 150, 0}},
      {Number = '226b',location = {10.774, 0.87 , -0.018},   rotation = {0, 330, 0}},
      {Number = '229b',location = {5.398, 0.87 , -0.001},   rotation = {0, 150, 0}},
      {Number = '230a',location = {13.499, 0.87 , -4.701},   rotation = {0, 330, 0}},
      {Number = '231b',location = {-5.4, 0.87 , 0},   rotation = {0, 210, 0}},
      {Number = '232b',location = {10.799, 0.87 , -9.401},   rotation = {0, 30, 0}},
      {Number = '402b',location = {2.689, 0.87 , 14.094},   rotation = {0, 150, 0}},
      {Number = '403b',location = {0, 0.87 , -9.401},   rotation = {0, 270, 0}},
      {Number = '404b',location = {-8.1, 0.87 , -4.701},   rotation = {0, 150, 0}},
      {Number = '405b',location = {8.087, 0.87 , 4.688},   rotation = {0, 330, 0}},
      {Number = '415b',location = {-5.418, 0.87 , -9.422},   rotation = {0, 210, 0}},
    }
    for _, Tile in ipairs(TileList) do
        Global.call('GetTile', Tile)
    end
end

function SS1()
    Global.call('cleanTable')
    TileList = {
      {Number = '202b',location = {-8.1, 0.87 , -14.102},   rotation = {0, 210, 0}},
      {Number = '203a',location = {5.399, 0.87 , 9.4},   rotation = {0, 150, 0}},
      {Number = '204b',location = {-8.1, 0.87 , 14.1},   rotation = {0, 210, 0}},
      {Number = '208b',location = {-10.8, 0.87 , 9.4},   rotation = {0, 150, 0}},
      {Number = '209a',location = {-5.401, 0.87 , 18.801},   rotation = {0, 210, 0}},
      {Number = '217a',location = {-0.031, 0.87 , 18.8},   rotation = {0, 270, 0}},
      {Number = '223a',location = {-8.1, 0.87 , 4.7},   rotation = {0, 330, 0}},
      {Number = '224a',location = {-10.8, 0.87 , 0},   rotation = {0, 150, 0}},
      {Number = '402b',location = {2.699, 0.87 , 14.1},   rotation = {0, 150, 0}},
      {Number = '404b',location = {-8.1, 0.87 , -4.701},   rotation = {0, 150, 0}},
      {Number = '415b',location = {-5.421, 0.87 , -9.423},   rotation = {0, 210, 0}},
    }
    for _, Tile in ipairs(TileList) do
        Global.call('GetTile', Tile)
    end
end

function SS2()
    Global.call('cleanTable')
    TileList = {
      {Number = '202b',location = {-8.101, 0.87 , -14.102},   rotation = {0, 210, 0}},
      {Number = '203a',location = {5.497, 0.87 , 9.375},   rotation = {0, 150, 0}},
      {Number = '207b',location = {-2.705, 0.87 , 4.697},   rotation = {0, 210, 0}},
      {Number = '210a',location = {-2.842, 0.87 , 14.165},   rotation = {0, 150, 0}},
      {Number = '221a',location = {0.003, 0.87 , 9.394},   rotation = {0, 330, 0}},
      {Number = '231b',location = {-5.4, 0.87 , -0.001},   rotation = {0, 210, 0}},
      {Number = '402b',location = {2.63, 0.87 , 14.038},   rotation = {0, 150, 0}},
      {Number = '404b',location = {-8.1, 0.87 , -4.701},   rotation = {0, 150, 0}},
      {Number = '415b',location = {-5.417, 0.87 , -9.434},   rotation = {0, 210, 0}},
    }
    for _, Tile in ipairs(TileList) do
        Global.call('GetTile', Tile)
    end
end

function SS3()
    Global.call('cleanTable')
    TileList = {
      {Number = '202b',location = {-8.101, 0.87 , -14.103},   rotation = {0, 210, 0}},
      {Number = '203a',location = {5.399, 0.87 , 9.4},   rotation = {0, 150, 0}},
      {Number = '218a',location = {2.699, 0.87 , -4.701},   rotation = {0, 210, 0}},
      {Number = '219a',location = {8.099, 0.87 , -4.701},   rotation = {0, 330, 0}},
      {Number = '229b',location = {5.399, 0.87 , -0.001},   rotation = {0, 150, 0}},
      {Number = '403b',location = {-0.001, 0.87 , -9.401},   rotation = {0, 270, 0}},
      {Number = '405b',location = {8.085, 0.87 , 4.669},   rotation = {0, 330, 0}},
      {Number = '415b',location = {-5.416, 0.87 , -9.435},   rotation = {0, 210, 0}},
    }
    for _, Tile in ipairs(TileList) do
        Global.call('GetTile', Tile)
    end
end

function SS4()
    Global.call('cleanTable')
    TileList = {
      {Number = '202b',location = {-8.101, 0.87 , -14.102},   rotation = {0, 210, 0}},
      {Number = '203a',location = {5.399, 0.87 , 9.4},   rotation = {0, 150, 0}},
      {Number = '215a',location = {5.399, 0.87 , -9.401},   rotation = {0, 270, 0}},
      {Number = '226b',location = {10.808, 0.87 , -0.018},   rotation = {0, 330, 0}},
      {Number = '230a',location = {13.499, 0.87 , -4.702},   rotation = {0, 330, 0}},
      {Number = '232b',location = {10.799, 0.87 , -9.401},   rotation = {0, 30, 0}},
      {Number = '403b',location = {-0.001, 0.87 , -9.401},   rotation = {0, 270, 0}},
      {Number = '405b',location = {8.099, 0.87 , 4.7},   rotation = {0, 330, 0}},
      {Number = '415b',location = {-5.408, 0.87 , -9.419},   rotation = {0, 210, 0}},
    }
    for _, Tile in ipairs(TileList) do
        Global.call('GetTile', Tile)
    end
end
--Rally 7
function onload()
    createButtons()
end

function createButtons()
    self.createButton({
        click_function = 'SS1',
        function_owner = self,
        position = {0.65, 0.3, -0.3},
        height = 300,
        width = 600,
        scale = {0.4, 0.2, 0.4},
        font_size = 250,
        color = {0, 1, 0, 1},
        label = 'SS1'
    })
    self.createButton({
        click_function = 'SS2',
        function_owner = self,
        position = {-0.45, 0.3, 0.2},
        height = 300,
        width = 600,
        scale = {0.4, 0.2, 0.4},
        font_size = 250,
        color = {0, 1, 0, 1},
        label = 'SS2'
    })
    self.createButton({
        click_function = 'SS3',
        function_owner = self,
        position = {0.35, 0.3, 0.71},
        height = 300,
        width = 600,
        scale = {0.4, 0.2, 0.4},
        font_size = 250,
        color = {0, 1, 0, 1},
        label = 'SS3'
    })
end

function SS1()
    Global.call('cleanTable')
    TileList = {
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
    for _, Tile in ipairs(TileList) do
        Global.call('GetTile', Tile)
    end
end

function SS2()
    Global.call('cleanTable')
    TileList = {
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
    for _, Tile in ipairs(TileList) do
        Global.call('GetTile', Tile)
    end
end

function SS3()
    Global.call('cleanTable')
    TileList = {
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
    for _, Tile in ipairs(TileList) do
        Global.call('GetTile', Tile)
    end
end
-- Rally - The Climb
function onload()
    createButtons()
end

function createButtons()
    self.createButton({
        click_function = 'SS1',
        function_owner = self,
        position = {0.65, 0.3, -0.2},
        height = 200,
        width = 700,
        scale = {0.5, 0.5, 0.5},
        font_size = 200,
        color = {0, 1, 0, 1},
        label = 'CLIMB 1'
    })
    self.createButton({
        click_function = 'SS2',
        function_owner = self,
        position = {-0.3, 0.3, 0.7},
        height = 200,
        width = 700,
        scale = {0.5, 0.5, 0.5},
        font_size = 200,
        color = {0, 1, 0, 1},
        label = 'CLIMB 2'
    })
end

function SS1()
    Global.call('cleanTable')
    TileList = {
      {Number = '202a',location = {-8.1, 0.87 , -14.101},   rotation = {0, 210, 0}},
      {Number = '203a',location = {5.4, 0.87 , 18.801},   rotation = {0, 210, 0}},
      {Number = '209a',location = {-5.4, 0.87 , -9.401},   rotation = {0, 330, 0}},
      {Number = '213a',location = {8.099, 0.87 , 4.7},   rotation = {0, 330, 0}},
      {Number = '214a',location = {-5.4, 0.87 , -0.001},   rotation = {0, 30, 0}},
      {Number = '215a',location = {2.705, 0.87 , 4.722},   rotation = {0, 90, 0}},
      {Number = '217a',location = {-2.7, 0.87 , 4.7},   rotation = {0, 210, 0}},
      {Number = '218a',location = {2.708, 0.87 , 14.127},   rotation = {0, 150, 0}},
      {Number = '418b',location = {5.4, 0.87 , 9.401},   rotation = {0, 150, 0}},
      {Number = '419b',location = {-8.1, 0.87 , -4.701},   rotation = {0, 150, 0}},
      {Number = '901a',location = {10.799, 0.87 , 18.801},   rotation = {0, 90, 0}},
      {Number = '902a',location = {0.03, 0.87 , 0.008},   rotation = {0, 90, 0}},
      {Number = '903a',location = {8.099, 0.87 , 14.1},   rotation = {0, 90, 0}},
      {Number = '904a',location = {-8.1, 0.87 , 4.7},   rotation = {0, 90, 0}},
      {Number = '905a',location = {-0.001, 0.87 , 9.4},   rotation = {0, 90, 0}},
    }
    for _, Tile in ipairs(TileList) do
        Global.call('GetTile', Tile)
    end
end

function SS2()
    Global.call('cleanTable')
    TileList = {
      {Number = '301a',location = {-16.2, 0.87 , -9.401},   rotation = {0, 150, 0}},
      {Number = '302a',location = {21.598, 0.87 , 0},   rotation = {0, 330, 0}},
      {Number = '305a',location = {-2.707, 0.87 , -4.734},   rotation = {0, 90, 0}},
      {Number = '310a',location = {5.399, 0.87 , -0.001},   rotation = {0, 150, 0}},
      {Number = '311a',location = {-8.099, 0.87 , -4.718},   rotation = {0, 150, 0}},
      {Number = '312a',location = {8.099, 0.87 , -4.701},   rotation = {0, 330, 0}},
      {Number = '313a',location = {-13.5, 0.87 , -14.101},   rotation = {0, 30, 0}},
      {Number = '318a',location = {-5.4, 0.87 , -9.403},   rotation = {0, 330, 0}},
      {Number = '319a',location = {13.499, 0.87 , 4.7},   rotation = {0, 210, 0}},
      {Number = '320a',location = {18.898, 0.87 , 4.7},   rotation = {0, 270, 0}},
      {Number = '325a',location = {2.691, 0.87 , -4.725},   rotation = {0, 270, 0}},
      {Number = '326a',location = {-10.8, 0.87 , -9.401},   rotation = {0, 210, 0}},
      {Number = '419a',location = {10.814, 0.87 , -0.03},   rotation = {0, 30, 0}},
      {Number = '901b',location = {18.888, 0.87 , -4.697},   rotation = {0, 330, 0}},
      {Number = '902a',location = {13.497, 0.87 , -4.708},   rotation = {0, 90, 0}},
      {Number = '903a',location = {16.216, 0.87 , -0.065},   rotation = {0, 90, 0}},
      {Number = '904b',location = {-0.001, 0.87 , 0},   rotation = {0, 210, 0}},
      {Number = '905a',location = {-0.001, 0.87 , -9.402},   rotation = {0, 90, 0}},
    }

    for _, Tile in ipairs(TileList) do
        Global.call('GetTile', Tile)
    end
end
local ingredients = {}
local i = ingredients

--[[
ingredients can be affected when used as:

    - dry (-5 water, +5 fire, -1 air),
    - grind (-10 air, +1 fire, +5 earth),
    - boil (5 air, -10 earth, +5 water, +2 fire),
    - wet (+5 water, -5 fire)
]]

i.goblin_ear = {
    name = "goblin ear",
    source = "items/goblin_ear.png",
    info = {
        "Standard ingredient"
    },
    
    fire = 2,
    air = 5,
    earth = 1,
    
    dry = {
        air = 5
    },
    boil = {
        earth = 4,
    }
}

i.goop = {
    name = "goop",
    
    info = {
        "Anti airing agent"
    },
    
    source = "items/goop.png",
    fire = 1,
    air = -3,
    earth = 5,
    
    also_dry = {
        earth = 10
    }
}

i.bat_wings = {
    name = "bat wings",
    
    fire = 3,
    air = 10,
    earth = -5,
    
}

i.bat_spleen = {
    name = "bat spleen",
    
    fire = 6,
    air = 5,
    earth = 5,
    water = 5
}


return ingredients
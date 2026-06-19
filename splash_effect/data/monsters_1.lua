local monsters = {}
local m = monsters

--[[
    health = 22
    strength = 1
    accuracy = 7
    speed = 3
    defense = 3
]]

m.goblin = {
    name = "Goblin",
    anim = "creatures/goblin",
    frameDelay = .3,
    facing = 1,
    sound = "boar",
    loot = {"goblin_ear"},
    
    attacks = {"tackle"},
    behaviors = {"flexer"},
    
    stats = {
        health = {2},--5,8},
        strength = 1,
        accuracy = 6,
        speed = 2,
        defense = 1
    }
}



m.slime = {
    name = "Slime",
    source = "creatures/slime.png",
    frameDelay = .3,
    facing = 1,
    
    attacks = {"tackle"},
    behaviors = {"simple"},
    loot = {"goop"},
    stats = {
        health = {2,3},
        strength = 1,
        accuracy = 4,
        speed = 5,
        defense = 1
    },
    flip = -1,
}

m.goblin_conjurer = {
    name = "Goblin conjurer",
    sound = "eye",
    anim = "creatures/goblin_conjurer",
    frameDelay = .3,
    facing = 1,
    
    attacks = {"tackle"},
    behaviors = {"conjurer"},
    loot = {"slime","goblin_ear"},
    stats = {
        health = {4,6},
        strength = 1,
        accuracy = y,
        speed = 2,
        defense = 1
    }
}

m.goop = {
    name = "Goop",
    sound = "goop",
    anim = "creatures/goop",
    frameDelay = .3,
    facing = 1,
    
    attacks = {"tackle"},
    behaviors = {"conjurer"},
    loot = {"slime","goblin_ear"},
    stats = {
        health = {10,20},
        strength = 3,
        accuracy = 4,
        speed = 2,
        defense = 1
    }
}
return monsters
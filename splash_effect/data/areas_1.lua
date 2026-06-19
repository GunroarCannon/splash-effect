local areas = {}
local a = areas

a.area_1 = {
    spawn = {
        {"slime","slime"},
        {false,false,false,"slime"},
        {"pot"}
    },
    next = "area_2",
}

a.area_2 = {
    spawn = {
        {"goblin","goblin","slime"},
        {"slime","slime","slime"},
        {false, "slime", "goblin"},
        {false, false, "pot", false, "flame"}
    },
    next = "area_3"
}

a.area_3 = {
    spawn = {
        {"goblin","goblin","slime"},
        {"slime","slime","slime"},
        {false, "slime", "goblin"},
        {"slime","slime","slime"},
        {false, "fire", "pot"}
    },
    next = "area_4"
}

a.area_4 = {
    spawn = {
        {"goblin","goblin","slime"},
        {"slime","slime","slime"},
        {"goblin_conjurer"},
        {false, "slime", "goblin_conjurer"},
    },
    next = "area_5"
}


a.area_5 = {
    spawn = {
        {"goop"},--"goblin","goblin","slime"},
        {"slime","slime","slime"},
        {"goblin_conjurer"},
        {false, "slime", "goblin_conjurer"},
    },
    next = "area_1"
}





return areas
local req = function(n)
    return require_and_sign(string.format("splash_effect.%s",n))
end


req "sets"

music = req "data.music"

potions = {}

local potion_req = {
    "data.potions_1"
}

for _, x in ipairs(potion_req) do
    lume.update(potions, req(x))
end

ingredients = {}

local ingredients_req = {
    "data.ingredients_1"
}

for _, x in ipairs(ingredients_req) do
    lume.update(ingredients, req(x))
end

monsters = {}

local monsters_req = {
    "data.monsters_1"
}

for _, x in ipairs(monsters_req) do
    lume.update(monsters, req(x))
end

areas = {}

local areas_req = {
    "data.areas_1"
}

for _, x in ipairs(areas_req) do
    lume.update(areas, req(x))
end

attacks = {}

local attacks_req = {
    "data.attacks_1"
}

for _, x in ipairs(attacks_req) do
    lume.update(attacks, req(x))
end

behaviors = {}

local behaviors_req = {
    "data.behaviors_1"
}

for _, x in ipairs(behaviors_req) do
    lume.update(behaviors, req(x))
end

help = {}

help[1] = 
{"Endure the Dungeons of Doom with your potions.",
"Grind, dry, wet, and boil ingredients when possible.",
"Throw things potions. Throw potions themselves.",
"Combine them and escape."
}
help[2] = 
{"Click on the top right arrow to bring out items.",
"Select a creature on the dungeon and press attack to...",
"err..",
"attack.",
"You can move on when there are no more enemies."
}
help[3] = {"Play the Game!","...","Please."}

dcolors = {
    water = {22/255, 184/255, 238/255},
    fire = {239/255, 58/255, 12/255},
    blood = {155/255, 26/255, 10/255},
    dirt = {119/255, 52/255, 33/255},
    poop = {114/255, 69/255, 19/255},
    lightbrown = {239/255, 183/255, 117/255},
    darkgreen = {57/255, 87/255, 28/255},
    lightgreen = {101/255, 180/255, 25/255},
    orange = {239/255, 105/255, 47/255},
    yellow = {238/255, 238/255, 0},
    purple = {180/255, 2/255, 206/255},
    darkpurple = {111/255, 8/255, 124/255},
    blue = {26/255, 62/255, 218/255}
}

return {
    monsters = monsters,
    ingredients = ingredients,
    potions = potions,
    colors = dcolors,
    attacks = attacks,
    areas = areas,
    behaviors = behaviors,
    help = help,
    sets = sets,
    music = music
}
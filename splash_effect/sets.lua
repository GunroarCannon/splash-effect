Set = Entity:extend("Set")

function Set:create(k)
    Entity.create(self, k)
    self.w = 100/540*300*.5
    self.h = 150/540*300*.5
    self:set_box()
    self:offset(self.w/2,0)
    self:center()
    self:offset(self.w)
    self.info = self.info or k.info
    self.color = k.color
    self.static=true
    self.effects = {}
    
    self.depth = DEPTHS.CREATURES-.1
    self.set = k.set or error()
    for x, s in pairs(k.set or {}) do
        self.room[x] = s
    end
end

sets = {}

sets.pot = {
    anim = "setpieces/pot",
    name = "pot",
    set = {
        canWet = true,
        canBoil = true
    },
    info = "A pot on fire. (Allows boiling and wetting)"
}

sets.rock = {
    source = "setpieces/rock_1.png",
    name = "rock",
    set = {
        canGrind = true
    },
    info = "A smooth rock. (Allows grinding)",
    postMake = function(self)
        if math.random()<10 then
            self.info = "A bunch of rocks...right? (Allows grinding)"
            self.source = "setpieces/rocks_b.png"
            self.joke = 1
            self.name = "rock?"
        end
    end
}


sets.flame = {
    anim = "setpieces/flame",
    name = "flame",
    set = {
        canDry = true,
    },
    info = "A wild flame. (Allows drying)"
}

return sets
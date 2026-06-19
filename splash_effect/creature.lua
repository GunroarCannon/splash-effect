local Creature = Entity:extend("Creature")
--[[
remove dead creatures from site
add ingredients
add monsters
add music and sounds
make creatures die on effects
fix burn effect
fix spread
add setpieces (grind, etc on certain places)
add tap to play
change color for grind effects
super boss
loop game
super dupa boss
elite enemies
mutated normal enemies
more potions
drink button
]]

function Creature:create(k)
    love.graphics.setDefaultFilter("nearest", "nearest")
    
    Entity.create(self, k)
    self.isEntity = true
    
    if not k.noThe then
        self.name = "The "..self.name
    end
    
    local stats = k.stats or k
    self._stats = Stats:new({
        health = getValue(stats.health or 10),
        strength = getValue(stats.strength or 2),
        accuracy = getValue(stats.accuracy or 8),
        speed = getValue(stats.speed or 1),
        defense = getValue(stats.defense or 3),
        flammable = getValue(stats.flammable or 0)
    }, self)
    
    self.base = lume.copy(self.stats)
    
    self.w = 100/540*300
    self.h = 150/540*300
    self:set_box()
    self:offset(self.w/2,0)
    self.loot = k.loot
    self.sound = getValue(k.sound or "slime")
    self.behavior = getValue(k.behaviors or "simple")
    self.secondBehavior = getValue(k.secondBehavior)
    
    self.attacks = k.attacks or {}
    
    self.totalHealth = self.stats.health
    self.turnTimer = Chrono()
    self.static = true
    
    self.effects = {}
    
    self.baseAction = k.action or "thinking"
    self.action = getValue(self.baseAction)
    
    self.loot = k.loot or {}
    self.flip = k.flip or 1
    
    self.effectsn = {}
    
    if k.postMake then
        k.postMake(self)
    end
    
    
    love.graphics.setDefaultFilter("linear", "linear")
end

function Creature:setFire(from,e)
    self.on_fire = self.stats.flammable
    
    if self.fire then return end
    
    from = from or {}
    
    local obj = toybox.NewBaseObject{solid=false, static=true,x=self.x,y=self.y,w=self.w,h=self.h}
    obj:attach_parent(self)
    obj:center()
    obj:offset(obj.offset_x,obj.h/8)
    obj.depth = self.depth+.1
    obj.image_alpha = 1
    self.color = colors.yellow
    obj.sprite=toybox.new_sprite(obj, {
        animations = { idle={
            delay = .25,
            source = "setpieces/flame",
            useImages = true,
            mode = "loop",
        }}
    })
    self:play_sound("flame")
    self.room:displayText(string.format("%s caught fire.",self.name),1)
    
    self.on_fire = self.stats.flammable+1
    self.stats.flammable = self.stats.flammable+1
    self.fire = obj
    
    if not self.burning then
        self:addEffect(lume.copy(potions.burning.effect),
            data.colors[potions.burning.colors] or colors[potions.burning.color])
    end
    
    if true then
        local tile = self.tile
        for __, _ in ipairs({{-1,0},{1,0},{0,1},{0,-1}}) do
                local rx = _[1]
                local ry = _[2]
                local new = self.room.tiles[tile._x+rx] and self.room.tiles[tile._x][tile._y+ry]
                if new and not from[new] and new.data.creature and new.data.creature.stats.flammable>=(e.spark) then
                    from[self.tile] = true
                    new.data.creature:setFire(from,e)
                end
        end
    end
end

function Creature:removeFire()
    if not self.fire then return end
    
    self.fire:destroy()
    self.fire = nil
end

function Creature:healthPercentage()
    return math.floor((self.stats.health/self.totalHealth)*100)
end

function Creature:on_collide()
end

function Creature:getAttacked(att, obj)
    att = (obj.stats.strength/self.stats.defense)*att
    self.stats.health = self.stats.health - att
    --self.room:smallShake()
    
    if self.stats.health <= 0 then
        table.insert(self.room.dead , self)
    end
end

function Creature:addEffect (e, color, inc)
    local ef = (e[1] and e.inc and e.times and e) or {e, e.lasts or 1, color, e.spread, e.wither ~= false or false, times=e.lasts or 1,inc=inc or 1,from={},spreadTo={}}
    ef[6] = lume.copy(ef)
    ef[6][4] = (ef[4] and ef[4]/2)
    self.effectsn[ef[1].name] = (self.effectsn[ef[1].name] or 0)+1
    if ef[1].gas then
        local g = ef[1].gas
        
        ef.gas = Gas:new({x=self.x,y=self.y+self.tile.h/2,w=self.tile.w,h=self.h,color=data.colors[g] or colors[g] or g})
        ef.gas.creature = self
    end
    self.effects[#self.effects+1] = ef
    
    local obj = self
    if color then
        local c = {1,1,1}--lume.copy(getColor(obj.color or {1,1,1,1}))
        for x = 1,4 do
            c[x] = ((c[x] or 1)+ (getColor(color)[x] or 0))/2
        end 
        obj.color = c
        c[4] = 1
    end
    
    if self.stats.flammable>=(e.spark or math.huge) then
        self:setFire({},e)
    end
    
    
    return ef
end

function Creature:startNewTurn()
    local t = {}
    self.burning = false
    for i = 1, #self.effects do
        local ef = self.effects[i]
        if ef then
            if ef[1].once and not ef.done then
                self:playEffect(ef[1],1)
                ef.done = 1
            elseif not ef[1].once then
                self:playEffect(ef[1], 1)
            end
            
            if ef[1].name == "burning" then
                self.burning=true
            end
            
            t[#t+1] = string.format("%s %s affected by %s",self.name,self.is or "is",ef[1].name)
            if (self.on_fire or 0)>0 and ef[1].name=="burning" then
            else
                ef[2] = ef[2] - 1
            end
            if ef[2] == 0 then
                lume.remove(self.effects, ef)
                t[#t+1] = string.format("%s %s no longer affected by %s",self.name,self.is or "is",ef[1].name)
                self.effectsn[ef[1].name] = (self.effectsn[ef[1].name])-1
                if ef.gas then
                    ef.gas:destroy()
                end
                
                if ef[3] then
                    for x = 1,4 do
                        self.color[x] = ((self.color[x] or 1)*2)-(ef[3][x] or 1)
                    end
                end
                
                if ef[5] then
                    for x = 1, ef.times do
                        self:playEffect(ef[1],1,true)
                    end
                end
            elseif ef[4] then
                local spread = ef[4]
                if math.random() <= spread then
                    local tile = self.tile
                    for __, _ in ipairs({{-1,0},{1,0},{0,1},{0,-1}}) do
                        local rx = _[1]
                        local ry = _[2]
                        local new = self.room.tiles[tile._x+rx] and self.room.tiles[tile._x][tile._y+ry]
                        if new and new.data.creature and (new.data.creature.effectsn[ef[1].name] or 0)<1 and not ef.spreadTo[new] and not ef.from[new] then
                            new.data.creature:addEffect(lume.copy(ef)).from[self.tile] = true
                            ef.spreadTo[new] = true
                            local cr = new.data.creature
                            t[#t+1] = string.format("%s spread to %s!",ef[1].name, cr.name)
                        end
                    end
                end
            end
        end
    end
    
    if self.stats.flammable > 0 and spark then
        self.on_fire = self.stats.flammable
        --t[#t+1] = string.format("%s caught fire!",self.name)
        --!!??
    end
    
    
    if self.stats.health <= 0 then
        table.insert(self.room.dead , self)
    end
    
    self.stats.flammable = lume.max(self.stats.flammable-1, 0)
    
    return #t > 0 and t
end

function Creature:playEffect(e, inc, rev)
    for x, i in pairs(e.boost or {}) do
        self.stats[x] = self.stats[x]+(i*inc*(rev and -1 or 1))
    end
    
    if not rev and e.on_effect then
        e.on_effect(self, inc)
    end    
end

function Creature:step(dt)
    
    --self.timer:update(dt)
    if (self.on_fire or 0)>0 then
        self:setFire()
    else
        self.on_fire = nil
        self:removeFire()
    end
end

function Creature:peformAction()
    local b = behaviors[self.behavior]
    
    local target, goodTarget = self:getTargets()
    
    self.didAct = false
    b(self, target, goodTarget)
    if not self.didAct then
        self:doAttack("idle",target or friend or self)
    end
end

function Creature:doAttack(attack, target, friend)

    local act = attacks[attack] or attack
    self.didAct = true
    
    if (not target and not act.noTarget) or self.stats.health <= 0 then
        return self:doAttack("idle",friend or self)
    end
    
    local time = ((act.act or null)(self, target, friend)) or .1
    
    local text = string.format(
        getValue(act.getText and act.getText(self, target, friend) or act.text or "%s belly danced?"), self.name
    )
    
    if act.set then
        self.resetSet = act.resetSet
        self.action = act.set
    elseif self.resetSet then
        self.action = getValue(self.baseAction)
    end
    
    self.room:after(time+.1, function()
        self.room:displayText(text,true)
    end)
    
end

function Creature:getTargets()
    local good, bad
    for x = #self.room.creatures, 1, -1 do
        local cr = self.room.creatures[x]
        if not good and cr == self then
            good = cr
        elseif (good ~= self or not good) and cr.team == self.team then
            good = cr
        elseif (not bad) and cr.team ~= self.team then
            bad = cr
        end
        
        if good and bad --[[and ugly]] then
            return bad, good
        end
    end
    return bad, good
end

function Creature:canAttack()
    return self:isAlive()
end

function Creature:isAlive()
    return self.stats.health > 0
end

return Creature
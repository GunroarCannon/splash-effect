Potion = toybox.Object("Potion")

local list = {  "water","fire","air","earth"}

function Potion:create(k)
    local kwargs = k
    local kwargs = kwargs or potions.toxic
    self.w = 91/1.8
    self.h = 91/1.8
    
    self.static = true
    self.solid = false
    
    self.essence = self:add_image("potion/liquid.png")
    self.shading = self:add_image("potion/shading.png")
    self.bottle = self:add_image("potion/bottle.png")
    
    self.depth = 10
    
    self:set_box()
    self:center()
    
    self.data = kwargs.data or kwargs
    if not self.data.color then
        self.data = potions.toxic
    end
    
    self.name = self.data.name.." Potion"
    if self.data.of then
        self.name = "Potion of "..self.data.of
    end
    
    self.ecolor = data.colors[self.data.color] or colors[self.data.color] or data.color
    self.essence.color = self.ecolor
    self.shading.color = self.ecolor
    
    self.values = {
        fire = 0,
        water = 1,
        earth = 0,
        air = 0
    } 
    
    if self.data.values then
        for x, v in pairs(self.data.values) do
            self.values[x] = self.values[x]+getValue(v)
        end
    end
    
end

function Potion:mix(other)
    for _, e in ipairs(list) do
        self.values[e] = self.values[e]+(other.data[e] or other.values and other.values[e] or 0)
    end
    
    return self:checkType()
end

function Potion:checkType()
    for _, p in ipairs(lume.keys(potions)) do
        local po = potions[p]
        local yes = true
        for x, v in pairs(po.values or {}) do
            local mv = self.values[x]
            if mv >= v[1] and mv <= v[2] then
                 
                local d = po.differences
                for name, dat in pairs(d or {}) do
                    local value = self.values[name] - self.values[dat[1]]
                    if value >= dat[2][1] and value <= dat[2][2] then
                        -- true
                    else
                        yes = false
                    end
                end  
            else
                yes = false
            end    
        end
        if yes then
            return self:setType(po)
        end 
    end
end

function Potion:setType(po)
    self.data = lume.copy(po)
    self.room:smallShake()
    self:play_sound("portal")
    self.name = self.data.name.." Potion"
    if self.data.of then
        self.name = "Potion of "..self.data.of
    end
    
    self.ecolor = data.colors[self.data.color] or colors[self.data.color] or data.color
    self.essence.color = self.ecolor
    self.shading.color = self.ecolor
    
    return true
end

function Potion:apply(obj)
    self.effect = self.data.effect
    
    if not self.effect or not obj.addEffect then
        return
     end
    
    self.effect.name = self.effect.name or self.data.of or self.data.name or self.name
    if self.effect then
        local t = obj:addEffect(self.effect,getColor(self.ecolor))
        
     --if self.effect.spark then error(obj.stats.flammable..","..self.effect.spark) end

    
    
        return string.format( "%s affected %s",self.name, obj.name)
    end
    
end    

local opd = Potion.destroy
function Potion:destroy()
    self:play_sound("glass"..math.random(1,3))
    opd(self)
end

Item = toybox.Object("Item")

local dry = {water=-5, fire=5, air=-1}
local grind = {air=-10, fire=1, earth=5}
local boil = {air=5, earth=-10, water=5, fire=2}
local wet = {water=5, fire=-5}

function Item:create(k)
    local kwargs = k
    local kwargs = kwargs or {}
    self.w = (91/1.8)/2
    self.h = (91/1.8)/2
    
    self.static = true
    self.solid = false
    
    self.data = lume.copy(kwargs.data or kwargs)
    self.source = self.data.source
    self.info = getValue(self.data.info)
    self.name = self.data.name
    
    for x, i in  ipairs(list) do
        self.data[i] = self.data[i] or 0
    end
    
    self.color = data.colors[self.data.color] or colors[self.data.color]
    
    self.depth = 10
    
    self:set_box()
    self:center()
end

function Item:apply(obj)

end

function Item:grind()
    if self.data.grind then
        for x, val in pairs(self.data.grind) do
            self.data[x] = self.data[x] + val
        end
    else
        for x, val in pairs(grind) do
            self.data[x] = self.data[x] + val
        end
    end
    
    local also = string.format("also_%s", "grind")
    if self.data[also] then
        for x, val in ipairs(self.data[also]) do
            self.data[x] = self.data[x] + val
        end
    end
    
    self.info = self.info.." (grinded)"
end

function Item:wet()
    if self.data.wet then
        for x, val in pairs(self.data.wet) do
            self.data[x] = self.data[x] + val
        end
    else
        for x, val in pairs(wet) do
            self.data[x] = self.data[x] + val
        end
    end
    
    local also = string.format("also_%s", "wet")
    if self.data[also] then
        for x, val in ipairs(self.data[also]) do
            self.data[x] = self.data[x] + val
        end
    end
    
    self.info = self.info.." (wetted)"
end

function Item:dry()
    if self.data.dry then
        for x, val in pairs(self.data.dry) do
            self.data[x] = self.data[x] + val
        end
    else
        for x, val in pairs(dry) do
            self.data[x] = self.data[x] + val
        end
    end
    
    local also = string.format("also_%s", "dry")
    if self.data[also] then
        for x, val in ipairs(self.data[also]) do
            self.data[x] = self.data[x] + val
        end
    end
    
    self.info = self.info.." (dryed)"
end

function Item:boil()
    if self.data.boil then
        for x, val in pairs(self.data.boil) do
            self.data[x] = self.data[x] + val
        end
    else
        for x, val in pairs(boil) do
            self.data[x] = self.data[x] + val
        end
    end
    
    local also = string.format("also_%s", "boil")
    if self.data[also] then
        for x, val in ipairs(self.data[also]) do
            self.data[x] = self.data[x] + val
        end
    end
    
    self.info = self.info.." (boiled)"
end

Loot = toybox.Object("Loot")
function Loot:create(k)
    self.isEntity = true
    local kwargs = k
    pl = self.room.player
    self.w, self.h = pl.tile.w, pl.tile.h
    self.source = k.source
    self.data = k
    self.dvebug=1
    self:center()
    
    self.depth = DEPTHS.CREATURES-.1
    self.static = true
    self.solid = false
    
    self.data = lume.copy(kwargs.data or kwargs)
    self.source = self.data.source
    self.info = getValue(self.data.info)
    self.name = self.data.name
    
    for x, i in  ipairs(list) do
        self.data[i] = self.data[i] or 0
    end
    
    self.color = data.colors[self.data.color] or colors[self.data.color]
end

local olpd =  Loot.destroy
function Loot:destroy(col)
    local tile = self.tile
    self.room.takenTiles[string.format("%s_%s",tile._x or tile[1], tile._y or tile[2])] = false
    self.tile.creature = nil
    if col then
        
        self:play_sound("collect1")
        self.room:add_item(
            Item:new(ingredients[self.data] or self.data)
        )    
    end
    olpd(self)
end

Gas = class:extend("Gas")

function Gas:__init__(kwargs)
    self.min_vx = kwargs.min_vx or kwargs.vx or 1
    self.max_vx = kwargs.max_vx or kwargs.vx or -1
    self.min_vy = kwargs.min_vy or kwargs.vy or -30--75
    self.max_vy = kwargs.max_vy or kwargs.vy or -10--75
    
    self.amount = kwargs.amount or 4
    self.on_collide = kwargs.on_collide
    
    self.room = kwargs.room or toybox.room
    
    self.color = kwargs.color
    self.colors = kwargs.colors
    
    self.x = kwargs.x or 0
    self.y = kwargs.y or 0
    self.w = kwargs.w or 8
    self.h = kwargs.h or 1
    
    self.reach = kwargs.reach or 1
    
    self.source = kwargs.source
    
    self.time = 0
    self.sprayInterval = kwargs.sprayInterval or .5
    


    self.room = toybox.room

    self.depth = DEPTHS.EFFECTS
    
    self.id = lume.uuid()
    toybox.room:store_instance(self)
    self.room:must_update(self)
    
end

function Gas:__draw()
end

local bb = function(self, i)
            if i.isDebris or not i.solid then--(i.isEntity or i.isTile) and i.solid then
                return --"cross"
            end
            return "cross"
        end

    sgetVx = function(self,vx) return math.cos(self.time_alive)*vx end
    sgetVy = function(self,vx) return math.sin(self.time_alive)*vx end
function Gas:spray() if self.creature and self.creature.isDead then return end
    local x,y = math.random(self.x,self.w+self.x), self.y--math.random(self.y,self.h+self.y)
    r = self.room--:get_room("level")--currentLevel.name)
    for xx = 1, math.random(self.amount/2,self.amount) do
        local vx = math.random(self.min_vx, self.max_vx)
        local vy = math.random(self.min_vy, self.max_vy)
        local color = getValue(self.colors) or self.color
        local d = Debris:new({noSpin=true,room=r,color=color,life=self.reach ,w=self.w,vx=vx,vy=vy})
        d.ll = self.reach
        d.source = self.source or d.source
        --d.__check_collision = bb
        d.solid=fasle
        --d.bounce = 1.1
       -- d.getVx = sgetVx
        --d.getVy = sgetVy
        d.debujg=1--destroy=function(e) error(e.maxL) end
        r:place_instance(d, x, y)
    end
end

function Gas:destroy()
    self.room.instances[self.id] = nil
    self.room:must_draw(self,true)
end

function Gas:__step(dt)
    self.time = self.time - dt
    if self.time <= 0 then
        self.time = self.sprayInterval
        self:spray()
    end
end

Text = class:extend("Text")

function Text:__init__(x,y,text,color,scale)
    if type(x) == "table" then
        text = x.text
        y = x.y
        color = x.color
        scal = x.scale
        self.b = x.b
        x = x.x
        
    end
    
    self.x = x or 0
    self.y = y or 0
    
    self.text = text or "???"
    self.color = color
    
    self.life = 1
    self.room = toybox.room
    
    self.vy = -70
    self.vx = 0
    self.depth = DEPTHS.EFFECTS
    
    self.dead = .3
    
    self.id = lume.uuid()
    toybox.room:store_instance(self)
    self.room:must_draw(self)
    self.room:must_update(self)
    self.scale = scale or 1
end

function Text:__step(dt)
    
    self.life = self.life-dt
    if self.life <= 0 then
        self.dead = self.dead-dt
        if self.dead <= 0 then
            self:destroy()
        end
        return
    end
    
    self.y = self.y+self.vy*dt
    self.x = self.x+self.vx*dt
end

function Text:destroy()
    self.room.instances[self.id] = nil
    self.room:must_draw(self,true)
end

function Text:__draw()
    local r,g,b,a = love.graphics.getColor()
    love.graphics.setColor(getColor(self.color or "white"))
    
    love.graphics.print(self.text, self.x, self.y,0,self.scale,self.scale)
    local ss = self.scale*2
    local n = love.graphics.getFont():getWidth(self.b or "+")* ss
    local nn = love.graphics.getFont():getHeight(self.b or "+")/2
    love.graphics.print(self.b or "+",self.x-n,self.y-nn,0,ss,ss)
    
    love.graphics.setColor(r,g,b,a)
end
    
--media.load(sfx_data)

do
    local crt = "comic.ttf"--"cabinsketch.otf"
    cfont = love.graphics.newFont(crt)
    font20 = love.graphics.newFont(crt,H(40))
    font13 = love.graphics.newFont(crt,H(30))
    font8 = love.graphics.newFont(crt,H(20))
    love.graphics.setFont(font8)
    gooi.font = font20
    local style = {
        bgColor = {0,0,0,.5},colors.black,--{176/255,122/255,14/255},-- colors.darkbrown,
        borderColor = colors.white,
        showBorder = true,
        fgColor = colors.white,
        font = font13
    }
    


    gooi.desktopMode()
    gooi.setStyle(style)

    --self:activate_gooi()
end

Debris = toybox.Object("Debris")

Debris.create = function(self, p)
    self.va = 300
    local s = 75--p.v or 150
    self.vx = p.vx or math.random(-s,s)
    self.vy = p.vy or math.random(-s,s)
    self.ll = p.life or .15*8--p.l or 1.
    self.source = p.source --or "debris.png"
    self.sprite = p.sprite ~= false and toybox.new_sprite(self, {
        animations = {
            idle = {
                source = "setpieces/debris",
                delay = self.ll/8,--.15,
                mode = "once"
            }
        }
    })
    self.color = p.color or "white"--red"
    self.w, self.h = 20--p.w or 10
    self.h = self.w
    self:set_box()
    self:center()
    self.solid = false
    --self.gravity = 0
    self.depth = DEPTHS.EFFECTS
    self.ll = p.life or .15*8--p.l or 1.2
    self.maxL = self.ll
    self.getVx = p.noSpin and self.getX or function(self,vx) return math.cos(self.time_alive)*5+vx end
    self.getVy = p.noSpin and self.getY or function(self,vx) return math.sin(self.time_alive)*5+vx end
end

function Debris:update(dt)
    self.ll = self.ll - dt
    self.image_alpha = (self.ll/self.maxL)<1.5 and (self.ll/self.maxL) or 1
    if self.ll <= 0 then
        self:destroy()
    end
end

Debris.spawn = function(x,y,color,source,n,w,h,vx,vy,life)
    r = game.room--:get_room("level")--currentLevel.name)
    for xx = 1, math.random(2,5) do
        local d = Debris:new({room=r,color=color,l=life or .3 ,w=w or 8,vx=vx,vy=vy})
        d.source = source or d.source
        r:place_instance(d, x, y)
    end
end

spawnDebris = Debris.spawn

function debrisDestroy(self)
    spawnDebris(self.x, self.y, self.debrisColor or self.color,nil,TW/5,TH/5)
end
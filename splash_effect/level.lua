local Level = toybox.Room("Level")
local WRAP = 0
Menu = toybox.Room("Menu")

function Menu:setup(k)
    local w, h = W()/2,H()/4
    gooi.currentGroup = "mc"
    self.name = "mc"
    self:activate_gooi()
    self.play = gooi.newButton({
        text = "Splash Effect",
        x = W()/2-w/2,
        y = H()/2-h/2,
        group = "mc",
        h = h,w=w
    }):onRelease(function(p)
        gooi.removeComponent(self.play) 
      media.sfx[string.format("mud%s", math.random(1,3))]:play()
        
        if (p.doneSquash or 0)<=0.1 then
            self:squash_centered(p, .5, 1/.7, .1,nil,{1,1})
            if p.item then
                self:squash(p.item, .8, 1/.9, .1,nil,{1,1})
            end
        end
        self.timer:after(p.doneSqaush or .7, function()
        game:restart() end)
         
    end)    
end

local rs = aspect 
db = function()
  -- Function that will draw back bars.
  -- Can be called outside of rs.start rs.stop.
  -- Might be useful when you need just to draw black bars, without scaling via rs.start.
  
  -- do nothing if we don't need draw bars or we in aspect scaling mode (1; with black bars)
  if nil then-- not rs.drawBars or rs.scaleMode ~= 1 then
    return
  end
  
  -- get colors, that was before rs.stop() function
  local r, g, b, a = love.graphics.getColor()
  
  -- prepare to draw black bars
  love.graphics.push()
  
  -- reset transformation
  love.graphics.origin()

  -- set color for black bars
  love.graphics.setColor(0,0,0)--rs.r, rs.g, rs.b, rs.a)

  -- HERE
  --For example, you want start to draw black bars on -10 and +10 (for left and right side respectively) coordinates to, for example, create shaking effect:
  local width = 10
  love.graphics.rectangle("fill", rs.x1 - width, rs.y1, rs.w1 + width, rs.h1)
  -- draw right or bottom most
  love.graphics.rectangle("fill", rs.x2, rs.y2, rs.w2 + width, rs.h2)
 -- So now black bars will be drawed extended by 10 pixels for both left and right sides
  
  -- return original colors that was before rs.stop()
  love.graphics.setColor(r, g, b, a)
  
  -- end black bars rendering
  love.graphics.pop()
end

function Level:getFreeSlot(list)
    for x = 1, #list do
        if not list[x].item then
            return list[x]
        end
    end
end

function Level:add_potion(p, slot)
    local ui = slot and self.potion_slots[slot] or self:getFreeSlot(self.potion_slots)
    
    if not ui then
        return
    end
    
    p.slot = ui
    ui.item = p
    
    if ui.obj_border then
        p.depth = ui.obj_border.depth-.1
    end
    
    p.w, p.h = ui.w, ui.h
    p:set_box()
    p:center()
    p:move_to(ui.x,ui.y)
    self:must_update(p)
    p:attach_parent(ui)
    self.dialog.yOffset = 10
end


function Level:add_item(p, slot)
    local ui = slot and self.item_slots[slot] or self:getFreeSlot(self.item_slots)
    self.items:refresh()
    if not ui then
        return
    end
    
    p.slot = ui
    ui.item = p
    
    if ui.obj_border then
        p.depth = ui.obj_border.depth-.1
 
    end
    
    p.w, p.h = ui.w, ui.h
    p:set_box()

    p:center()
    p:move_to(ui.x+1000,ui.y+1000)
    self:must_update(p)
   -- p:attach_parent(ui)
    p.px,p.py=0,0
    p.ui=ui


    self.dialog.yOffset = 10
end

function Level:setup(k)
    self.name = k.name or "1"
    self:activate_gooi()
    gooi.currentGroup = self.name
    
    local pad = 10
    
    self.potions = gooi.newPanel({
        group = self.name,
        layout = "grid 5x5",
        w = W()*.45,
        h = H()*.6,
        x = pad,
        y = pad
    })
    
    self.potions.refresh = function(self)
        self:rebuild()
        for x, i in ipairs(self.sons) do if (i.ref.doneSquash or 0)<.1 then
            local cell = self.layout.gridCells[i.cellRow][i.cellCol]
            i.ref:setBounds(cell.x,cell.y,cell.w,cell.h) end
        end
    end
    
    self.potions.outx = self.potions.x
    self.potions.outy = -self.potions.h-100
    
    self.potion_slots = {}
    local function press(p)
        
            if not self.player.isTurn or self.texts[1] then
                return self:smallError()
            end
            
        if p.item  then
            
            self:focusOn(p.item)
            self.attacking = false
            if self.selectForThrowing then
                self:throw(self.selectForThrowing, p.item)
            end
        end
        
        self.player:play_sound(string.format("mud%s", math.random(1,3)))
        
        if (p.obj_border.doneSquash or 0)<=0.1 then
            self:squash(p.obj_border, .5, 1/.7, .1,nil,{1,1})
            if p.item then
                self:squash(p.item, .8, 1/.9, .1,nil,{1,1})
            end
        end
    end
    
    for x = 1, 5*5 do
        local p = gooi.newButton({text="",group=self.name}):onRelease(press)
        self.potion_slots[x] = p
        self.potions:add(p)
        p.slot = x
        p.showBorder = false
        local bor = toybox.NewBaseObject({
            x = p.x,--+stats.w/2,
            y = p.y,--+stats.h/2,
            w = p.w+10/1.8,
            h = p.h+10/1.8,
            solid = false,
            source = "ui/button.png",
            static = true
        })
        bor:center()
        bor.offset_x = bor.offset_x - 5/1.8
        bor.offset_y = bor.offset_y+ -5/1.8
        self:must_update(bor)
        p.obj_border = bor
        p.bgColor = {0,0,0,0}
        bor:attach_parent(p)
        
    
    end
    
    self.items = gooi.newPanel({
        group = self.name,
        layout = "grid 8x5",
        w = W()*.3,
        h = self.potions.h,--H()*.9,
        x = W()-pad-W()*.3,
        y = pad
    }):setColspan(1,2,4)
    
    self.items.outx = W()+self.items.w+10
    self.items.outy = self.items.y
    
    local m = self
    
    self.items.refresh = function(self) if m.noAllowItemToggle then
        self:rebuild()
        self:setColspan(1,2,4)
        
        for x, i in ipairs(self.sons) do if (i.ref.doneSquash or 0)<=10 and not i.ref.noSet then
            local cell = self.layout.gridCells[i.cellRow][i.cellCol]
            i.ref:setBounds(cell.x,cell.y,cell.w,cell.h) end
        end end
    end
    
    self.item_slots = {}
    
    self.back_items = gooi.newButton({text="<",group=self.name}):onRelease(function()
        if self.player.isTurn then
        
        self.player:play_sound("wood")
            self:toggleShowItems()
        end    
    end)
    
    self.item_label = gooi.newButton({text="ITEMS",group=self.name})
    
    self.items:add(self.back_items)
    self.items:add(self.item_label)
    
    self.back_items.noSet = true
    self.item_label.noSet = true
    
    local function ipress(p)
        if (p.doneSquash or 0)<=0.1 then
            self:squash_centered(p, .5, 1/.7, .1,nil,{1,1})
            if p.item then
                self:squash(p.item, .5, 1/.7, .1,nil,{1,1})
            end
        end
        
        self.attacking = false
        if p.item then
            self:focusOn(p.item)
        end
        
        self.player:play_sound(string.format("mud%s", math.random(1,3)))
    end
    
    local function helpp(p)
    
        if (p.doneSquash or 0)<=0.1 then
            self:squash_centered(p, .5, 1/.7, .1,nil,{1,1})
            if p.item then
                self:squash(p.item, .5, 1/.7, .1,nil,{1,1})
            end
        end
        
        if self.showingItems then
            self:toggleShowItems()
        end
        
        self:displayText(help[p.help])
    end

    for x = 1, 5*7 do
        local i = gooi.newButton({text="",group=self.name}):onRelease(ipress)
        self.item_slots[x] = i
        self.items:add(i)
    end
    
    for x = 6*5+1,(6*5)+3 do
        local i = self.item_slots[x]
        i.help = 4-((6*5)-x+4)
        i:setText("?-"..i.help)--l:displa
        i:onRelease(helpp)
    end
    
    self.potrait = gooi.newButton({
        w = self.potions.w/2-pad/2,
        h = H()-pad*4-self.potions.h,
        y = self.potions.h+pad*3,
        x = self.potions.x,
        group = self.name,
        text = ""
    })
    self.potrait.outx = -100-self.potrait.w
    self.potrait.outy = self.potrait.y
    
    local stats = self.potrait
    local statsBorder = toybox.NewBaseObject({
        x = stats.x,--+stats.w/2,
        y = stats.y,--+stats.h/2,
        w = stats.w+40/1.8,
        h = stats.h+40/1.8,
        solid = false,
        static = true
    })
    statsBorder.debug_ = 1
    statsBorder:center()
    statsBorder.offset_x = statsBorder.offset_x - 20/1.8
    statsBorder.offset_y = statsBorder.offset_y - 20/1.8
    statsBorder.sprite = toybox.new_sprite(statsBorder, {
        source = "ui/profile",
        delay = .25,
        useImages = true,
        bind = true,
        mode = "loop"
        
    })
    statsBorder.parent = stats
    stats.obj_border = statsBorder
    self:must_update(statsBorder)
    local b = statsBorder


    self.stats = gooi.newPanel({
        w = self.potions.w/2-pad/2,
        h = H()-pad*4-self.potions.h,
        group = self.name,
        layout = "grid 5x1",
        y = self.potions.h+pad*3,
        x = self.potions.x+self.potions.w/2+pad,
        text = ""
    })
    
    self.stats.refresh = function(self)
        self:rebuild()
        for x, i in ipairs(self.sons) do if (i.ref.doneSquash or 0)<=.0 and not i.ref.noSet then
            local cell = self.layout.gridCells[i.cellRow][i.cellCol]
            i.ref:setBounds(cell.x,cell.y,cell.w,cell.h) end
        end
    end
    
    self.stats.showBorder = false
    local stats = self.stats
    local statsBorder = toybox.NewBaseObject({
        x = stats.x,--+stats.w/2,
        y = stats.y,--+stats.h/2,
        w = stats.w+40/1.8,
        h = stats.h+40/1.8,
        solid = false,
        static = true
    })
    statsBorder.debug_ = 1
    statsBorder:center()
    statsBorder.offset_x = statsBorder.offset_x - 20/1.8
    statsBorder.offset_y = statsBorder.offset_y - 20/1.8
    statsBorder.sprite = toybox.new_sprite(statsBorder, {
        source = "ui/profile",
        delay = .25,
        useImages = true,
        bind = true,
        mode = "loop"
        
    })
    statsBorder.parent = stats
    stats.obj_border = statsBorder
    self:must_update(statsBorder)
    self.classic=4
  --  statsBorder:attach_parent(stats)
        
    local a = statsBorder
    
    self.stats.outx = self.stats.x
    self.stats.outy = H()+10+self.stats.h
    
    for x = 1, 5 do
        local bu = gooi.newButton({text="!?", group=self.name}):left()
        self.stats:add(bu)
    end
    
    local nn = 1
    self.dialog = gooi.newButton({
        w = W()-pad*4-self.potrait.w*2,
        h = self.stats.h/nn,
        x = self.stats.x+self.stats.w+pad,
        y = H()-pad-self.stats.h/nn,
        group = self.name
    }):left():onRelease(function()
        self.player:play_sound("wood")
        game.buttonPressed = nil
    end)
    
    self.dialog.showBorder = false
    local stats = self.dialog
    local statsBorder = toybox.NewBaseObject({
        x = stats.x,--+stats.w/2,
        y = stats.y,--+stats.h/2,
        w = stats.w+40/1.8,
        h = stats.h+40/1.8,
        solid = false,
        static = true
    })
    statsBorder.debug_ = 1
    statsBorder:center()
    statsBorder.offset_x = statsBorder.offset_x - 20/1.8
    statsBorder.offset_y = statsBorder.offset_y - 20/1.8
    statsBorder.sprite = toybox.new_sprite(statsBorder, {
        source = "ui/dialog",
        delay = .25,
        useImages = true,
        bind = true,
        mode = "loop"
        
    })
    statsBorder.parent = stats
    stats.obj_border = statsBorder
    local c = statsBorder
    self:must_update(statsBorder)
    
    self.dialog.outx = self.dialog.x
    self.dialog.outy = H()+self.dialog.h+100
    
    
    self.borders = {
        a,
        b,
        c
    }
    
    
    self.actions = gooi.newPanel({
        group = self.name,
        w = self.items.w,
        h = self.back_items.h*2.3,
        x = self.items.x,
        y = self.dialog.y-pad-self.back_items.h*2.3,
        layout = "grid 2x1"
    }):add(
        gooi.newButton({text="Attack"}):onRelease(function(p)
            if (p.doneSquash or 0)<=0.1 then
                self:squash_centered(p, .5, 1/.7, .1,nil,{1,1})
            end
            if self.focus then self:attack(self.focus) end
            self.attacking = false
        end),
        
        gooi.newButton({text="end turn"}):onRelease(function(p)
            if (p.doneSquash or 0)<=0.1 then
                self:squash_centered(p, .5, 1/.7, .1,nil,{1,1})
            end    
            
            if p.text == "end turn" then
                self:getNextTurn()
            else
                self:getNextArea()
            end
        end)
        
    )
    
    self.actions.outx = self.actions.w+W()
    self.actions.outy = self.actions.y-self.actions.h
    
    
    self.actions.refresh = function(self)
        self:rebuild()
        --self:setColspan(1,2,4)
        
        for x, i in ipairs(self.sons) do if (i.ref.doneSquash or 0)<=10 and not i.ref.noSet then
            local cell = self.layout.gridCells[i.cellRow][i.cellCol]
            i.ref:setBounds(cell.x,cell.y,cell.w,cell.h) end
        end
    end
    
    
    self.ui = {
        self.potions,
        self.items,
        self.potrait,
        self.stats,
        self.dialog, 
        self.actions
    }
    
    for x, ui in ipairs(self.ui) do
        ui._ogx = ui.x
        ui._ogy = ui.y
        ui._ogw = ui.w
        ui._ogh = ui.h
    end
    
    self:tweenOutUI(true)
    
    --self:__step(.01)

    WRAP = self.dialog.w/gooi.font:getWidth("W")*1.5
    
    self.showingItems = false
    gooi.removeComponent(self.items)
    gooi.addComponent(self.item_label)
    gooi.addComponent(self.back_items)
    
    self.uiRefreshTimer = 1/30
    self.freeze = .3
    self.started = false
    
    self.room = toybox.NewBaseObject({
        static = true,
        solid = false,
        w = 300,--+30/1.8,
        h = 300,--+30/1.8,
        x = W()-300-30,
        y = self.dialog._ogy-300+10
    })
    
    self.room:center()
    self.room.source = "room/0.png"
    --[[self.room.sprite = toybox.new_sprite(self.room, {
        animations = {
            idle = {
                source = "room",
                useImages = true,
                delay = .7,
                mode = "loop"
            }
        }
    })]]
    
    self.room.depth = DEPTHS.FLOOR
    self.tiles = {}
    local nn = (16*3)/1.8
    local nnn =nn
    local yy = 11
    
    local ex = 0
    local ey = 0
    for xx = 1,5 do
        yy = yy - 1
        for i = 1, 2 do
            x = 5+xx*(i == 1 and 1 or -1)--+(i==1 and -1 or 0)
            if x == 0 then x=5 end
            local ii = i == 1 and 1 or 0
            local iiy= i == 1 and 1 or 1
            self.tiles[x] = self.tiles[x] or {}
            for y = 11-yy,yy do
                self.tiles[x][y] = {
                    x = self.room.x+nnn*(x-ii)+30/1.8+ex,
                    y = self.room.y+nnn*(y-iiy)+30/1.8+ey,
                    _x = x,
                    _y = y,
                    w = nnn,
                    h = nnn
                }
                local tile = self.tiles[x][y]
                tile.data = toybox.NewBaseObject({x=tile.x, y=tile.y, static=true,w=nn,h=nn,depth=4})
                --tile.data.debug=1
                tile.data:offset(0,0)
                tile.data:move_to(tile.data.x+nnn/2,tile.data.y+nnn/2)--,tile.data.w,tile.data.h)
                tile.data.isTile = true
            end
        end
    end
    
    --[[
        --
       ----
      ------
     --------
    ----------
     --------
      ------
       ----
        -- 
    ]]
    self.playerTiles = {
        {1,5},
        {1,6},
        {2,6},
        {2,5},
        {2,4},
        {2,7}
    }
    
    self.enemyTiles = {
        {7,5},
        {7,6},
        {7,4},
        {7,7},
        {8,5},
        {8,6},
    }
    
    self.middleTiles = {
        {4,5},
        {4,6},
        {3,5}
    }
    
    self.takenTiles = {}
    self.creatures = {}
    self.enemies = {}
    self.scorches = {}
    self.sets = {}
    self.currentCreature = 0
    
    self.texts = {}
    self.nextTurnOnText = false
    self.currentText = nil

    local pl = Creature({
        source = "player/player.png",
        stats = {
            health = 7
        }
    })
    love.graphics.setDefaultFilter("nearest", "nearest")
    pl:add_image("player/player_cape.png")
    pl.hat = pl:add_image("player/player_hat.png",nil,nil,0)
    pl:__draw()
    love.graphics.setDefaultFilter("linear", "linear")
    pl.name = "You"
    self.player = pl
    pl.is = "are"
    pl:offset(pl.w/2,0)
    self:spawn(pl, self.playerTiles, "pl")
    --local ent = self:spawn("goblin", self.enemyTiles,"cp")
    --local ent = self:spawn("goblin_conjurer", self.enemyTiles,"cp")
    
    --local ent = self:spawn("goblin", self.playerTiles,"pl")
    --error(self.dialog.w..","..self.dialog.h.."\n"..(self.dialog.w*1.8)..","..(self.dialog.h*1.8)
    for x = 1, 23 do
     self:add_potion(Potion:new(math.random()>.6 and potions.base or getValue(potions)))--.toxic))
    end
   -- self:add_potion(Potion:new(potions.burning))
    
    self:add_item(Item:new(ingredients.goblin_ear)) 
    self:add_item(Item:new(ingredients.goblin_ear))
    self:add_item(Item:new(ingredients.goblin_ear))
    
    self.promptTimer = 0
    self.showPrompt = true
    
    self.gooi_after_draw = true
    --self.camera:fade(0,{0,0,0,1})
    self:loadArea(areas.area_1)
    self.__draw = tostring
    self.__draw_iinstances = tostring
    self.draw_after = self.drawUIBorders
    self.image_alpha = 0
    self:after(.1, function() self.__draw = nil end)
     
    self:after(.5,function()
        self:startGame()
    end)    
    self:after(.5,function()  end)
end


function Level:drawUIBorders()
    for x, i in ipairs(self.potions.sons) do
        i.ref.obj_border:__draw()
        if i.ref.item then
            i.ref.item:__draw()
        end
    end
    self.potrait.obj_border:__draw()
    self.stats.obj_border:__draw()
    self.dialog.obj_border:__draw()
    db()
end

function Level:loadArea(a)
    
    for x, i in ipairs(self.sets) do
        i:destroy()
    end
    
    for x, i in ipairs(self.scorches) do
        i:destroy()
    end
    self.scorches = {}
    --
    self.player:play_sound("portal")
    
    for x, s in ipairs(a.spawn) do
        local v = getValue(s)
        if v and (monsters[v] or sets[v]) then
            self:spawn(v, monsters[v] and self.enemyTiles or self.middleTiles, "cp")
        end
    end
    self.area = a
end

function Level:occupyTile(tile, ent)
    self.takenTiles[string.format("%s_%s",tile._x or tile[1], tile._y or tile[2])] = ent or true
end

function Level:tileOccupied(tile)
    return self.takenTiles[string.format("%s_%s",tile._x or tile[1], tile._y or tile[2])]
end

function Level:getPlaceTile(tiles)
    if type(tiles[1]) == "number" or tiles._x then
        return tiles
    end
    
    for _, tile in ipairs(tiles) do
        if not self:tileOccupied(tile) then
            return self.tiles[tile[1]][tile[2]]
        end
    end
end

function Level:spawn(ent, tiles, team)
    local v = ent
    ent = (monsters[ent] and Creature:new(monsters[ent])) or
        (sets[ent] and Set:new(sets[ent])) or
        ent
    
    if ent.isCreature then
        lume.remove(self.creatures, ent)
        self.creatures[#self.creatures+1] = ent
    end
    
    if ent.isSet then
        lume.remove(self.sets, ent)
        self.sets[#self.sets+1] = ent
        self:must_update(ent)
    end
    
    if tiles == self.enemyTiles then
        ent.flipX = -1*ent.flip
        if tiles == self.enemyTiles then
            self.enemies[#self.enemies+1] = ent
        end
    end
    local tile = self:getPlaceTile(tiles)
    ent.team = team or ent.team
    
    if not tile then
        return
    end
    
    ent.tile = tile
    ent.tiles = tiles
    self:occupyTile(tile, ent)
    ent:move_to(tile.x, tile.y)
    ent.x = tile.x
    ent.y = tile.y
    if ent.isLoot then
        ent.w, ent.h = tile.w, tile.h
        ent:set_box()
        ent:center()
        ent:offset(ent.w*1.0,
        ent.h*1.0)
    end    
    tile.data.creature = ent
    ent.depth = (DEPTHS.CREATURES+ent.y)/1000
    
    return ent, tile
end

function Level:displayText(texts, endTurn, infoText)
    if type(texts) == "string" then
        texts = {texts}
    end
    
    if type(endTurn) == "number" then
        for x, t in ipairs(texts) do
            --self.texts[#self.texts+1] = t
            self.toD = self.toDo or {}
            self.toD[t] = 1
        end
        return
    end
    
    self.nextTurnOnText = endTurn
    self.currentText = 1
    self.texts = texts
    for t, x in pairs(self.toD or {}) do
        self.texts[#self.texts+1] = t
    end
    self.infoText = infoText
    self:showText(texts[self.currentText])
   
end

function Level:showText(text)
    if (self.toD or {})[text] then
        self.toD[text] = nil
    end
    
    self.dialog:setText(lume.wordwrap(text,WRAP))
end

function Level:getNextText()
    return self.texts[(self.currentText or 0)+1]
end

local function filter(item)
    return item.isTile and item.creature
end

local function filter2(item)
    return item.isEntity
end

function Level:startGame()
    
    if not self.started then
        self:tweenInUI()
        
        self.started = true
        self:smallShake()
        
        self:tween(1.5, self, {image_alpha=1}, nil, function()
            self:smallShake()
            self.gooi_after_draw = false
            self.draw_after = db
            self.__ddraw_instances = nil
            self:getNextTurn()
            self.image_alpha = nil
        end)
        
        return
    end
end

function Level:mousereleased(x,y)
    local x, y = res.getMousePosition(x,y)
    
    local x,y = self.camera:toWorldCoords( res.getMousePosition())
    
    
    if game.buttonPressed then
        game.buttonPressed = nil
        return
    end
    
    if self.showingItems then
        self.showingItemsN = nil
        return
    end
    
    
    
    if #self.texts>0 and not self.infoText then
        self.currentText = self.currentText+1
        if self.currentText > #self.texts then
            self.texts = {}
            if self.nextTurnOnText then
                self.nextTurnOnText = false
                self:getNextTurn()
            end
        end
        self:showText(self.texts[self.currentText] or "")
        --self.player.color=getValue(colors)
        return
    end
    
    
    if not self:getNextText() then --self.focus = nil
        self.bb = self.bb or toybox.NewBaseObject({w=5,h=5,x=0,y=0,solid=false})
        self.bb.solid=false
        self.bb.static=1
        self.bb:move_to(x,y)
       -- self.bb.debug=1
            local xx,yy,ww,hh = self.bb:getRect()
        local items, len = self.world:queryRect(xx,yy,ww,hh,filter)
        if 1 then table.sort(items, self.depth_sorter) end
        --[[if len == 0 or not items[#items].creature then
            local items, len = self.world:queryRect(xx,yy,ww,hh,filter2)
            if 1 then table.sort(items, self.depth_sorter) end
            if len > 0 then
                items[#items].creature = items[#items]
            end
        end]]
        
        if len > 0 then
            local item = items[#items].creature
            if item and (item.isCreature or item.isSet or item.isLoot  ) then
                self:focusOn(item)
            end
            
            if self.selectForThrowing then
                self:throw(self.selectForThrowing, item or items[#items])
            elseif item and item.isCreature and self.attacking and nik then
                self:attack(item)
                self.attacking  = false
            end
            
            return
        end
    end
end

function Level:focusOn(item)
    if item then
        self.focus = item-- = game:getAsset(item.hat.source) else error()
        self.focusInfo = item.isCreature and string.format("%s %s %s",item.name, item.is or "is", item.action) or item.name--"..."
        --[[self:displayText(
            item.isCreature and string.format("%s is %s",item.name, item.action) or
            "...",
            nil,
            true
        )]]
        return item
    end
end
function Level:tweenOutUI(quick,ui)    
    for x, i in ipairs(self.ui) do
        if ((ui and ui[i]) or (ui == i) or (not ui)) and i.outx then
            if quick then
                i.x = i.outx or i.x
                i.y = i.outy or i.y
                local trash = i.refresh and i:refresh()
            else
                self:tween(quick and 0 or 1, i, {x=i.outx or i.x, y=i.outy or i.y}, "out-quad")
            end
            i.tweenedOut = true
        end
    end
end

function Level:tweenInUI(quick,ui)    
    for x, i in ipairs(self.ui) do
        if ((ui and ui[i]) or (ui == i) or (not ui)) and i.tweenedOut then
            if quick then
                i.x = i.outx or i.x
                i.y = i.outy or i.y
                local trash = i.refresh and i:refresh()
            else
                self:tween(quick and 0 or 1, i, {x=i._ogx, y=i._ogy}, "in-bounce")
            end
            i.tweenedOut = nil
        end
    end
end

function Level:toggleShowItems()
    if self.noAllowItemToggle or (not self.showingItems and #self.texts > 0) then
        self:smallError()
        return
    end
    
    --self:smallShake()
    self.showingItemsN = false -- true ; not needed
    if self.showingItems then
        self.showingItems = false
        self.back_items:setText("...")
        self.noAllowItemToggle = true
        self:tweenOutUI(nil,self.items)
        gooi.addComponent(self.actions)
        self.actions.sons[1].ref.draw=self.actions.sons[2].ref.draw
        self.actions.sons[1].ref.drawSpecifics=self.actions.sons[2].ref.drawSpecifics
        self:after(1.1,function()
            gooi.removeComponent(self.items)
            gooi.addComponent(self.item_label)
            gooi.addComponent(self.back_items)
            self.back_items:setText("<")
            self.noAllowItemToggle = false
        end)
    else
        self.showingItems = true
        self.attacking = false
        gooi.addComponent(self.items) 
        gooi.removeComponent(self.actions)
        self.actions.sons[1].ref.draw=tostring
        self.actions.sons[1].ref.drawSpecifics=tostring
        self.items.x = self.items.outx
        self.items.y = self.items.outy
        self.items:rebuild()
        self.items.tweenedOut = true
        self:tweenInUI(nil, self.items)
        self.back_items:setText("...")
        self.noAllowItemToggle = true
        self:after(1.1,function()
            self.noAllowItemToggle = false
            self.back_items:setText(">")
        end)
    end
end

function Level:attack(item)
    if item.getAttacked then
        item:getAttacked(self.player.attack, self.player)
        doHit(self.player, item)
        self.actionChosen = true
        self:displayText(string.format("%s attacked %s",self.player.name,item.name),true)
    end
end

function Level:loseGame()
    self.game_over = true
    self.camera:fade(1,{0,0,0,1},function()
        gooi.components = {}
        self.gooi_after_draw = true
        gooi.alert({
            text = getValue({"You were vanquished","You were defeated",
            "Your health is deplooted (yes)","You lost, turp","You lost","You perished in the dungeon","Woe onto you...","Yeah! You lost."}),
            okText = "retry",
            ok = function()
                game:restart()
            end
        })
    end
    )
end

function Level:getNextTurn()
    
   
    
    if self.game_over then
        self.player.isTurn = false
        return
    end
    
    local se = {}
    for x, i in ipairs(self.dead or {}) do
        lume.remove(self.creatures, i)
        lume.remove(self.enemies, i)
        i:destroy()
        i:spawnDebris()
        local tile = i.tile
        self.takenTiles[string.format("%s_%s",tile._x or tile[1], tile._y or tile[2])] = false
        if i == self.focus then
            self.focus = self.player
        end
        if i == self.player then
            self:loseGame()
        end
        
        i.tile.data.creature = nil
        i.tile = nil

        local l = getValue(i.loot)
        if  l then
            self:spawn(Loot:new(ingredients[l]), tile)
        end    
        
        se[#se+1] = string.format("%s was defeated. ",
            i.name
        )
    end
    
    if self.game_over then
        self.player.isTurn = false
        return
    end
    
    if #(self.dead or {})>0 then 
        self.dead = {}
        return self:displayText(se, true)
    end
    
    self.dead = {}
    
    if not self.skipToPlay then
    self.currentCreature = self.currentCreature+1
    if self.currentCreature > #self.creatures then
        self.currentCreature = 1
    end
    end
    local creature , t= self.creatures[self.currentCreature]
    
    if not creature then
        self.skipToPlay = false
        return self:getNextTurn()
    end
    
    if self.skipToPlay then
        self.skipToPlay = false
        goto play
    end    
    if creature.sound then
        creature:play_sound(creature.sound)
    end
    creature.turnTimer:update(1)
    
      t = creature:startNewTurn()
    if t then
        self:displayText(t, true)
        self.skipToPlay = true
        return
    end 

    ::play::
    
    if creature ~= self.player then
        self.player.isTurn = false
        self:focusOn(creature)
        self.selectForThrowing = false
        self.attacking = false
        if self.showingItems then
            self:toggleShowItems()
        end
        creature:peformAction()
    else
        self:focusOn(creature)
        self.player.isTurn = true
        self.actionChosen  = nil
        Text:new({x=self.player.x, y=self.player.y,text="Your turn!",b=""})
        --self:displayText("Your turn!")
    end
end

function Level:getNextArea()
    self.player.isTurn = false
    self.camera:fade(1, {0,0,0,1}, function()
        self.camera:fade(.5,{0,0,0,0})
        self:loadArea(areas[self.area.next])
        self.player:move_to(0,self.player.y)
        self:tween(.8, self.player, {x = self.player.ox}, "in-quad")
        self.player.isTurn = true
    end)
    
    self.player.ox = self.player.x
    self:tween(.5, self.player, {x = W()+100}, "out-quad")--,function
end

function Level:smallShake()
    self.camera:shake(10,.2,10)
    self.room.source = string.format("room/%s.png",math.random(1,3))
    self:after(.4, function()
        self.room.source = "room/0.png"
    end)
end
 

function Level:smallError()
    self:smallShake()
    self.dialog.bgColor = {1,1,1,1}
    self:after(.3,function()
        self .dialog.bgColor = nil
    end)    
    self.player:play_sound "beep"
end

local oldi = Level.__update_instance

function Level:__update_instance(i,dt)
    if i.parent_object and i.parent_object.item or i.ui then
        i:move_to((i.ui or i.parent_object).x, (i.ui or i.parent_object).y)
    end
    
    return oldi(self, i, dt)
end

function Level:draw_instance(f)
    if f == self.focus and f.tile then
        love.graphics.rectangle("line",f.tile.x+f.tile.w/2, f.tile.y+f.tile.h/2,f.tile.w, f.tile.h)
    end
    
    
     if f.isCreature and f.on_fire then--(self.creatures) do
        if f.on_fire then
            self.canDry = 1
        end
    end
    
    if f.isSet then
        for xx, s in pairs(f.set) do
            self[xx] = true log(xx.."sett")
        end
    end
    f:__draw()
end

function Level:update(dt)
    self.player.image_alpha = self.player.isTurn and not self.texts[1] and 1 or .7
    
    if self.showingItems and not self.player.isTurn then
        self:toggleShowItems()
    end
    
    self.actions.sons[1].ref.enabled = (not self.actionChosen and (self.focus and self.focus.isCreature) and self.player.isTurn and self.focus ~= self.player)--not self.attacking and self.player.isTurn)
    
    self.actions.sons[2].ref.enabled = (not self:getNextText() and not self.actionChosen and self.player.isTurn)
    self.actions.sons[2].ref:setText(not self:getNextText() and #self.enemies>0 and "end turn" or "next area")
    
    self.uiRefreshTimer = self.uiRefreshTimer - dt
    if self.uiRefreshTimer <= 0 then
        for x, ui in ipairs(self.ui) do
            if true or ui.x ~= ui._ogx or ui.y ~= ui._ogy or ui.w ~= ui._ogw or ui.h ~= ui._ogh then
                if ui.refresh then
                    ui:refresh()
                end
            end
            
            if ui.obj_border then
                ui.obj_border:move_to(ui.x,ui.y)
            end
        end
        self.uiRefreshTimer = 1/30
        
    end
     
    self.promptTimer = self.promptTimer - dt
    if self.promptTimer <= 0 then
        self.showPrompt = not self.showPrompt
        self.promptTimer = .4
    end
    
    for x, i in ipairs(self.potion_slots) do
        if i.item then
            --i.item:__step(dt)
        end
    end
    self.canBoil, self.canGrind, self.canDry, self.canWet = nil
    
end

function Level:draw()
    
    --self.camera:detach()
    gooi.draw(gooi.currentGroup)
    love.graphics.setColor(0,0,0)
    --love.graphics.rectangle("line", xxx,yyy,www,hhh)
    love.graphics.setColor(1,1,1)
    for x, i in ipairs(self.borders) do
        i:__draw()
    end
    
    for x, i in ipairs(self.potion_slots) do
        if i.item then
            i.item:__draw()
        end
    end
    
    for x, i in ipairs(self.item_slots) do
        if i.item then
            i.item:__draw()
        end
    end
    
    self.focus = self.focus-- or self:focusOn(self.player)
    
    if self.focus then
        local p = self.potrait.obj_border
        local f = self.focus
        local n = 2
        --self.focus:redraw()
        game.set_image_filter = "nearest"
        self.focus:redraw(p.x+(p.w-f.w*n)*.25, p.y+(p.h-f.h*n)*.25, 0, self.focus.w*n, self.focus.h*n)
        game.set_image_filter = nil
        if f.isCreature then
            self:setStats(f)
        else
            self:setActions(f)
            --self.focusInfo = f.info
            
        end
    end
    
    if #self.texts == 0 then
        self.dialog:setText(lume.wordwrap(self.focusInfo or "...",WRAP))
    end
    
    if #self.texts > 0 and not self.infoText and self.showPrompt then
        local f = (self.dialog.font)-- or gooi.font)
        local w = f:getWidth(">")
        local d = self.dialog
        love.graphics.print(">", d.x+d.w-5-w, d.y+d.h-5-f:getHeight())
    end
    
    
    if self.selectForThrowing then
        self.focusInfo = string.format("throwing %s... ",self.selectForThrowing.name)
    elseif self.attacking then
        self.focusInfo = "Attacking... "
    end
    
    
    if #self.texts == 0 then
        self.dialog:setText(lume.wordwrap(self.focusInfo or "...",WRAP))
    end
    
    local r,g,b,a  = love.graphics.getColor()
    local ss = aspect.scale
    love.graphics.setColor(10,0,0.51)
    db()
    love.graphics.setColor(r,g,b,a)
    
  --  local fp = love.timer:getFPS()
   -- local st = string.format("FPS: %d", fp)
  --  love.graphics.print(st, 0, H()-30, 0, 1.5, 1.5)
end

local kiss = {
"You sassy mage","Tastes like butter","You're now 12% sure it's a rock.",
"The rock(?) is tsundere.","The rcok wants to grind.","The rock(?) is confused."}

local function doAction(b)
    if toybox.room.actionChosen then
        return
    end
    
    if not b.enabled then
        return
    end
    
    local self = toybox.room
        self.player:play_sound(string.format("mud%s", math.random(1,3)))
    local self = toybox.room
    
    local f = self.focus
    
    if b.text == "grind" then
        self:doAct(self.focus, "grind", b)
    elseif b.text == "dry" then
        self:doAct(self.focus, "dry", b)
    elseif b.text == "wet" then
        self:doAct(self.focus, "wet", b)
    elseif b.text == "boil" then
        self:doAct(self.focus, "boil", b)
    elseif b.text == "throw" then
        self:doAct(self.focus, "throw", b)
    elseif b.text == "drink" then
        self:doAct(self.player, "drink", b)
    elseif b.text == "pickup"then
        self.focus:destroy(true)
        self:smallShake()
        self:displayText("You got the %s",self.focus.name)
        self.focus = self.player
    elseif b.text == "kiss" then
        self:displayText(getValue(kiss),true)--Text:new({x=self.player.x, y=self.player.y, b="",text =getValue(kiss)})
        self:smallShake()
    else
        return
    end
    
    self.player:play_sound(string.format("mud%s", math.random(1,3)))
end

function Level:splash(x,y,c)
    local se = toybox.NewBaseObject({
        static = true,
        solid = false,
        depth = 100000,
        x = x,
        y = y,
        w = self.player.tile.w*2,
        h = self.player.tile.h*2,
    })
    
    se:center()
    se.color = c
    se.sprite = toybox.new_sprite(se, { 
        animations = { idle={
            source = "effects/splash",
            delay = .2,
            mode = "once",
            onAnimEnd = function()
                se:destroy()
            end
        }}
    })    
end

function Level:throw(item, target)

    local func = function() 
        local texts = {}
        if target.isPotion then
            self:splash(item.x,item.y,target.ecolor)
            local oldn = target.name
            if target:mix(item) and oldn ~= target.name then
                self:displayText({
                string.format("%s mixed with %s",oldn, item.name),
                string.format("%s changed into a %s",oldn, target.name)},true)
            else 
                self:displayText(string.format("%s mixed with %s",oldn, item.name),true)
            end    
        elseif item.isPotion then 
            self:splash(item.x, item.y,item.ecolor)
            texts[#texts+1] = 
            string.format("%s splashed on %s", item.name, target.name)
 
        end
        
        if not target.isPotion then
            
            local t =  item:apply(target)
            if   nil and t then
                self:after(.7, function()
                    self:getNextTurn()
                end)
            else
                t = t or string.format("%s hit %s",item.name, target.name or "floor") 
            end
            
            texts[#texts+1] = t 
            self:displayText(texts, true)
        end
        
        self.actionChosen = true
        item:destroy() 

    end
    
    item.va = 360*10
    item.depth = 1000
    self.selectForThrowing = false
    item.solid = false
    item.static = false
    if item.slot then
        item.slot.item = nil
        item:detach_parent()
    end    
    self:tween(.5, item,
        {x=target.x, y=target.y},
         "linear",
         func
    )
end

function Level:doAct(item, action, b)
    if action ~= "throw" and action ~= "drink" then
        item.done = item.done or {}
        self.selectForThrowing = false
        
        if not item.done[action] then
        item[action](item)
        self.actionChosen = true
        self:smallShake()
        self.timer:after(1.0, function()
            self:getNextTurn()
        end) 
        item.done[action] = true
        
        else
        
            self:smallError()
            return
        end
    elseif action == "drink" then
        self.focus:apply(item)

        self:splash(item.x,item.y,item.ecolor)
        local item = self.focus
        self.focus = self.player
        if item.slot then
            item.slot.item = nil
            item:detach_parent()
        end    
        item:destroy()
        local t = lume.copy(self.texts) --error(inspect(t))
        --self.texts[1] =
        self:displayText(string.format("you drank the %s",item.name),true)
        self.currentText = 1
        for x = 1,#t do
            --self.texts[x+1] = t[x]
        end
        
        self.actionChosen = true
        self:smallShake()
    else
        
        self.selectForThrowing = item
        if self.showingItems then
            self:toggleShowItems()
        end    
    end
    
    
    local p = b or item
    if true   then
        if (p.doneSquash or 0)<=0.1 then
            self:squash_centered(p, .5, 1/.7, .1,nil,{1,1})
            if p.item then
                self:squash(p.item, .5, 1/.7, .1,nil,{1,1})
            end
        end
    end    
    
end


function Level:setActions(obj)
    local l = self.stats.sons
    
    local pp = obj == self.player
    local ppp = obj.team == self.player.team
    
    local ss = self
    local self = obj
    local base = obj.base
    
    
    if obj.isSet then
    
        l[1].ref:setText(obj.joke and "kiss" or "")--getValue(curse))--"curse")
        l[2].ref:setText("")
        l[3].ref:setText("")
        l[4].ref:setText("")
        l[5].ref:setText("")
        
        for x = 1, 5 do
            l[x].ref.enabled = l[x].ref.text~="" and e33 or false
        end
    elseif obj.isPotion and obj.parent == self.player then
        
        l[1].ref:setText("drink")
        l[2].ref:setText("throw")
        l[3].ref:setText("")
        l[4].ref:setText("")
        l[5].ref:setText("")
        
        for x = 1, 5 do
            l[x].ref.enabled = true
        end
    elseif obj.isItem and obj.parent == self.player then
        l[1].ref:setText("grind")
        l[1].ref.enabled = ss.canGrind
        l[2].ref:setText("dry")
        l[2].ref.enabled = ss.canDry
        l[3].ref:setText("wet")
        l[3].ref.enabled = ss.canWet
        l[4].ref:setText("boil")
        l[4].ref.enabled = ss.canBoil
        l[5].ref:setText("throw")
    elseif obj.isLoot then
        l[1].ref:setText("pickup")
        l[2].ref:setText("")
        l[3].ref:setText("")
        l[4].ref:setText("")
        l[5].ref:setText("")
    end
    
    self= ss
    self.focusInfo = obj.info and string.format("(%s)\n%s",obj.name, obj.info) or obj.name 
 
    for x = 1, 5 do
        l[x].ref.fgColor = nil--data.colors[ppp and "water" or "fire"]
        l[x].ref:onRelease(doAction)
    end
        
end

function Level:setStats(obj)
    local l = self.stats.sons
    
    local pp = obj == self.player
    local ppp = obj.team == self.player.team
    
    local self = obj
    local base = obj.base
    
    l[1].ref:setText(string.format("health: %s%s", 
    --math.floor(self.stats.health),""))--
    self:healthPercentage(),"%"))
    l[1].ref.fgColor = data.colors.lightgreen
    
    l[2].ref:setText(string.format("strenth: %s%s",
        not pp and (self.stats.strength-base.strength)>0 and "+" or ""
        , self.stats.strength-(pp and 0 or base.strength))
    )
    l[2].ref.fgColor = data.colors.blood
    
    l[3].ref:setText(string.format("defense: %s%s",
        not pp and (self.stats.defense-base.defense)>0 and "+" or ""
        , self.stats.defense-(pp and 0 or base.defense))
    )
    l[3].ref.fgColor = data.colors.lightbrown
    
    l[4].ref:setText(string.format("speed: %s%s",
        not pp and (self.stats.speed-base.speed)>0 and "+" or ""
        , self.stats.speed-(pp and 0 or base.speed))
    )
    l[4].ref.fgColor = data.colors.orange
    
    l[5].ref:setText(string.format("accuracy: %s%s",
        not pp and (self.stats.accuracy-base.accuracy)>0 and "+" or ""
        , pp and self.stats.accuracy or self.stats.accuracy-base.accuracy)
    )
    l[5].ref.fgColor = data.colors.water
    
    for x = 1, 5 do
        l[x].ref.fgColor = data.colors[ppp and "water" or "fire"]
        l[x].ref.enabled = true
    end
    
    
end

function Level:draw_before()
    self.camera:attach()
    local img = game:getAsset(string.format("linedpaper%s.png",(self.crinkle and "_crinkle" or "")))
    love.graphics.rectangle("line", 
        self.potions.x+10+self.potions.w,
        self.potions.y,
        0,
        0
    )
    
    local w, h = resizeImage(img, W(), H())
    --love.graphics.draw(img, 0,0, 0, w,h)
    self.camera:detach()
end


return Level
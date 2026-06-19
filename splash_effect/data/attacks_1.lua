local attacks = {}
local a = attacks

  function doHit(ent, other)
    ent.ogx = ent.ogx or ent.x
    local t1 = .5
    local t2 = .2
    local t3 = .1
    
    local f = ent:getDir(ent.x-other.x)

    ent.room.timer:tween(t1, ent, {x=ent.ogx-30*2*f},"in-quad",function()
        ent.room:smallShake()
        ent:play_sound(string.format("hit%s",math.random(1,4)))
        
        other.timer:after(t2/2, function()
            if other.hat then
               other.hat.angle = -30
               other.hat.oy = other.offset_y-10
            end
            other.timer:tween(t2, other, {x=other.x-other.w/5*f}, "out-quad", function()
                other.timer:tween(t3, other, {x=other.x+other.w/5*f}, "linear")
                if other.hat then
                    other.hat.angle = 0
                    other.hat.oy = nil
                end
            end)
        end)
            
        ent.timer:tween(t1, ent, {x=ent.ogx}, "in-quad")
        
        ent.ogx = nil
    end)
    
    return t1+t1+t2+t3
end

a.tackle = {
    name = "tackle",
    info = "%s did a tackle!",
    tact = 1,
    act = function(user, obj)
        local t = doHit(user, obj)
        obj:getAttacked(1,obj)
        return t
    end
}

a.zap = {
    name = "zap",
    info = "%s summoned lightning",
    tact = 1,
    act = function(user, obj)
        local nnn = 4
        local l = Lightning:new({x=user.x+user.w/nnn, y=user.y+user.h/nnn,gx=obj.x+obj.w/nnn, gy=obj.y+obj.h/nnn})
        l.depth = user.depth-.1
        user.room:smallShake()
        user.room.timer:after(.7, function()
            l:destroy()
            obj:spawnDebris()
            user.room:smallShake()
        end)
        
        return 1.1
    end
}

a.summon = {
    name = "summon",
    info = "%s summoned something",
    tact = 1,
    act = function(user, obj)
        local l = user.room:spawn("goblin", user.tiles, user.team)
        --:new({x=user.x, y=user.y,gx=obj.x, gy=obj.y})
        l:spawnDebris()
        user.room:smallShake()
        
        return 1.1
    end
}

a.idle = {
    name = "idle",
    set = "idling",
    resetSet = true,
    info = "%s's doing nothing.",
    text = {
        "%s picked it's nose.",
        "%s looked at the floor.",
        "%s thought a sad thought.",
        "%s thot a big thot.",
        "%s whistled a little."
    }
}

a.flex = {
    name = "flex",
    set = "flexing",
    resetSet = true,
    getText = function(user, cr, friend)
        local text = "%s's flexing is making"
        local extra = ""
        if math.random()>.3 then
            if friend and friend ~= user and math.random()>.5 then
                extra = string.format(friend.name == user.name and "the other %s" or "the %s",friend.name)
            elseif math.random()>.5 then
                extra = "you"
            else
                extra = "everyone"
            end
        else
            text = "%s is flexing."
            extra = nil
        end
        return text..(extra and string.format(" %s jealous.",extra) or "")
    end,
    
    act = function(user)
        user.room:smallShake()
        local oldc = user.color
        user.color = "red"
        user.timer:after(.3,function()
            user.color = oldc
        end)
        
        return .5
    end
}

return attacks
local behaviors = {}
local b = behaviors
 
local function getBehavior(bb)
    if type(bb) == "function" then
        return bb
    elseif type(bb) == "table" then
        return getBehavior(getValue(bb))
    else
        return behaviors[bb]
    end
end

b.simple = function(user, cr, friend)
    if user:canAttack() and cr then
        user:doAttack("tackle", cr, friend)
    end
end

b.tactical = function(user, cr, friend)
    local tact = getTacticalAction(user)
    local rash = getAttackAction(user)
    
    if math.random()*100 > user:healthPercentage() then
        return user:doAttack(tact, cr, friend)
    else
        return user:doAttack(rash, cr, friend)
    end
end


b.coward = function(user, cr, friend)
    local tact = getTacticalAction(user)
    local rash = getAttackAction(user)
    
    if (user:healthPercentage() <= 15 or user.stats.health <= 3) then
        return user:doAttack("flee", cr, friend)
    elseif 20 > user:healthPercentage() and math.random()>.2 then
        return user:doAttack(tact, cr, friend)
    else
        return user:doAttack(rash, cr, friend)
    end
end

b.flexer = function(user, cr, friend)
    if (math.random()*100 < user:healthPercentage()-30 and user.stats.health > 2) then
        return user:doAttack("flex", cr, friend)
    else
        return getBehavior(user.secondBehavior or "simple")(user, cr, friend)
    end
end

b.conjurer = function(user, cr, friend)
    user.cc = user.cc or 0
    if (user.cc <= 2 and math.random()*100<30) then
        return user:doAttack("summon",cr)
    else
        return user:doAttack("zap",cr)
    end
end

return behaviors
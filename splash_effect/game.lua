math.randomseed(love.timer.getTime())

DEPTHS = {
    FLOOR = -2,
    PUDDLES = 0,
    CREATURES = 2,
    EFFECTS = 4,
    CORPSES = 6,
    ITEMS = 8,
    SCRATCHES = -1,
}

_W, _H = 640,480
aspect.setGame(_W, _H)

local req = function(n)
    return require_and_sign(string.format("splash_effect.%s",n))
end


Level = req "level"
Stats = req "stats"
Entity = req "entity"
Creature = req "creature"
Lightning = req "lightning"



req "stuff"
data = req "data"


    sfx_data = req("sfx_data")
    
    media.setSource("splash_effect/assets")

loadMusic = function(m) 
    if not _m_list then 
        _m_list = lume.copy(m_list)
    end
    
    if not m then
        m = _m_list[1]
        table.remove(_m_list,1)
        if #_m_list <= 0 then
            _m_list = nil
        end
    end
    
    local dat = music[m]
    media.loadMusic(dat.source, dat.loop)
    game.timer:after(dat.len+7, loadMusic)

end


local DESKTOP = love.system.getOS()~= "Android" and
love.system.getOS()~= "IOS"  
if not DESKTOP then
    
        love.window.setFullscreen(true)
end
    media.load(sfx_data)
    
----
----

do
    cfont = love.graphics.newFont("c")
    font20 = love.graphics.newFont("c",H(40))
    font13 = love.graphics.newFont("c",H(30))
    font8 = love.graphics.newFont("c",H(15))
    love.graphics.setFont(font8)
 
    
    gooi.setStyle({
        bgColor = {0,0,0},--250/255,1,252/255,1},colors.blue,
        fgColor = colors.white,
        showBorder = true,
        borderColor = colors.white,
        font = font8,
        mode3d = false
    })
end
    
game = toybox.Game("game")

function game:setup()
    self:setSource("splash_effect/assets/%s")
    loadMusic()
    media.sfx.cheer:play()
    self:add_room(Menu:new({}), true)
end

function game:restart()
    gooi.components = {}
    local k = Level:new({})
    
    self:add_room(k, true)
    self:set_room(k.name)
end

return game
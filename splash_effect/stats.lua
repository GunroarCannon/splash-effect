local Stats = class:extend("Stat")

function Stats:__init__(kwargs, parent)
    self.stats = kwargs or {}
    self._data = self.stats
    if parent then
        parent.stats = self.stats
    end
end

function Stats:add(name, value)
    self._data[name] = (self._data[name] or 0) + value
    if self._data[name] > self.max then
        warn(name..", is bigger than "..self.max.." at "..self._data[name])
    end
end

function Stats:get(name)
    return self._data[name]
end

return Stats
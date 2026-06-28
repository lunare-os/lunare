-- Set

Set = {}

function Set.__add(a, b)
    return a:union(b)
end

function Set.__div(a, b)
    return a:intersection(b)
end

function Set.__sub(a, b)
    return a:difference(b)
end

function Set.__pow(a, b)
    return a:symmetric_difference(b)
end

function Set.__lt(a, b)
    return a:is_proper_subset(b)
end

function Set.__le(a, b)
    return a:is_subset(b)
end

function Set.__eq(a, b)
    return #a:symmetric_difference(b) == 0
end

function Set:add(val)
    self[val] = true
end

function Set:remove(val)
    if not self[val] then
        error(val .. "is not in the set")
    end
    self[val] = nil
end

function Set:discard(val)
    self[val] = nil
end

function Set:clear()
    for k in pairs(self) do
        self[k] = nil
    end
end

function Set:update(...)
    for _, b in pairs({ ... }) do
        for k, _ in pairs(self:union(b)) do
            self[k] = true
        end
    end
end

-- function Set:intersection_update(...)
--     for _, b in pairs({ ... }) do
--         self = self:intersection(b)
--     end
-- end

-- function Set:difference_update(...)
--     for _, b in pairs({ ... }) do
--         self = self:difference(b)
--     end
-- end

-- function Set:symmetric_difference_update(...)
--     for _, b in pairs({ ... }) do
--         self = self:symmetric_difference(b)
--     end
-- end

function Set:union(b)
    if getmetatable(b) ~= Set then
        error("Set operations can only be performed on other sets")
    end
    local res = Set:new()
    for k, v in pairs(self) do
        if v == true then
            res[k] = true
        end
    end
    for k, v in pairs(b) do
        if v == true then
            res[k] = true
        end
    end
    return res
end

function Set:intersection(b)
    if getmetatable(self) ~= Set or getmetatable(b) ~= Set then
        error("Set operations can only be performed on other sets")
    end
    local res = Set:new()
    for k, v in pairs(self) do
        if v == true then
            res[k] = b[k]
        end
    end
    return res
end

function Set:difference(b)
    if getmetatable(self) ~= Set or getmetatable(b) ~= Set then
        error("Set operations can only be performed on other sets")
    end
    local res = Set:new()
    for k, v in pairs(self) do
        if v == true and not b[k] then
            res[k] = true
        end
    end
    return res
end

function Set:symmetric_difference(b)
    if getmetatable(self) ~= Set or getmetatable(b) ~= Set then
        error("Set operations can only be performed on other sets")
    end
    local res = Set:new()
    for k, v in pairs(self) do
        if v == true and not b[k] then
            res[k] = true
        end
    end
    for k, v in pairs(b) do
        if v == true and not self[k] then
            res[k] = true
        end
    end
    return res
end

function Set:is_subset(b)
    for k, v in pairs(self) do
        if v == true and not b[k] then
            return false
        end
    end
    return true
end

function Set:is_proper_subset(b)
    for k, v in pairs(self) do
        if v == true and not b[k] then
            return false
        end
    end
    return #self ~= #b
end

function Set:is_superset(b)
    for k, v in pairs(b) do
        if v == true and not self[k] then
            return false
        end
    end
    return true
end

function Set:is_proper_superset(b)
    for k, v in pairs(b) do
        if v == true and not self[k] then
            return false
        end
    end
    return #b ~= #self
end

function Set:new(l)
    local o = {}
    for _, v in pairs(l or {}) do
        o[v] = true
    end

    self.__index = self
    setmetatable(o, self)

    return o
end

-- Frozen Set

FrozenSet = Set:new()

function FrozenSet.__newindex()
    error("Frozen Set cannot be modified")
end

-- Queue

Queue = { _min_i = 0, _count = 0 }

function Queue.__len(self)
    return self._count
end

function Queue:put(val)
    self._count = self._count + 1
    self[self._min_i + self._count] = val
end

function Queue:get()
    if self._count == 0 then
        error("Queue is empty")
    end
    self._count = self._count - 1
    self._min_i = self._min_i + 1
    local val = self[self._min_i]
    self[self._min_i] = nil
    return val
end

function Queue:size()
    return self._count
end

function Queue:new()
    local o = { _min_i = 0, _count = 0 }
    self.__index = self
    setmetatable(o, self)
    return o
end

-- Deque

Deque = Queue:new()

function Deque:put_left(val)
    self._count = self._count + 1
    self._min_i = self._min_i - 1
    self[self._min_i + 1] = val
end

function Deque:get_right()
    if self._count == 0 then
        error("Queue is empty")
    end
    self._count = self._count - 1
    local val = self[self._min_i + self._count + 1]
    self[self._min_i + self._count + 1] = nil
    return val
end

-- DefaultTable

DefaultTable = {}

function DefaultTable:new(default)
    local df
    if type(default) ~= "function" then
        df = function()
            return default
        end
    else
        df = default
    end

    local o = { _d = df }
    local mt = {
        __index = function(self, k)
            if rawget(self, k) == nil then
                rawset(self, k, rawget(self, "_d")())
            end
            return rawget(self, k)
        end,
    }
    setmetatable(o, mt)

    return o
end

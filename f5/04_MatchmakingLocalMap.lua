local function ensure(parent, class, name)
	local object = parent:FindFirstChild(name)
	if object then
		assert(object:IsA(class), name .. " has the wrong class")
	else
		object = Instance.new(class)
		object.Name = name
		object.Parent = parent
	end
	return object
end
local object = ensure(assert(game:GetService("ServerScriptService"):FindFirstChild("GridironMatchmaking"), "Run chunk 01 first"), "ModuleScript", "MatchmakingLocalMap")
object.Source = [=[
local LocalMap = {}
LocalMap.__index = LocalMap

local function copy(value)
	if type(value) ~= "table" then
		return value
	end
	local result = {}
	for key, child in value do
		result[key] = copy(child)
	end
	return result
end

function LocalMap.new(clock)
	return setmetatable({ records = {}, now = clock }, LocalMap)
end

function LocalMap:GetAsync(key)
	local record = self.records[key]
	if record and record.expiresAt > self.now() then
		return copy(record.value)
	end
	self.records[key] = nil
	return nil
end

function LocalMap:UpdateAsync(key, transform, ttl)
	local value = transform(self:GetAsync(key))
	if value ~= nil then
		self.records[key] = { value = copy(value), expiresAt = self.now() + ttl }
	end
	return value
end

function LocalMap:sweep()
	for key, record in self.records do
		if record.expiresAt <= self.now() then
			self.records[key] = nil
		end
	end
end

return LocalMap
]=]

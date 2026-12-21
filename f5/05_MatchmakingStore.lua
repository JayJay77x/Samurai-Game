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
local object = ensure(assert(game:GetService("ServerScriptService"):FindFirstChild("GridironMatchmaking"), "Run chunk 01 first"), "ModuleScript", "MatchmakingStore")
object.Source = [=[
local Store = {}
Store.__index = Store

function Store.new(config, documents, admissions, clock, pause, jitter)
	return setmetatable({
		config = config, documents = documents, admissions = admissions,
		now = clock, pause = pause, jitter = jitter,
	}, Store)
end

function Store:retry(operation)
	local policy = self.config.StoreRetry
	for attempt = 1, policy.Attempts do
		local ok, value = pcall(operation)
		if ok then
			return true, value
		end
		if attempt < policy.Attempts then
			self.pause(math.min(policy.Max, policy.Initial * 2 ^ (attempt - 1)) * self.jitter())
		end
	end
	return false, nil
end

function Store:lock(userId, token, deadline)
	local key = tostring(userId)
	local ttl = math.max(1, math.ceil(deadline - self.now()))
	return self:retry(function()
		return self.admissions(userId):UpdateAsync(key, function(current)
			if current and current.token ~= token and current.deadline > self.now() then
				return nil
			end
			return { token = token, deadline = deadline }
		end, ttl)
	end)
end

function Store:unlock(userId, token)
	self:retry(function()
		return self.admissions(userId):UpdateAsync(tostring(userId), function(current)
			if current and current.token == token then
				return { token = "", deadline = 0 }
			end
			return nil
		end, 1)
	end)
end

function Store:read(key)
	return self:retry(function()
		return self.documents(key):GetAsync("state")
	end)
end

function Store:write(key, transform)
	return self:retry(function()
		return self.documents(key):UpdateAsync("state", function(doc)
			return transform(doc or { entries = {}, matches = {} }, self.now())
		end, self.config.DocumentTTL)
	end)
end

return Store
]=]

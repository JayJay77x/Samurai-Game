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
local object = ensure(assert(game:GetService("ServerScriptService"):FindFirstChild("GridironMatchmaking"), "Run chunk 01 first"), "ModuleScript", "MatchmakingArrival")
object.Source = [=[
local function resolveArrival(queue, privateId, userId, hints)
	if type(hints) ~= "table" or type(hints.matchId) ~= "string" or #hints.matchId > 64 then
		return nil
	end
	if hints.variant ~= nil and type(hints.variant) ~= "string" then
		return nil
	end
	local route = queue:route(hints.mode, hints.variant, hints.bucket)
	if not route then
		return nil
	end
	local ok, doc = queue.store:read(route.key)
	local match = ok and doc and doc.matches[hints.matchId]
	if not match or not match.roster or match.privateId ~= privateId or match.deadline <= queue.store.now() then
		return nil
	end
	for _, member in match.roster do
		if member.userId == userId then
			return { matchId = hints.matchId, mode = route.mode, variant = route.variant, bucket = route.bucket, roster = match.roster }, member
		end
	end
	return nil
end

return resolveArrival
]=]

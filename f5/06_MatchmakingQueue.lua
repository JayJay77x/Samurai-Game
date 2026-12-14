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
local object = ensure(assert(game:GetService("ServerScriptService"):FindFirstChild("GridironMatchmaking"), "Run chunk 01 first"), "ModuleScript", "MatchmakingQueue")
object.Source = [=[
local Queue = {}
Queue.__index = Queue

local function prune(doc, now)
	local dirty = false
	for id, match in doc.matches do
		if match.deadline <= now then
			for _, token in match.tokens do
				local entry = doc.entries[token]
				if entry and entry.matchId == id then
					if match.roster then
						doc.entries[token] = nil
					else
						entry.matchId = nil
					end
				end
			end
			doc.matches[id] = nil
			dirty = true
		end
	end
	for token, entry in doc.entries do
		if not entry.matchId and entry.expiresAt <= now then
			doc.entries[token] = nil
			dirty = true
		end
	end
	return dirty
end

local function choose(doc, rules, solo)
	local available = {}
	for token, entry in doc.entries do
		if not entry.matchId then
			table.insert(available, { token = token, entry = entry })
		end
	end
	table.sort(available, function(a, b)
		return a.entry.queuedAt < b.entry.queuedAt
			or (a.entry.queuedAt == b.entry.queuedAt and a.token < b.token)
	end)
	if solo then
		local first = available[1]
		return if first then { { item = first, team = 1 } } else nil
	end
	local stride = rules.TeamSize + 1
	local states = { [0] = { a = 0, b = 0 } }
	local order = { states[0] }
	for _, item in available do
		local size = #item.entry.users
		local tail = #order
		for i = 1, tail do
			local state = order[i]
			for team = 1, 2 do
				local a = state.a + (if team == 1 then size else 0)
				local b = state.b + (if team == 2 then size else 0)
				local key = a * stride + b
				if a < stride and b < stride and a + b <= rules.MaxPlayers and not states[key] then
					local nextState = { a = a, b = b, previous = state, item = item, team = team }
					states[key] = nextState
					table.insert(order, nextState)
				end
			end
		end
	end
	for size = math.min(rules.TeamSize, math.floor(rules.MaxPlayers / 2)), math.ceil(rules.MinPlayers / 2), -1 do
		local state = states[size * stride + size]
		if state then
			local selected = {}
			while state.item do
				table.insert(selected, { item = state.item, team = state.team })
				state = state.previous
			end
			return selected
		end
	end
	return nil
end

function Queue.new(config, store, id, solo)
	return setmetatable({ config = config, store = store, id = id, solo = solo }, Queue)
end

function Queue:route(mode, variant, bucket)
	if mode ~= "Park" and mode ~= "QuickMatch" and mode ~= "MainMatch" then
		return nil
	end
	local defaults = self.config[mode]
	local rules = defaults
	if mode == "Park" then
		variant = variant or defaults.DefaultVariant
		rules = defaults.Variants[variant]
		if not rules then
			return nil
		end
	elseif variant ~= nil then
		return nil
	end
	if type(bucket) ~= "number" or bucket % 1 ~= 0 or bucket < 1 or bucket > defaults.Buckets then
		return nil
	end
	return {
		key = mode .. "/" .. (variant or "-") .. "/" .. bucket,
		mode = mode, variant = variant, bucket = bucket,
		rules = rules, defaults = defaults,
	}
end

function Queue:enqueue(ticket)
	local route = ticket.route
	local expiresAt = ticket.expiresAt
	local gateDeadline = expiresAt + self.config.Teleport.DispatchSeconds + self.config.ClockSkewSeconds
	local acquired = {}
	for _, userId in ticket.users do
		local ok, result = self.store:lock(userId, ticket.token, gateDeadline)
		if not ok or not result or result.token ~= ticket.token then
			for _, locked in acquired do
				self.store:unlock(locked, ticket.token)
			end
			return false, if ok then "AlreadyQueued" else "ServiceBusy"
		end
		table.insert(acquired, userId)
	end
	local accepted = false
	local ok = self.store:write(route.key, function(doc, now)
		local dirty = prune(doc, now)
		accepted = doc.entries[ticket.token] ~= nil
		if accepted then
			return if dirty then doc else nil
		end
		local count = 0
		for _, entry in doc.entries do
			count += #entry.users
		end
		if expiresAt <= now or count + #ticket.users > self.config.BucketCapacity then
			return if dirty then doc else nil
		end
		accepted = true
		doc.entries[ticket.token] = {
			users = ticket.users, partyId = ticket.partyId, queuedAt = ticket.queuedAt, expiresAt = expiresAt,
		}
		return doc
	end)
	if ok and not accepted then
		self:release(ticket)
	end
	return ok and accepted, if not ok then "ServiceBusy" elseif not accepted then "QueueFull" else nil
end

function Queue:release(ticket)
	for _, userId in ticket.users do
		self.store:unlock(userId, ticket.token)
	end
end

function Queue:cancel(ticket)
	local cancelled = false
	local ok = self.store:write(ticket.route.key, function(doc, now)
		local dirty = prune(doc, now)
		local entry = doc.entries[ticket.token]
		cancelled = not entry or not entry.matchId
		if entry and cancelled then
			doc.entries[ticket.token] = nil
			dirty = true
		end
		return if dirty then doc else nil
	end)
	if ok and cancelled then
		self:release(ticket)
	end
	return ok and cancelled, if not ok then "ServiceBusy" elseif not cancelled then "MatchAlreadyClaimed" else nil
end

function Queue:claim(route, snapshot)
	if not snapshot then
		return nil
	end
	local needsPrune = prune(snapshot, self.store.now())
	for _, match in snapshot.matches do
		if not match.roster then
			if needsPrune then
				self.store:write(route.key, function(doc, now)
					return if prune(doc, now) then doc else nil
				end)
			end
			return nil
		end
	end
	if not choose(snapshot, route.rules, self.solo) then
		if needsPrune then
			self.store:write(route.key, function(doc, now)
				return if prune(doc, now) then doc else nil
			end)
		end
		return nil
	end
	local id = self.id()
	local ok, doc = self.store:write(route.key, function(current, now)
		local dirty = prune(current, now)
		for matchId, match in current.matches do
			if not match.roster then
				return if matchId == id or dirty then current else nil
			end
		end
		local selected = choose(current, route.rules, self.solo)
		if not selected then
			return if dirty then current else nil
		end
		local tokens = {}
		local teams = {}
		local deadline = now + self.config.ClaimSeconds
		for _, selection in selected do
			local token = selection.item.token
			local entry = selection.item.entry
			entry.matchId = id
			deadline = math.min(deadline, entry.expiresAt)
			table.insert(tokens, token)
			table.insert(teams, selection.team)
		end
		current.matches[id] = { tokens = tokens, teams = teams, deadline = deadline }
		return current
	end)
	if ok and doc and doc.matches[id] then
		return id, doc.matches[id].deadline
	end
	return nil, nil
end

function Queue:finish(route, id, code, privateId)
	return self.store:write(route.key, function(doc, now)
		local dirty = prune(doc, now)
		local match = doc.matches[id]
		if not match or match.roster then
			return if dirty then doc else nil
		end
		if not code then
			for _, token in match.tokens do
				doc.entries[token].matchId = nil
			end
			doc.matches[id] = nil
			return doc
		end
		local roster = {}
		for index, token in match.tokens do
			local entry = doc.entries[token]
			for _, userId in entry.users do
				table.insert(roster, { userId = userId, team = match.teams[index], partyId = entry.partyId })
			end
		end
		match.roster = roster
		match.teams = nil
		match.code = code
		match.privateId = privateId
		match.deadline = now + self.config.Teleport.DispatchSeconds
		return doc
	end)
end

function Queue:finishLocal(ticket, id)
	local ok = self.store:write(ticket.route.key, function(doc)
		local entry = doc.entries[ticket.token]
		if not entry or entry.matchId ~= id then
			return nil
		end
		doc.entries[ticket.token] = nil
		doc.matches[id] = nil
		return doc
	end)
	if ok then
		self:release(ticket)
	end
end

return Queue
]=]

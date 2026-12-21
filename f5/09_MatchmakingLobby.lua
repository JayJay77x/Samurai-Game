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
local object = ensure(assert(game:GetService("ServerScriptService"):FindFirstChild("GridironMatchmaking"), "Run chunk 01 first"), "ModuleScript", "MatchmakingLobby")
object.Source = [=[
local Lobby = {}
Lobby.__index = Lobby

function Lobby.new(queue, teleport, clock, id, playerFor, changed, spawn, jitter)
	return setmetatable({
		queue = queue, teleport = teleport, now = clock, id = id, playerFor = playerFor,
		changed = changed, spawn = spawn, jitter = jitter,
		tickets = {}, byUser = {}, states = {}, routes = {},
	}, Lobby)
end

function Lobby:status(userId)
	local party, invites = self.party:snapshot(userId)
	local state = self.states[userId]
	local ticket = self.byUser[userId]
	return {
		phase = if state then state.phase else "Idle",
		match = if state then state.match else nil,
		party = party, invites = invites, localMode = self.queue.solo,
		queue = if ticket then {
			ticketId = ticket.token, expiresAt = ticket.expiresAt,
			mode = ticket.route.mode, variant = ticket.route.variant,
		} else nil,
	}
end

function Lobby:emit(userId)
	if self.playerFor(userId) then
		self.changed(userId, self:status(userId))
	end
end

function Lobby:state(userId, phase, match)
	if self.playerFor(userId) then
		self.states[userId] = { phase = phase, match = match }
		self:emit(userId)
	end
end

function Lobby:stateTicket(ticket, phase)
	for _, userId in ticket.users do
		self:state(userId, phase)
	end
end

function Lobby:stop(ticket, phase)
	self.tickets[ticket.token] = nil
	for _, userId in ticket.users do
		if self.byUser[userId] == ticket then
			self.byUser[userId] = nil
			if phase then
				self:state(userId, phase)
			else
				self:emit(userId)
			end
		end
	end
end

function Lobby:join(userId, mode, variant)
	if type(mode) ~= "string" or (variant ~= nil and type(variant) ~= "string") then
		return false, "InvalidMode"
	end
	local route = self.queue:route(mode, variant, 1)
	if not route then
		return false, "InvalidMode"
	end
	local party = self.party:get(userId)
	if party and party.leaderId ~= userId then
		return false, "NotPartyLeader"
	end
	local users = if party then table.clone(party.members) else { userId }
	if #users > route.rules.TeamSize then
		return false, "PartyTooLargeForMode"
	end
	for _, id in users do
		if self.byUser[id] or not self.playerFor(id) then
			return false, "AlreadyQueued"
		end
	end
	local now = self.now()
	local buckets = route.defaults.Buckets
	local first = if self.queue.solo then 1 else userId % buckets + 1
	local ticket = {
		token = self.id(), users = users, leaderId = userId, partyId = if party then party.id else nil,
		route = self.queue:route(mode, variant, first), queuedAt = now,
		expiresAt = now + route.defaults.QueueTTL, phase = "Joining",
	}
	self.tickets[ticket.token] = ticket
	for _, id in users do
		self.byUser[id] = ticket
	end
	self:stateTicket(ticket, "JoiningQueue")
	local ok, errorCode
	for offset = 0, math.min(buckets, 3) - 1 do
		ticket.route = self.queue:route(mode, variant, (first - 1 + offset) % buckets + 1)
		ok, errorCode = self.queue:enqueue(ticket)
		if errorCode ~= "QueueFull" or ticket.cancelRequested then
			break
		end
	end
	if not ok and errorCode ~= "ServiceBusy" then
		self:stop(ticket, "Idle")
		return false, errorCode
	end
	ticket.phase = if ok then "Queued" else "Uncertain"
	if ticket.cancelRequested or not ok then
		local cancelled = self:cancel(ticket)
		if not cancelled and self.tickets[ticket.token] then
			self:stateTicket(ticket, "QueueUnavailable")
		end
		return false, if not ok then errorCode else "PartyChanged"
	end
	self:stateTicket(ticket, "Queued")
	return true
end

function Lobby:cancel(ticket)
	if ticket.phase == "Dispatching" or ticket.phase == "Starting" then
		return false, "MatchAlreadyClaimed"
	end
	if ticket.phase == "Joining" or ticket.phase == "Cancelling" then
		return false, "QueueBusy"
	end
	local previous = ticket.phase
	ticket.phase = "Cancelling"
	local ok, errorCode = self.queue:cancel(ticket)
	if ok then
		self:stop(ticket, "Idle")
	else
		ticket.phase = if errorCode == "MatchAlreadyClaimed" then "Queued" else previous
	end
	return ok, errorCode
end

function Lobby:leave(userId)
	local ticket = self.byUser[userId]
	if not ticket then
		return true
	end
	if ticket.leaderId ~= userId then
		return false, "NotPartyLeader"
	end
	return self:cancel(ticket)
end

function Lobby:remove(userId)
	self.states[userId] = nil
	self.teleport:remove(userId)
	local ticket = self.byUser[userId]
	if ticket and ticket.phase ~= "Dispatching" and ticket.phase ~= "Starting" then
		ticket.cancelRequested = true
		self.spawn(function()
			self:cancel(ticket)
		end)
	end
	self.party:remove(userId)
end

function Lobby:dispatch(ticket, id, match)
	ticket.phase = "Starting"
	self.spawn(function()
		if ticket.cancelRequested or not self.teleport:start(ticket, id, match) then
			self:stop(ticket, "PartyChanged")
		elseif self.queue.solo then
			self.queue:finishLocal(ticket, id)
			self:stop(ticket)
		else
			ticket.phase = "Dispatching"
		end
	end)
end

function Lobby:poll(worker, tickets)
	local route = worker.route
	local ok, doc = self.queue.store:read(route.key)
	worker.failures = if ok then 0 else math.min(4, worker.failures + 1)
	worker.nextAt = self.now() + self.queue.config.PollSeconds * 2 ^ worker.failures * self.jitter()
	if not ok then
		for _, ticket in tickets do
			local cutoff = ticket.expiresAt + self.queue.config.Teleport.DispatchSeconds
			if (ticket.phase == "Queued" or ticket.phase == "Uncertain") and self.now() >= cutoff then
				self:stop(ticket, "QueueUnavailable")
			end
		end
		return
	end
	for _, ticket in tickets do
		if ticket.phase == "Queued" or ticket.phase == "Uncertain" then
			local entry = doc and doc.entries[ticket.token]
			local match = entry and entry.matchId and doc.matches[entry.matchId]
			if match and match.roster and match.deadline > self.now() then
				self:dispatch(ticket, entry.matchId, match)
			elseif ticket.cancelRequested or ticket.phase == "Uncertain" then
				self:cancel(ticket)
			elseif not entry or (entry.expiresAt <= self.now() and (not match or match.deadline <= self.now())) then
				self:cancel(ticket)
				if not self.tickets[ticket.token] then
					self:stateTicket(ticket, "QueueExpired")
				end
			end
		end
	end
	local id, deadline = self.queue:claim(route, doc)
	if id then
		local code, privateId = self.teleport:reserve(route.defaults.PlaceId, deadline)
		if code then
			self.queue:finish(route, id, code, privateId)
			worker.nextAt = self.now()
		end
	end
end

function Lobby:tick()
	self.party:sweep()
	local grouped = {}
	for _, ticket in self.tickets do
		if ticket.phase == "Dispatching" and not ticket.stepping then
			ticket.stepping = true
			self.spawn(function()
				self.teleport:stepTicket(ticket.token)
				ticket.stepping = false
				if not self.teleport:active(ticket.token) then
					self:stop(ticket)
				end
			end)
		elseif ticket.phase == "Queued" or ticket.phase == "Uncertain" then
			local key = ticket.route.key
			grouped[key] = grouped[key] or {}
			table.insert(grouped[key], ticket)
		end
	end
	for key, worker in self.routes do
		if not worker.running and not grouped[key] then
			self.routes[key] = nil
		end
	end
	for key, tickets in grouped do
		local worker = self.routes[key]
		if not worker then
			worker = { route = tickets[1].route, failures = 0, nextAt = 0 }
			self.routes[key] = worker
		end
		if not worker.running and worker.nextAt <= self.now() then
			worker.running = true
			self.spawn(function()
				self:poll(worker, tickets)
				worker.running = false
			end)
		end
	end
end

return Lobby
]=]

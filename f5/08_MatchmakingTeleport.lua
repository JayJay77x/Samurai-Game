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
local object = ensure(assert(game:GetService("ServerScriptService"):FindFirstChild("GridironMatchmaking"), "Run chunk 01 first"), "ModuleScript", "MatchmakingTeleport")
object.Source = [=[
local Teleport = {}
Teleport.__index = Teleport

function Teleport.new(policy, service, options, clock, pause, jitter, playerFor, onState, localStart)
	return setmetatable({
		policy = policy, service = service, options = options, now = clock, pause = pause,
		jitter = jitter, playerFor = playerFor, onState = onState, localStart = localStart,
		jobs = {}, byUser = {},
	}, Teleport)
end

function Teleport:delay(attempt)
	return math.min(self.policy.Max, self.policy.Initial * 2 ^ (attempt - 1)) * self.jitter()
end

function Teleport:reserve(placeId, deadline)
	if not self.service then
		return "local", "local"
	end
	for attempt = 1, self.policy.Attempts do
		if self.now() >= deadline then
			break
		end
		local ok, code, privateId = pcall(function()
			return self.service:ReserveServer(placeId)
		end)
		if ok and type(code) == "string" and code ~= "" and type(privateId) == "string" then
			return code, privateId
		end
		local delay = self:delay(attempt)
		if attempt < self.policy.Attempts and self.now() + delay < deadline then
			self.pause(delay)
		else
			break
		end
	end
	return nil, nil
end

function Teleport:start(ticket, matchId, match)
	local route = ticket.route
	local data = { matchId = matchId, mode = route.mode, variant = route.variant, bucket = route.bucket, roster = match.roster }
	local players = {}
	local members = {}
	for _, id in ticket.users do
		local player = self.playerFor(id)
		if not player or self.byUser[id] or self.now() >= match.deadline then
			return false
		end
		table.insert(players, player)
		members[id] = { player = player, attempts = 0, nextAt = self.now() }
	end
	if not self.service then
		self.localStart(data, players)
		for _, id in ticket.users do
			self.onState(id, "MatchStarted", data)
		end
		return true
	end
	local job = {
		data = data, placeId = route.defaults.PlaceId, code = match.code,
		deadline = match.deadline, members = members, serial = 0,
	}
	self.jobs[ticket.token] = job
	for _, id in ticket.users do
		self.byUser[id] = job
		self.onState(id, "Teleporting", data)
	end
	self:step(job)
	return true
end

function Teleport:complete(job, id, message)
	job.members[id] = nil
	if self.byUser[id] == job then
		self.byUser[id] = nil
	end
	if message then
		self.onState(id, "TeleportFailed", job.data)
	end
end

function Teleport:retryMember(job, id, serial, canRetry)
	local member = job.members[id]
	if not member or member.serial ~= serial or member.nextAt then
		return
	end
	local nextAt = self.now() + self:delay(member.attempts)
	if not canRetry or member.attempts >= self.policy.Attempts or nextAt >= job.deadline then
		self:complete(job, id, true)
		return
	end
	member.nextAt = nextAt
	self.onState(id, "TeleportRetry", job.data)
end

function Teleport:initFailed(player, result, placeId, options)
	local job = self.byUser[player.UserId]
	if not job or placeId ~= job.placeId or not options or options.ReservedServerAccessCode ~= job.code then
		return
	end
	local ok, data = pcall(function()
		return options:GetTeleportData()
	end)
	if not ok or type(data) ~= "table" or data.matchId ~= job.data.matchId then
		return
	end
	local name = result.Name
	self:retryMember(job, player.UserId, data.attempt, name == "Failure" or name == "Flooded" or name == "GameFull")
end

function Teleport:step(job)
	if job.inFlight then
		return
	end
	local ids = {}
	local players = {}
	job.serial += 1
	local serial = job.serial
	for id, member in job.members do
		if self.playerFor(id) ~= member.player then
			self:complete(job, id, false)
		elseif self.now() >= job.deadline then
			self:complete(job, id, true)
		elseif member.nextAt and self.now() >= member.nextAt then
			member.nextAt = nil
			member.attempts += 1
			member.serial = serial
			table.insert(ids, id)
			table.insert(players, member.player)
		end
	end
	if #players == 0 then
		return
	end
	job.inFlight = true
	local ok = pcall(function()
		local options = self.options()
		local data = table.clone(job.data)
		data.attempt = serial
		options.ReservedServerAccessCode = job.code
		options:SetTeleportData(data)
		self.service:TeleportAsync(job.placeId, players, options)
	end)
	job.inFlight = false
	if not ok then
		for _, id in ids do
			self:retryMember(job, id, serial, true)
		end
	end
end

function Teleport:active(token)
	local job = self.jobs[token]
	return job ~= nil and (job.inFlight or next(job.members) ~= nil)
end

function Teleport:stepTicket(token)
	local job = self.jobs[token]
	if job then
		self:step(job)
		if not self:active(token) then
			self.jobs[token] = nil
		end
	end
end

function Teleport:remove(userId)
	local job = self.byUser[userId]
	if job then
		self:complete(job, userId, false)
	end
end

return Teleport
]=]

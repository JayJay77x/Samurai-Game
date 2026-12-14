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
local object = ensure(assert(game:GetService("ServerScriptService"):FindFirstChild("GridironMatchmaking"), "Run chunk 01 first"), "ModuleScript", "MatchmakingParty")
object.Source = [=[
local Party = {}
Party.__index = Party

function Party.new(config, clock, id, online, busy, changed)
	return setmetatable({
		config = config, now = clock, id = id, online = online, busy = busy, changed = changed,
		parties = {}, byUser = {}, invitations = {},
	}, Party)
end

function Party:get(userId)
	return self.byUser[userId]
end

function Party:notify(party)
	for _, id in party.members do
		self.changed(id)
	end
end

function Party:snapshot(userId)
	local party = self.byUser[userId]
	local invites = {}
	for partyId, expiresAt in self.invitations[userId] or {} do
		local invited = self.parties[partyId]
		if invited and expiresAt > self.now() then
			table.insert(invites, { partyId = partyId, leaderId = invited.leaderId, expiresAt = expiresAt })
		end
	end
	return if party then { id = party.id, leaderId = party.leaderId, members = table.clone(party.members) } else nil, invites
end

function Party:revoke(partyId)
	local changed = {}
	for userId, invites in self.invitations do
		if invites[partyId] then
			invites[partyId] = nil
			table.insert(changed, userId)
		end
	end
	for _, userId in changed do
		self.changed(userId)
	end
end

function Party:remove(userId)
	self.invitations[userId] = nil
	local party = self.byUser[userId]
	if not party then
		return
	end
	self.byUser[userId] = nil
	table.remove(party.members, table.find(party.members, userId))
	if #party.members == 0 then
		self.parties[party.id] = nil
		self:revoke(party.id)
	elseif party.leaderId == userId then
		party.leaderId = party.members[1]
	end
	self:notify(party)
	self.changed(userId)
end

function Party:action(userId, action, target)
	local party = self.byUser[userId]
	if self.busy(userId) then
		return false, "PartyQueued"
	end
	if action == "Create" then
		if party then
			return false, "AlreadyInParty"
		end
		local id = self.id()
		party = { id = id, leaderId = userId, members = { userId } }
		self.parties[id] = party
		self.byUser[userId] = party
		self.invitations[userId] = nil
		self.changed(userId)
		return true
	end
	if action == "Accept" then
		if party then
			return false, "AlreadyInParty"
		end
		local invitations = self.invitations[userId]
		local expiresAt = invitations and invitations[target]
		local invited = self.parties[target]
		if not invited or not expiresAt or expiresAt <= self.now() then
			return false, "InvalidInvite"
		end
		if self.busy(invited.leaderId) then
			return false, "PartyQueued"
		end
		if #invited.members >= self.config.PartyMaxSize then
			return false, "PartyFull"
		end
		self.invitations[userId] = nil
		self.byUser[userId] = invited
		table.insert(invited.members, userId)
		self:notify(invited)
		return true
	end
	if not party then
		return false, "NotInParty"
	end
	if action == "Leave" then
		self:remove(userId)
		return true
	end
	if party.leaderId ~= userId then
		return false, "NotPartyLeader"
	end
	if action == "Invite" then
		if not self.online(target) or self.byUser[target] or self.busy(target) then
			return false, "PlayerUnavailable"
		end
		if #party.members >= self.config.PartyMaxSize then
			return false, "PartyFull"
		end
		local invites = self.invitations[target] or {}
		self.invitations[target] = invites
		invites[party.id] = self.now() + self.config.InviteSeconds
		self.changed(target)
		return true
	end
	if action == "Kick" then
		if target == userId or self.byUser[target] ~= party then
			return false, "InvalidMember"
		end
		self:remove(target)
		return true
	end
	if action == "Disband" then
		self.parties[party.id] = nil
		for _, id in party.members do
			self.byUser[id] = nil
		end
		self:revoke(party.id)
		self:notify(party)
		return true
	end
	return false, "InvalidAction"
end

function Party:sweep()
	for userId, invites in self.invitations do
		local dirty = false
		for id, expiresAt in invites do
			if expiresAt <= self.now() then
				invites[id] = nil
				dirty = true
			end
		end
		if next(invites) == nil then
			self.invitations[userId] = nil
		end
		if dirty then
			self.changed(userId)
		end
	end
end

return Party
]=]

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
local object = ensure(assert(game:GetService("ServerScriptService"):FindFirstChild("GridironMatchmaking"), "Run chunk 01 first"), "Script", "MatchmakingServer")
object.Source = [=[
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")

local packageFolder = script.Parent
local config = require(ReplicatedStorage:WaitForChild("MatchmakingConfig"))
local Store = require(packageFolder:WaitForChild("MatchmakingStore"))
local Queue = require(packageFolder:WaitForChild("MatchmakingQueue"))
local Teleport = require(packageFolder:WaitForChild("MatchmakingTeleport"))
local LocalMap = require(packageFolder:WaitForChild("MatchmakingLocalMap"))
local Party = require(packageFolder:WaitForChild("MatchmakingParty"))
local Lobby = require(packageFolder:WaitForChild("MatchmakingLobby"))
local resolveArrival = require(packageFolder:WaitForChild("MatchmakingArrival"))

local remotes = ReplicatedStorage:WaitForChild("MatchmakingRemotes")
local queueRemote = remotes:WaitForChild("QueueForMatch")
local leaveRemote = remotes:WaitForChild("LeaveQueue")
local partyRemote = remotes:WaitForChild("PartyAction")
local statusRemote = remotes:WaitForChild("GetQueueStatus")
local stateRemote = remotes:WaitForChild("MatchmakingStateChanged")
local started = packageFolder:WaitForChild("MatchmakingMatchStarted")
local arrived = packageFolder:WaitForChild("MatchmakingPlayerArrived")

local function clock()
	return workspace:GetServerTimeNow()
end

local function guid()
	return HttpService:GenerateGUID(false)
end

local random = Random.new()
local function jitter()
	return random:NextNumber(0.85, 1.15)
end

local memoryService, teleportService
if not RunService:IsStudio() then
	local available, memory, teleport = pcall(function()
		local ms = game:GetService("MemoryStoreService")
		local ts = game:GetService("TeleportService")
		assert(type(ms.GetSortedMap) == "function"
			and type(ts.ReserveServer) == "function" and type(ts.TeleportAsync) == "function")
		return ms, ts
	end)
	if available then
		memoryService, teleportService = memory, teleport
	else
		warn("Gridiron matchmaking services unavailable; using local matches")
	end
end

local maps = {}
local function mapFor(name)
	local map = maps[name]
	if not map then
		map = if memoryService then memoryService:GetSortedMap(config.Namespace .. "/" .. name) else LocalMap.new(clock)
		maps[name] = map
	end
	return map
end

local store = Store.new(config, function(key)
	return mapFor("q/" .. key)
end, function(userId)
	return mapFor("a/" .. userId % 64)
end, clock, task.wait, jitter)
local queue = Queue.new(config, store, guid, not memoryService)

local isReserved = not RunService:IsStudio() and game.PrivateServerId ~= "" and game.PrivateServerOwnerId == 0
if isReserved then
	local function notLobby()
		return { ok = false, error = "NotLobby" }
	end
	queueRemote.OnServerInvoke = notLobby
	leaveRemote.OnServerInvoke = notLobby
	partyRemote.OnServerInvoke = notLobby
	statusRemote.OnServerInvoke = notLobby
	local seen = {}
	local function onArrival(player)
		local userId = player.UserId
		if seen[userId] == player then
			return
		end
		seen[userId] = player
		local ok, joinData = pcall(player.GetJoinData, player)
		if not ok then
			return
		end
		local match, member = resolveArrival(queue, game.PrivateServerId, userId, joinData.TeleportData)
		if match and seen[userId] == player and player.Parent == Players then
			arrived:Fire(player, match, member)
		end
	end
	Players.PlayerRemoving:Connect(function(player)
		seen[player.UserId] = nil
	end)
	Players.PlayerAdded:Connect(onArrival)
	for _, player in Players:GetPlayers() do
		task.spawn(onArrival, player)
	end
	return
end

local online = {}
local limits = {}
local function playerFor(userId)
	return online[userId]
end

local lobby
local teleport = Teleport.new(config.Teleport, teleportService, function()
	return Instance.new("TeleportOptions")
end, clock, task.wait, jitter, playerFor, function(userId, phase, match)
	lobby:state(userId, phase, match)
end, function(data, players)
	started:Fire(data, players)
end)

lobby = Lobby.new(queue, teleport, clock, guid, playerFor, function(userId, status)
	local player = playerFor(userId)
	if player then
		stateRemote:FireClient(player, status)
	end
end, task.spawn, jitter)
lobby.party = Party.new(config, clock, guid, playerFor, function(userId)
	return lobby.byUser[userId] ~= nil
end, function(userId)
	lobby:emit(userId)
end)

local function onJoin(player)
	online[player.UserId] = player
end
Players.PlayerAdded:Connect(onJoin)
Players.PlayerRemoving:Connect(function(player)
	online[player.UserId] = nil
	limits[player.UserId] = nil
	lobby:remove(player.UserId)
end)
for _, player in Players:GetPlayers() do
	onJoin(player)
end

if teleportService then
	teleportService.TeleportInitFailed:Connect(function(player, result, _, placeId, options)
		teleport:initFailed(player, result, placeId, options)
	end)
end

local function allow(userId)
	local now = clock()
	local limit = limits[userId]
	if not limit then
		limit = { remaining = 8, at = now }
		limits[userId] = limit
	end
	limit.remaining = math.min(8, limit.remaining + math.max(0, now - limit.at) * 2)
	limit.at = now
	if limit.remaining < 1 then
		return false
	end
	limit.remaining -= 1
	return true
end

local function remote(body)
	return function(player, ...)
		local userId = player.UserId
		if playerFor(userId) ~= player then
			return { ok = false, error = "PlayerUnavailable" }
		end
		if not allow(userId) then
			return { ok = false, error = "RateLimited" }
		end
		local ok, errorCode = body(userId, ...)
		return { ok = ok, error = errorCode, status = lobby:status(userId) }
	end
end

queueRemote.OnServerInvoke = remote(function(userId, mode, variant)
	return lobby:join(userId, mode, variant)
end)
leaveRemote.OnServerInvoke = remote(function(userId)
	return lobby:leave(userId)
end)
partyRemote.OnServerInvoke = remote(function(userId, action, target)
	if action == "Invite" or action == "Kick" then
		if type(target) ~= "number" or target % 1 ~= 0 or math.abs(target) > 2 ^ 53 then
			return false, "InvalidTarget"
		end
	elseif action == "Accept" then
		if type(target) ~= "string" or #target > 64 then
			return false, "InvalidTarget"
		end
	elseif action ~= "Create" and action ~= "Leave" and action ~= "Disband" then
		return false, "InvalidAction"
	end
	return lobby.party:action(userId, action, target)
end)
statusRemote.OnServerInvoke = remote(function()
	return true
end)

local nextSweep = clock() + config.DocumentTTL
while true do
	lobby:tick()
	if not memoryService and clock() >= nextSweep then
		for _, map in maps do
			map:sweep()
		end
		nextSweep = clock() + config.DocumentTTL
	end
	task.wait(0.5)
end
]=]
object.Disabled = false

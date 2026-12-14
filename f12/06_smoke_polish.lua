local prefix = "[GridironFix][06] "
local marker = "-- GridironQA: lobby, playable zones, visible grants and pass arc v4"
if game.PlaceId ~= 113912396823399 or game:GetService("RunService"):IsRunning() then
	warn(prefix .. "Open Gridiron in Edit mode.")
	return
end
local storage = game:GetService("ServerStorage")
local arena = storage:FindFirstChild("GridironQA_MatchArenaV3")
local protocol = storage:FindFirstChild("GridironQA_MatchProtocolV3")
local runtime = storage:FindFirstChild("GridironQA_SoloRuntimeV2")
local match
for _, root in { game:GetService("ServerScriptService"), game:GetService("ReplicatedStorage"), storage } do
	for _, item in root:GetDescendants() do
		if item.Name == "MatchService" and item:IsA("LuaSourceContainer") then
			if match then warn(prefix .. "Ambiguous MatchService."); return end
			match = item
		end
	end
end
local function valid(item, expected)
	return item and item:IsA("ModuleScript") and item.Source:find(expected, 1, true)
end
if not valid(arena, "-- GridironQA: physical football and end-zone detection v3")
	or not valid(protocol, "-- GridironQA: phase/actions/rewards protocol v3")
	or not valid(runtime, "-- GridironQA: six-stage solo runtime v3")
	or not valid(match, "-- GridironQA: six-stage mode helpers v3") then
	warn(prefix .. "Expected the installed 05a–d modules; no changes.")
	return
end

local flight = arena.Source:find("Flight = flight", 1, true) ~= nil
local pending = {}
local function stage(item, edits)
	local source = item.Source
	if source:find(marker, 1, true) then return end
	for _, edit in edits do
		if edit[3] ~= nil and edit[3] ~= flight then continue end
		local first, last = source:find(edit[1], 1, true)
		assert(first and not source:find(edit[1], last + 1, true),
			item.Name .. ": expected one anchor " .. edit[1]:match("[^\n]+"))
		source = source:sub(1, first - 1) .. edit[2] .. source:sub(last + 1)
	end
	pending[item] = source .. "\n" .. marker .. "\n"
end

local ok, message = pcall(function()
	stage(arena, {
		{ "function Arena.open(folder", [=[
local function playable(obj)
	local venue
	while obj and obj ~= world do
		local n = obj.Name:lower():gsub("[%s_%-]", "")
		if n == "gridironshowcasestage" or n:find("pylon", 1, true) or n:find("sidelinewall", 1, true) then
			return nil, true
		end
		if not venue and (n:match("^pickupcourt%d*$") or n:match("^court%d*$") or n:match("^footballfield%d*$")
			or n:match("^gridironfield%d*$") or n:match("^field%d*$") or n == "turf" or n == "pitch") then venue = obj end
		obj = obj.Parent
	end
	return venue, false
end

function Arena.open(folder]=] },
		{ 'if obj:IsA("BasePart") then\n\t\t\tlocal side', 'local venue, excluded = playable(obj)\n\t\tif not excluded and obj:IsA("BasePart") then\n\t\t\tlocal side' },
		{ "if side then\n", "if side and venue then\n" },
		{ "local group = groups[obj.Parent]", "local group = groups[venue]" },
		{ "groups[obj.Parent] = group", "groups[venue] = group" },
		{ "Spawn = spawn, Advance", "TurfY = center.Y, Spawn = spawn, Advance", false },
		{ "(destination - physical.Position) / 1.1 + up * 20", "(destination - physical.Position) / 2.2 + up * 30", false },
		{ "step / 1.1", "step / 2.2", true },
		{ "32 * progress", "4 * math.max(16, center.Y + 16 - (origin.Y + destination.Y) / 2) * progress", true },
	})
	stage(protocol, {
		{ "amount, services, method)", "amount, services, method, visible)" },
		{ "and api[method]", 'and (api[method] or api[(method:gsub("^Add", "Grant"))])' },
		{ "\n\tbalance(player, key, amount)", "\n\tif not visible then balance(player, key, amount) end" },
		{ "function Protocol.reward(player", [=[
local function visibleCredit(player, key, amount, services, method)
	local before = {}
	local function visitValues(callback)
		for _, root in { player, player:FindFirstChild("leaderstats") } do
			for _, item in root:GetChildren() do
				if item.Name == key and (item:IsA("IntValue") or item:IsA("NumberValue")) then
					callback(item)
				end
			end
		end
	end
	visitValues(function(item) before[item] = item.Value end)
	local attr = player:GetAttribute(key)
	credit(player, key, amount, services, method, true)
	local after = player:GetAttribute(key)
	local largest = if type(after) == "number" then after else 0
	visitValues(function(item)
		local baseline = before[item]
		if baseline ~= nil then item.Value = math.max(item.Value, baseline + amount) end
		largest = math.max(largest, item.Value)
	end)
	player:SetAttribute(key, math.max(largest, if type(attr) == "number" then attr + amount else amount))
	return amount
end

function Protocol.reward(player]=] },
		{ 'Coins = credit(player, "Coins", 10, { "CurrencyService", "EconomyService" }',
		  'Coins = visibleCredit(player, "Coins", 10, { "PlayerDataService", "CurrencyService", "EconomyService" }' },
		{ 'XP = credit(player, "XP", 15, { "XPService", "ProgressionService" }',
		  'XP = visibleCredit(player, "XP", 15, { "PlayerDataService", "XPService", "ProgressionService", "CurrencyService" }' },
	})
	stage(runtime, {
		{ "local active, handler", "local active, handler, pendingLobby" },
		{ "function Runtime.action(player, name, target)\n", [=[
function Runtime.action(player, name, target)
	if player == nil and name == "lobby" then
		player = if pendingLobby then pendingLobby.Player elseif active then active.Player else nil
	end
	if pendingLobby and pendingLobby.Player == player and name == "lobby" then return pendingLobby.Return() end
]=] },
		{ '\n\tlocal character = player.Character', '\n\tif pendingLobby then pendingLobby.Return() end\n\tlocal character = player.Character' },
		{ "\n\tlocal duration = option", "\n\tlocal lobbyDelay = option(config.LobbySeconds, 2.5, 0.1, 12)\n\tlocal duration = option" },
		{ "local function done(reason, reward)", "local function done(reason, reward, immediate)" },
		{ 'send("Ended")\n\t\tif reward and player.Parent == players then Protocol.reward(player, state, module) end\n\t\tactive = nil', [=[
state.Football = nil
		send("Ended")
		if reward and player.Parent == players then
			local credited, err = pcall(Protocol.reward, player, state, module)
			if not credited then warn("[GridironFix] " .. tostring(err)) end
		end
		active = nil
		local clock
		local function lobby()
			if clock then clock:Disconnect() end
			pendingLobby = nil
			send("Lobby")
			return true
		end
		if immediate then return lobby() end
		pendingLobby = { Player = player, Return = lobby }
		local waited = 0
		clock = run.Heartbeat:Connect(function(dt)
			waited += dt
			if waited >= lobbyDelay then lobby() end
		end)]=] },
		{ "Target = destination, Time = 0", "Target = destination, Time = 0,\n\t\t\tArc = math.max(16, arena.TurfY + 16 - (origin.Y + destination.Y) / 2)", false },
		{ "flight.Time / 1.1", "flight.Time / 2.2", false },
		{ "8 * 4 * t", "flight.Arc * 4 * t", false },
		{ "liveTime >= 2.5", "liveTime >= 0.65" },
		{ 'action = action:lower()\n', 'action = action:lower()\n\t\t\tif action == "lobby" then return done("LeftMatch", false, true) end\n' },
	})
	stage(match, {
		{ 'CarryBall = "carry" }', 'CarryBall = "carry",\n\t\tReturnToPark = "lobby", ReturnToLobby = "lobby", LeaveMatch = "lobby" }' },
		{ "if service[key] == nil then\n\t\t\tservice[key] = function", 'if service[key] == nil or verb == "lobby" then\n\t\t\tlocal existing = service[key]\n\t\t\tservice[key] = function' },
		{ 'if not api then return false, "Play server required" end\n\t\t\t\tif a == service', [=[
if verb == "lobby" then
					if api and api.action(if a == service then b else a, verb) then return true end
					if type(existing) == "function" then return existing(a, b, c) end
					return false, "No active solo match"
				end
				if not api then return false, "Play server required" end
				if a == service]=] },
	})
end)
if not ok then warn(prefix .. tostring(message) .. "; no changes."); return end
local changed = 0
for item, source in pending do
	item.Source = source
	changed += 1
end
print(prefix .. "Modules updated: " .. changed)

local prefix = "[GridironFix][05a] "
if game.PlaceId ~= 113912396823399 or game:GetService("RunService"):IsRunning() then
	warn(prefix .. "Open Gridiron in Edit mode.")
	return
end
local storage = game:GetService("ServerStorage")
local shared = game:GetService("ReplicatedStorage")
local name = "GridironQA_MatchProtocolV3"
local source = [==[
-- GridironQA: phase/actions/rewards protocol v3
local world = game:GetService("Workspace")
local shared = game:GetService("ReplicatedStorage")
local http = game:GetService("HttpService")
local Protocol = {}

local function visit(names, callback)
	for _, root in { shared, world } do
		for _, item in root:GetDescendants() do
			if item:IsA("RemoteEvent") and table.find(names, item.Name) then callback(item, item.Name) end
		end
	end
end

local function mirror(root, key, value)
	root:SetAttribute(key, value)
	local item = root:FindFirstChild(key)
	if item and item:IsA("StringValue") and type(value) == "string" then item.Value = value end
end

function Protocol.publish(state, module, changed)
	for _, root in { module, world, shared } do
		for _, key in { "Phase", "Stage", "MatchPhase", "MatchState", "Mode", "Countdown", "Clock", "TimeRemaining",
			"HomeScore", "AwayScore", "Passed", "PassComplete", "IsCarrying", "BallCarrier", "Touchdown", "TouchdownTeam" } do
			mirror(root, key, state[key])
		end
	end
	if changed then
		local snapshot = { Phase = state.Phase, MatchPhase = state.Phase, MatchState = state.Phase,
			Stage = state.Phase, HomeScore = state.HomeScore, AwayScore = state.AwayScore }
		visit({ "MatchState", "MatchPhase", "Phase", "MatchStateChanged", "PhaseChanged" }, function(remote)
			remote:FireAllClients(state.Phase, snapshot)
		end)
		if state.Phase == "Touchdown" then
			visit({ "Touchdown", "TouchdownEvent" }, function(remote)
				remote:FireAllClients(state.TouchdownTeam, state.HomeScore, state.AwayScore)
			end)
		end
	end
end

function Protocol.clearRewards(player, module)
	for _, root in { player, module, world, shared } do
		for _, key in { "PostGameRewards", "MatchRewards" } do
			root:SetAttribute(key, nil)
			local item = root:FindFirstChild(key)
			if item and item:IsA("StringValue") then item.Value = "" end
		end
	end
end

function Protocol.connect(player, action)
	local connections = {}
	local routes = { MatchAction = "", Snap = "snap", SnapBall = "snap", Pass = "pass",
		PassBall = "pass", Throw = "pass", ThrowBall = "pass", CarryBall = "carry" }
	local names = {}
	for name in routes do table.insert(names, name) end
	visit(names, function(remote, name)
		table.insert(connections, remote.OnServerEvent:Connect(function(sender, first, second)
			if sender ~= player then return end
			if name == "MatchAction" then
				if type(first) == "table" then action(first.Action or first.action, first.Target or first.target)
				else action(first, second) end
			else
				action(routes[name], first)
			end
		end))
	end)
	return connections
end

local function balance(player, key, amount)
	local stats = player:FindFirstChild("leaderstats")
	local item = (stats and stats:FindFirstChild(key)) or player:FindFirstChild(key)
	if item and (item:IsA("IntValue") or item:IsA("NumberValue")) then
		item.Value += amount
	else
		local current = player:GetAttribute(key)
		player:SetAttribute(key, (if type(current) == "number" then current else 0) + amount)
	end
end

local function credit(player, key, amount, services, method)
	for _, root in { game:GetService("ServerScriptService"), game:GetService("ServerStorage"), shared } do
		for _, mod in root:GetDescendants() do
			if mod:IsA("ModuleScript") and table.find(services, mod.Name) then
				local loaded, api = pcall(require, mod)
				local fn = loaded and type(api) == "table" and api[method]
				if type(fn) == "function" then
					local params = debug.info(fn, "a")
					local ok, result
					if params >= 3 then ok, result = pcall(fn, api, player, amount)
					else ok, result = pcall(fn, player, amount) end
					if not ok or result == false then
						warn("[GridironFix] " .. mod.Name .. "." .. method .. " failed; not retrying a possible grant.")
						return 0
					end
					return amount
				end
			end
		end
	end
	balance(player, key, amount)
	return amount
end

function Protocol.reward(player, state, module)
	if state.Rewarded then return end
	state.Rewarded = true
	local reward = {
		Coins = credit(player, "Coins", 10, { "CurrencyService", "EconomyService" }, "AddCoins"),
		XP = credit(player, "XP", 15, { "XPService", "ProgressionService" }, "AddXP"),
		Rep = credit(player, "Rep", 1, { "RepService" }, "AddRep"),
	}
	state.Rewards, state.PostGameRewards, state.MatchRewards = reward, reward, reward
	local encoded = http:JSONEncode(reward)
	for _, root in { player, module, world, shared } do
		for _, key in { "PostGameRewards", "MatchRewards" } do mirror(root, key, encoded) end
	end
	visit({ "PostGameRewards", "MatchRewards" }, function(remote)
		remote:FireClient(player, reward)
	end)
end

return Protocol
]==]
local existing = storage:FindFirstChild(name)
if existing and (not existing:IsA("ModuleScript") or existing.Source ~= source) then
	warn(prefix .. "Protocol path occupied; no changes.")
	return
end
if not existing then
	local module = Instance.new("ModuleScript")
	module.Name, module.Source, module.Parent = name, source, storage
end
local folder = shared:FindFirstChild("Remotes")
for _, root in { shared, folder } do
	if root == shared or root:IsA("Folder") then
		for _, key in { "PostGameRewards", "MatchRewards" } do
			local child = root:FindFirstChild(key)
			if not child then
				local remote = Instance.new("RemoteEvent")
				remote.Name, remote.Parent = key, root
				print(prefix .. "Created " .. remote:GetFullName())
			elseif not child:IsA("RemoteEvent") then
				warn(prefix .. child:GetFullName() .. " is not a RemoteEvent; preserved it.")
			end
		end
	end
end
print(prefix .. "Phase, action and reward protocol ready.")

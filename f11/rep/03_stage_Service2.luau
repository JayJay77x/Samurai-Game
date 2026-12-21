assert(game.PlaceId == 113912396823399, "Open the Gridiron place before installing Rep")
assert(game:GetService("RunService"):IsEdit(), "Install Rep in Studio Edit mode")
local storage = game:GetService("ServerStorage")
local stage = storage:FindFirstChild("_GridironRepInstall_12d04c38f2babdaf")
if stage then
	assert(stage:IsA("Folder"), "Rep installer staging name is already in use")
else
	stage = Instance.new("Folder")
	stage.Name = "_GridironRepInstall_12d04c38f2babdaf"
	stage.Parent = storage
end
local part = stage:FindFirstChild("Service2")
if part then
	assert(part:IsA("StringValue"), "Rep installer part name is already in use")
else
	part = Instance.new("StringValue")
	part.Name = "Service2"
end
part.Value = ([=[!	local points = (if won then rewards.Win else rewards.Loss)
		+ touchdowns * rewards.Touchdown + completions * rewards.Completion
	if won and mode then
		points += rewards[modeWinReward[mode]]
	end
	local changes = { Rep = points }
	if matchResult.Ranked then
		changes.Wins = if won then 1 else 0
		changes.Losses = if won then 0 else 1
		changes.Touchdowns = touchdowns
		changes.Completions = completions
	end
	return award(state, changes, "Match")
end

script:WaitForChild("AddRep").OnInvoke = AddRep
script:WaitForChild("AwardMatchRep").OnInvoke = AwardMatchRep
getRepProfile.OnServerInvoke = function(player)
	local state = readyState(player)
	return if state then profile(state) else nil
end

local matchConnections = {}
local function hookMatchEvent(instance)
	if not instance:IsA("BindableEvent") or matchConnections[instance]
		or (instance.Name ~= "MatchEnded" and instance.Name ~= "PostGameRewards") then
		return
	end
	matchConnections[instance] = instance.Event:Connect(function(player, result)
		if type(result) == "table" and validMatchId(result.MatchId) then
			AwardMatchRep(player, result)
		end
	end)
end

local function unhookMatchEvent(instance)
	local connection = matchConnections[instance]
	if connection then
		connection:Disconnect()
		matchConnections[instance] = nil
	end
end

for _, container in { ServerScriptService, ServerStorage, ReplicatedStorage } do
	container.DescendantAdded:Connect(hookMatchEvent)
	container.DescendantRemoving:Connect(unhookMatchEvent)
	for _, instance in container:GetDescendants() do
		hookMatchEvent(instance)
	end
end

Players.PlayerAdded:Connect(loadPlayer)
Players.PlayerRemoving:Connect(function(player)
	local state = active[player]
	active[player] = nil
	if state then
		save(state)
	end
end)

local function savePending()
	for state in pending do
		task.spawn(save, state)
	end
end

game:BindToClose(function()
	closing = true
	local deadline = os.clock() + 25
	while next(pending) and os.clock() < deadline do
		savePending()
		if next(pending) then
			task.wait(1)
		end
	end
end)

for _, player in Players:GetPlayers() do
	task.spawn(loadPlayer, player)
end

task.spawn(function()
	while not closing do
		task.wait(AUTOSAVE_SECONDS)
		if not closing then
			savePending()
		end
	end
end)
]=]):sub(2)
part.Parent = stage

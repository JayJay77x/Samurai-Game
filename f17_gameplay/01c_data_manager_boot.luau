-- f17_gameplay/01b_data_manager_boot.luau
-- Edit-mode idempotent chunk (<8KB): installs ServerScriptService.DataManagerBoot (Script)
-- wiring player join/leave, autosave, BindToClose, GetPlayerProfile / SavePlayerProfile
-- acknowledgement, and automatic Ranked/Park match finish hooks into DataManager.

local ServerScriptService = game:GetService("ServerScriptService")
local oldBoot = ServerScriptService:FindFirstChild("DataManagerBoot")
if oldBoot then oldBoot:Destroy() end

local boot = Instance.new("Script")
boot.Name = "DataManagerBoot"
boot.Source = [=[
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

local DataManager = require(ServerScriptService:WaitForChild("DataManager"))
local getProf = ReplicatedStorage:WaitForChild("GetPlayerProfile") :: RemoteFunction
local saveProf = ReplicatedStorage:WaitForChild("SavePlayerProfile") :: RemoteFunction

local closing = false

getProf.OnServerInvoke = function(player: Player)
	return DataManager.WaitForProfile(player, 5) or DataManager.DefaultProfile()
end

saveProf.OnServerInvoke = function(player: Player, patch: any)
	return DataManager.SaveAndAck(player, patch)
end

-- Hook MatchEnded / PostGameRewards / RecordMatchResult BindableEvents for Ranked & Park matches
local hooked: { [Instance]: RBXScriptConnection } = {}
local function hookBindable(inst: Instance)
	if not inst:IsA("BindableEvent") or hooked[inst] then return end
	if inst.Name ~= "MatchEnded" and inst.Name ~= "PostGameRewards" and inst.Name ~= "RecordMatchResult" then return end
	hooked[inst] = inst.Event:Connect(function(player, res)
		if typeof(player) == "Instance" and player:IsA("Player") and type(res) == "table" and type(res.Won) == "boolean" then
			DataManager.RecordMatchOutcome(player, res.Won, res.Mode, res.MatchId)
		end
	end)
end

for _, root in ipairs({ ServerScriptService, ServerStorage, ReplicatedStorage }) do
	root.DescendantAdded:Connect(hookBindable)
	for _, d in ipairs(root:GetDescendants()) do hookBindable(d) end
end

local function bindPlayer(player: Player)
	task.spawn(DataManager.LoadPlayer, player)
	local lastRewardAt = 0
	player:GetAttributeChangedSignal("PostGameRewards"):Connect(function()
		local v = player:GetAttribute("PostGameRewards")
		if type(v) ~= "string" or #v == 0 then return end
		local now = os.clock()
		if now - lastRewardAt < 5 then return end
		lastRewardAt = now
		local hs = tonumber(workspace:GetAttribute("HomeScore"))
		local as = tonumber(workspace:GetAttribute("AwayScore"))
		if not hs or not as or hs == as then return end
		local side = string.lower(tostring(player:GetAttribute("Team") or "home"))
		local won = if side == "away" then (as > hs) else (hs > as)
		local mode = tostring(workspace:GetAttribute("Mode") or "Park")
		DataManager.RecordMatchOutcome(player, won, mode, "attr_" .. tostring(math.floor(now)))
	end)
end

Players.PlayerAdded:Connect(bindPlayer)
for _, p in ipairs(Players:GetPlayers()) do bindPlayer(p) end
Players.PlayerRemoving:Connect(DataManager.UnloadPlayer)

game:BindToClose(function()
	closing = true
	for p in pairs(DataManager.GetAllProfiles()) do
		DataManager.Save(p)
	end
end)

task.spawn(function()
	while not closing do
		task.wait(60)
		for p in pairs(DataManager.GetDirtyPlayers()) do
			task.spawn(DataManager.Save, p)
		end
	end
end)
]=]
boot.Parent = ServerScriptService

print("[f17_gameplay 01b] Installed ServerScriptService.DataManagerBoot.")

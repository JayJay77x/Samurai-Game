-- f17_gameplay/01c_data_manager_boot.luau
-- Edit-mode idempotent chunk (<8KB):
-- 1) Isolates Studio DataStore writes in RepService, PromoCodeServer, and MonetizationServer
--    so Studio tests can NEVER touch production DataStores.
-- 2) Installs ServerScriptService.DataManagerBoot wiring GetPlayerProfile, SavePlayerProfile
--    (with ack + throttle), and Ranked/Park match outcome hooks onto DataSystems.DataManager.

local RS = game:GetService("ReplicatedStorage")
local SSS = game:GetService("ServerScriptService")
local SS = game:GetService("ServerStorage")

local function ensure(p: Instance, c: string, n: string): Instance
	local e = p:FindFirstChild(n)
	if e and e:IsA(c) then return e end
	if e then e:Destroy() end
	local i = Instance.new(c); i.Name, i.Parent = n, p; return i
end
for _, r in ipairs({
	{ RS, "RemoteFunction", "GetPlayerProfile" }, { RS, "RemoteFunction", "SavePlayerProfile" },
	{ RS, "RemoteFunction", "CheckBuildGate" }, { RS, "RemoteEvent", "PlayerProfileLoaded" },
	{ RS, "RemoteEvent", "PlayerProfileSaved" }, { RS, "RemoteEvent", "PlayerRecordUpdated" },
	{ RS, "RemoteEvent", "BuildGateRejected" }, { SS, "BindableEvent", "RecordMatchResult" },
}) do ensure(r[1], r[2], r[3]) end

-- 1. Ensure Studio isolation on other DataStore users (idempotent)
local function isolateStudioStore(scriptInst: Instance?, pattern: string, replacement: string, label: string)
	if not (scriptInst and (scriptInst:IsA("Script") or scriptInst:IsA("ModuleScript"))) then return end
	local src = scriptInst.Source
	if string.find(src, "[GD_STUDIO_ISO]", 1, true) then return end
	local patched, n = string.gsub(src, pattern, replacement, 1)
	if n > 0 then
		scriptInst.Source = patched
		print("[f17_gameplay 01c] Isolated Studio DataStore in " .. label)
	end
end

isolateStudioStore(
	SSS:FindFirstChild("RepService"),
	'DataStoreService:GetDataStore%(STORE_NAME%)',
	'DataStoreService:GetDataStore((game:GetService("RunService"):IsStudio() and (STORE_NAME .. "_StudioTest") or STORE_NAME)) -- [GD_STUDIO_ISO]',
	"RepService"
)
isolateStudioStore(
	SSS:FindFirstChild("PromoCodeServer"),
	'DataStoreService:GetDataStore%(storeName%)',
	'DataStoreService:GetDataStore((game:GetService("RunService"):IsStudio() and (storeName .. "_StudioTest") or storeName)) -- [GD_STUDIO_ISO]',
	"PromoCodeServer"
)
isolateStudioStore(
	SSS:FindFirstChild("MonetizationServer"),
	'GetDataStore%("GridironMonetization_v1"%)',
	'GetDataStore(game:GetService("RunService"):IsStudio() and "GridironMonetization_v1_StudioTest" or "GridironMonetization_v1") -- [GD_STUDIO_ISO]',
	"MonetizationServer"
)

-- 2. Install DataManagerBoot
local oldBoot = SSS:FindFirstChild("DataManagerBoot")
if oldBoot then oldBoot:Destroy() end

local boot = Instance.new("Script")
boot.Name = "DataManagerBoot"
boot.Source = [=[
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

local DataManager = require(ServerScriptService:WaitForChild("DataSystems"):WaitForChild("DataManager"))
DataManager.Init()

local getProf = ReplicatedStorage:WaitForChild("GetPlayerProfile") :: RemoteFunction
local saveProf = ReplicatedStorage:WaitForChild("SavePlayerProfile") :: RemoteFunction

getProf.OnServerInvoke = function(player: Player)
	return DataManager.GetProfile(player)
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
]=]
boot.Parent = SSS

print("[f17_gameplay 01c] Installed DataManagerBoot + Studio DataStore isolation.")

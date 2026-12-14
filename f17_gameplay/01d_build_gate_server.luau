-- f17_gameplay/01c_build_gate_server.luau
-- Edit-mode idempotent chunk (<8KB): enforces the authoritative server build requirement
-- across CheckBuildGate, PlayNowRequest, and MatchmakingServer.QueueForMatch so players
-- without a saved build cannot enter Park, QuickMatch, MainMatch, or Ranked.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local function ensure(parent: Instance, className: string, name: string): Instance
	local ex = parent:FindFirstChild(name)
	if ex and ex:IsA(className) then return ex end
	if ex then ex:Destroy() end
	local inst = Instance.new(className)
	inst.Name = name
	inst.Parent = parent
	return inst
end

ensure(ReplicatedStorage, "RemoteFunction", "CheckBuildGate")

-- 1. Patch MatchmakingServer.QueueForMatch authoritatively (idempotent)
local mmFolder = ServerScriptService:FindFirstChild("GridironMatchmaking")
local mmSrv = mmFolder and mmFolder:FindFirstChild("MatchmakingServer")
if mmSrv and mmSrv:IsA("Script") then
	local src = mmSrv.Source
	if not string.find(src, "[GD_BUILD_GATE]", 1, true) then
		local target = "queueRemote.OnServerInvoke = remote(function(userId, mode, variant)"
		local replacement = [[queueRemote.OnServerInvoke = remote(function(userId, mode, variant)
	-- [GD_BUILD_GATE] Authoritative server build requirement
	local dmMod = game:GetService("ServerScriptService"):FindFirstChild("DataManager")
	if dmMod and dmMod:IsA("ModuleScript") then
		local p = playerFor(userId)
		if p then
			local okBuild, errCode = require(dmMod).RequireBuild(p, tostring(mode or "Match"))
			if not okBuild then return false, errCode or "BuildRequired" end
		end
	end]]
		local patched, count = string.gsub(src, target:gsub("(%W)", "%%%1"), replacement, 1)
		if count > 0 then
			mmSrv.Source = patched
			print("[f17_gameplay 01c] Patched MatchmakingServer.QueueForMatch with authoritative build gate.")
		end
	end
end

-- 2. Install ServerScriptService.GridironBuildGate for CheckBuildGate & PlayNowRequest
local oldGate = ServerScriptService:FindFirstChild("GridironBuildGate")
if oldGate then oldGate:Destroy() end

local gate = Instance.new("Script")
gate.Name = "GridironBuildGate"
gate.Source = [=[
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local DataManager = require(ServerScriptService:WaitForChild("DataManager"))
local checkRemote = ReplicatedStorage:WaitForChild("CheckBuildGate") :: RemoteFunction

checkRemote.OnServerInvoke = function(player: Player, mode: string?)
	local ok, errCode = DataManager.RequireBuild(player, mode or "Park")
	return {
		ok = ok,
		hasBuild = ok,
		error = errCode,
		targetTab = if ok then nil else "MY_PLAYER",
	}
end

-- Guard PlayNowRequest when present as a RemoteEvent (fires BuildGateRejected if unbuilt)
local function bindPlayNow(inst: Instance)
	if inst.Name ~= "PlayNowRequest" then return end
	if inst:IsA("RemoteEvent") then
		inst.OnServerEvent:Connect(function(player: Player, mode: any)
			DataManager.RequireBuild(player, tostring(mode or "Park"))
		end)
	end
end

local existing = ReplicatedStorage:FindFirstChild("PlayNowRequest")
if existing then bindPlayNow(existing) end
ReplicatedStorage.ChildAdded:Connect(bindPlayNow)
]=]
gate.Parent = ServerScriptService

print("[f17_gameplay 01c] Installed GridironBuildGate (CheckBuildGate + PlayNowRequest + MatchmakingServer guard).")

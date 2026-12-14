-- f17_gameplay/01d_build_gate_server.luau
-- Edit-mode idempotent chunk (<8KB): enforces the authoritative server build requirement
-- via ServerScriptService.DataSystems.DataManager across:
-- 1) ServerScriptService.MatchModeRouter (PlayNowRequest)
-- 2) ServerScriptService.GridironMatchmaking.MatchmakingServer (QueueForMatch, ALL party members)
-- 3) ReplicatedStorage.CheckBuildGate (RemoteFunction)

local RS = game:GetService("ReplicatedStorage")
local SSS = game:GetService("ServerScriptService")

local function ensure(parent: Instance, cls: string, name: string): Instance
	local ex = parent:FindFirstChild(name)
	if ex and ex:IsA(cls) then return ex end
	if ex then ex:Destroy() end
	local i = Instance.new(cls); i.Name = name; i.Parent = parent; return i
end

ensure(RS, "RemoteFunction", "CheckBuildGate")

-- 1. Patch MatchModeRouter.playNow.OnServerEvent (idempotent)
local router = SSS:FindFirstChild("MatchModeRouter")
if router and router:IsA("Script") then
	local src = router.Source
	if not string.find(src, "[GD_BUILD_GATE]", 1, true) then
		local target = "busy[player] = true"
		local repl = [[-- [GD_BUILD_GATE] Authoritative server build requirement
	local dsF = ServerScriptService:FindFirstChild("DataSystems")
	local dmM = dsF and dsF:FindFirstChild("DataManager")
	if dmM and dmM:IsA("ModuleScript") then
		local okB, errB = require(dmM).RequireBuild(player, mode.Id)
		if not okB then
			playNow:FireClient(player, false, errB or "BuildRequired", mode.Id)
			return
		end
	end
	busy[player] = true]]
		local patched, n = string.gsub(src, target:gsub("(%W)", "%%%1"), repl, 1)
		if n > 0 then
			router.Source = patched
			print("[f17_gameplay 01d] Patched MatchModeRouter with authoritative build gate.")
		end
	end
end

-- 2. Patch MatchmakingServer.QueueForMatch for leader AND every party member (idempotent)
local mmFolder = SSS:FindFirstChild("GridironMatchmaking")
local mmSrv = mmFolder and mmFolder:FindFirstChild("MatchmakingServer")
if mmSrv and mmSrv:IsA("Script") then
	local src = mmSrv.Source
	if not string.find(src, "[GD_BUILD_GATE_PARTY]", 1, true) then
		-- Remove any earlier single-player gate marker if present
		local target = "return lobby:join(userId, mode, variant)"
		local repl = [[-- [GD_BUILD_GATE_PARTY] Check leader and all party members
	local dsF = game:GetService("ServerScriptService"):FindFirstChild("DataSystems")
	local dmM = dsF and dsF:FindFirstChild("DataManager")
	if dmM and dmM:IsA("ModuleScript") then
		local DM = require(dmM)
		local party = lobby.party and lobby.party:get(userId)
		local members = if party then party.members else { userId }
		for _, mid in ipairs(members) do
			local mp = playerFor(mid)
			if mp and not DM.HasBuild(mp) then
				if mp:GetAttribute("ProfileLoaded") ~= true then return false, "ProfileLoading" end
				local bgr = game:GetService("ReplicatedStorage"):FindFirstChild("BuildGateRejected")
				if bgr and bgr:IsA("RemoteEvent") then bgr:FireClient(mp, { code = "BUILD_REQUIRED", mode = tostring(mode or "Match"), targetTab = "MYPLAYER", message = "Create a build in My Player before entering " .. tostring(mode or "Match") .. "." }) end
				return false, "BuildRequired"
			end
		end
	end
	return lobby:join(userId, mode, variant)]]
		local patched, n = string.gsub(src, target:gsub("(%W)", "%%%1"), repl, 1)
		if n > 0 then
			mmSrv.Source = patched
			print("[f17_gameplay 01d] Patched MatchmakingServer.QueueForMatch (all party members).")
		end
	end
end

-- 3. Install GridironBuildGate for CheckBuildGate RemoteFunction
local oldGate = SSS:FindFirstChild("GridironBuildGate")
if oldGate then oldGate:Destroy() end

local gate = Instance.new("Script")
gate.Name = "GridironBuildGate"
gate.Source = [=[
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local DataManager = require(ServerScriptService:WaitForChild("DataSystems"):WaitForChild("DataManager"))
local checkRemote = ReplicatedStorage:WaitForChild("CheckBuildGate") :: RemoteFunction

checkRemote.OnServerInvoke = function(player: Player, mode: string?)
	local ok, errCode = DataManager.RequireBuild(player, mode or "Park")
	return {
		ok = ok,
		hasBuild = ok,
		error = errCode,
		targetTab = if ok then nil else "MYPLAYER",
	}
end
]=]
gate.Parent = SSS

print("[f17_gameplay 01d] Installed GridironBuildGate (MatchModeRouter + MatchmakingServer party gate + CheckBuildGate).")

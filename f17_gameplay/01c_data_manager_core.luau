-- f17_gameplay/01c_data_manager_core.luau (<8KB): DataSystems.DataManager with Studio isolation.
local SSS = game:GetService("ServerScriptService")
local dsFolder = SSS:WaitForChild("DataSystems")
local old = dsFolder:FindFirstChild("DataManager"); if old then old:Destroy() end
local mod = Instance.new("ModuleScript"); mod.Name = "DataManager"
mod.Source = [=[
local DSS, Players, RS, Run, SS = game:GetService("DataStoreService"), game:GetService("Players"), game:GetService("ReplicatedStorage"), game:GetService("RunService"), game:GetService("ServerStorage")
local ProfileTemplate = require(script.Parent:WaitForChild("ProfileTemplate"))
local ProfileSync = require(script.Parent:WaitForChild("ProfileSync"))

local DataManager = {}
local PROD_STORE, TEST_STORE = "GridironPlayerProfile_v2", "GridironPlayerProfile_v2_StudioTest"
local READ_RETRIES, WRITE_RETRIES, RETRY_DELAY = 3, 3, 1.5
local AUTOSAVE_INTERVAL, LOAD_TIMEOUT, CLIENT_SAVE_COOLDOWN = 120, 10, 6

local store, initialized = nil, false
local sessions, seenMatches = {}, {}

local function getRem(name) return RS:FindFirstChild(name) end
local function keyFor(pl)
	if Run:IsStudio() then
		local ns = tostring(SS:GetAttribute("GridironTestNamespace") or "studio")
		return "StudioTest_" .. ns .. "_" .. tostring(pl.UserId)
	end
	return "Player_" .. tostring(pl.UserId)
end

local function retryCall(what, tries, fn)
	local lastErr
	for i = 1, tries do
		local ok, res = pcall(fn)
		if ok then return true, res end
		lastErr = res
		if i < tries then task.wait(RETRY_DELAY * i) end
	end
	warn(string.format("[GRIDIRON.DataManager] %s failed (%d): %s", what, tries, tostring(lastErr)))
	return false, lastErr
end

function DataManager.IsTestMode() return Run:IsStudio() end

function DataManager.SyncAttributes(pl) ProfileSync.ApplyAttributes(pl, sessions[pl.UserId]) end
function DataManager.GetSession(pl) local u, d = pl.UserId, os.clock() + LOAD_TIMEOUT; while pl.Parent == Players and not sessions[u] and os.clock() < d do task.wait(0.05) end; return sessions[u] end
function DataManager.GetProfile(pl) local s = DataManager.GetSession(pl); return s and s.profile or nil end
function DataManager.HasBuild(pl) local s = sessions[pl.UserId]; return s ~= nil and s.profile ~= nil and s.profile.IsNew == false end

function DataManager.RequireBuild(pl, mode)
	local s = DataManager.GetSession(pl)
	if s and s.profile and s.profile.IsNew == false then return true, nil end
	local m = tostring(mode or "Match")
	local r = getRem("BuildGateRejected")
	if r and r:IsA("RemoteEvent") then r:FireClient(pl, { code = "BUILD_REQUIRED", mode = m, targetTab = "MYPLAYER", message = "Create a build in My Player before entering " .. m .. "." }) end
	return false, "BuildRequired"
end

function DataManager.MarkDirty(pl)
	local s = sessions[pl.UserId]
	if s then s.dirty = true; s.rev = (s.rev or 0) + 1; ProfileSync.ApplyAttributes(pl, s) end
end

local function saveSession(s, reason)
	if not s.profile or not store then return false end
	if s.loadFailed then
		warn("[GRIDIRON.DataManager] Skip save " .. s.name .. " (loadFailed)")
		return false
	end
	local rev = s.rev or 0
	s.profile.LastSaved = os.time()
	local ok = retryCall("SaveAsync " .. s.name .. " (" .. tostring(reason) .. ")", WRITE_RETRIES, function()
		store:SetAsync(s.key, s.profile)
	end)
	if ok then if (s.rev or 0) == rev then s.dirty = false end; s.lastSave = os.clock() end
	return ok
end

function DataManager.Save(pl, reason) local s = sessions[pl.UserId]; return s and saveSession(s, reason or "manual") or false end

function DataManager.ApplyClientPatch(pl, patch)
	local s = DataManager.GetSession(pl)
	if not s or not s.profile then return false, false, "ProfileNotLoaded" end
	local changed, unlockedBuild, err = ProfileSync.ApplyClientPatch(s.profile, patch)
	if err then return false, false, err end
	if changed then s.dirty = true; s.rev = (s.rev or 0) + 1; ProfileSync.ApplyAttributes(pl, s) end
	return changed, unlockedBuild, nil
end

function DataManager.SaveAndAck(pl, patch)
	local s = DataManager.GetSession(pl)
	if not s or not s.profile then return { ok = false, saved = false, hasBuild = false, error = "ProfileNotLoaded" } end
	local _, unlockedBuild, err = false, false, nil
	if type(patch) == "table" then _, unlockedBuild, err = DataManager.ApplyClientPatch(pl, patch) end
	if err then return { ok = false, saved = false, hasBuild = s.profile.IsNew == false, error = err } end
	local saved, throttled = true, false
	if s.dirty then
		if unlockedBuild or (os.clock() - (s.lastSave or 0)) >= CLIENT_SAVE_COOLDOWN then
			saved = saveSession(s, "client_save")
		else
			saved = false; throttled = true
		end
	end
	local ack = { ok = true, saved = saved, throttled = throttled, hasBuild = s.profile.IsNew == false, profile = s.profile }
	local r = getRem("PlayerProfileSaved")
	if r and r:IsA("RemoteEvent") then r:FireClient(pl, ack) end
	return ack
end

function DataManager.RecordMatchOutcome(pl, won, _mode, matchId)
	local s = sessions[pl.UserId]
	if not s or not s.profile then return false, 0, 0 end
	seenMatches[pl.UserId] = seenMatches[pl.UserId] or {}
	if type(matchId) == "string" and #matchId > 0 then
		if seenMatches[pl.UserId][matchId] then return false, s.profile.CareerStats.Wins, s.profile.CareerStats.Losses end
		seenMatches[pl.UserId][matchId] = true
	end
	s.profile.CareerStats.GamesPlayed += 1
	if won then s.profile.CareerStats.Wins += 1 else s.profile.CareerStats.Losses += 1 end
	s.dirty = true; s.rev = (s.rev or 0) + 1; ProfileSync.ApplyAttributes(pl, s)
	task.spawn(saveSession, s, "match_outcome")
	return true, s.profile.CareerStats.Wins, s.profile.CareerStats.Losses
end

function DataManager.ResetTestPlayer(pl)
	if not Run:IsStudio() then return false end
	local s = sessions[pl.UserId]
	if not s then return false end
	s.profile = ProfileTemplate.Get(pl.Name); s.loadFailed = false; s.dirty = true
	seenMatches[pl.UserId] = {}; ProfileSync.ApplyAttributes(pl, s)
	return saveSession(s, "studio_reset")
end

local function onPlayerAdded(pl)
	local uid, key = pl.UserId, keyFor(pl)
	pl:SetAttribute("ProfileLoaded", false)
	local ok, data = retryCall("GetAsync " .. pl.Name, READ_RETRIES, function() return store:GetAsync(key) end)
	if pl.Parent ~= Players then return end
	local prof = (ok and type(data) == "table") and ProfileTemplate.Sanitize(data, pl.Name) or ProfileTemplate.Get(pl.Name)
	local lf = (not ok) or (data ~= nil and type(data) ~= "table")
	if lf then prof.StoreFailed = true end
	local session = { name = pl.Name, key = key, profile = prof, dirty = false, rev = 0, loadFailed = lf, lastSave = (ok and type(data) == "table") and os.clock() or 0 }
	sessions[uid], seenMatches[uid] = session, {}
	ProfileSync.ApplyAttributes(pl, session)
	pl:SetAttribute("ProfileLoaded", true)
	local r = getRem("PlayerProfileLoaded")
	if r and r:IsA("RemoteEvent") then r:FireClient(pl, session.profile) end
end

local function onPlayerRemoving(pl)
	local s = sessions[pl.UserId]
	if s then
		if s.dirty and not s.loadFailed then saveSession(s, "leave") end
		sessions[pl.UserId] = nil; seenMatches[pl.UserId] = nil
	end
end

function DataManager.Init()
	if initialized then return end
	initialized = true
	local sn = if Run:IsStudio() then TEST_STORE else PROD_STORE
	store = DSS:GetDataStore(sn)
	Players.PlayerAdded:Connect(onPlayerAdded); Players.PlayerRemoving:Connect(onPlayerRemoving)
	for _, p in ipairs(Players:GetPlayers()) do task.spawn(onPlayerAdded, p) end
	task.spawn(function() while true do task.wait(AUTOSAVE_INTERVAL); for _, s in pairs(sessions) do if s.dirty and not s.loadFailed then task.spawn(saveSession, s, "autosave") end end end end)
	game:BindToClose(function() if Run:IsStudio() then return end; for _, s in pairs(sessions) do if s.dirty and not s.loadFailed then saveSession(s, "shutdown") end end end)
	print("[GRIDIRON.DataManager] Init (" .. sn .. ")")
end

return DataManager
]=]
mod.Parent = dsFolder
print("[f17_gameplay 01c] Upgraded DataSystems.DataManager.")

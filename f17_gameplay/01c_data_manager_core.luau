-- f17_gameplay/01c_data_manager_core.luau (<8KB): DataSystems.DataManager with Studio isolation.
local ds = game:GetService("ServerScriptService"):WaitForChild("DataSystems")
local old = ds:FindFirstChild("DataManager"); if old then old:Destroy() end
local mod = Instance.new("ModuleScript"); mod.Name = "DataManager"
mod.Source = [=[
local DSS, Players, RS, Run, SS = game:GetService("DataStoreService"), game:GetService("Players"), game:GetService("ReplicatedStorage"), game:GetService("RunService"), game:GetService("ServerStorage")
local PT, PS = require(script.Parent:WaitForChild("ProfileTemplate")), require(script.Parent:WaitForChild("ProfileSync"))

local DM, LOG = {}, "[GRIDIRON.DataManager] "
local store, init, isS = nil, false, Run:IsStudio()
local sess, loading, seen = {}, {}, {}

local function fire(n, pl, p) local r = RS:FindFirstChild(n); if r and r:IsA("RemoteEvent") then r:FireClient(pl, p) end end
local function dirty(pl, s) s.dirty = true; s.rev = (s.rev or 0) + 1; PS.ApplyAttributes(pl, s) end
local function keyFor(pl) return isS and ("StudioTest_" .. tostring(SS:GetAttribute("GridironTestNamespace") or "studio") .. "_" .. pl.UserId) or ("Player_" .. pl.UserId) end

local function noRetry(e) local s = tostring(e or ""):lower(); return s:find("502", 1, true) or s:find("403", 1, true) or s:find("api services", 1, true) or s:find("published", 1, true) end
local function retry(what, tries, fn)
	local err, m = nil, isS and math.min(tries, 2) or tries
	for i = 1, m do
		local ok, res = pcall(fn); if ok then return true, res end
		err = res; if noRetry(res) then break end
		if i < m then task.wait((isS and 0.4 or 1.5) * i) end
	end
	warn(LOG .. what .. " failed: " .. tostring(err)); return false, err
end

local function readTO(pl, key)
	if not store then warn(LOG .. "No store; default " .. pl.Name); return false, "NoStore" end
	local done, ok, data = false, false, nil
	task.spawn(function() ok, data = retry("GetAsync " .. pl.Name, 3, function() return store:GetAsync(key) end); done = true end)
	local dl = os.clock() + (isS and 2.5 or 6)
	while not done and os.clock() < dl do task.wait(0.05) end
	if not done then warn(LOG .. "Timeout " .. pl.Name); return false, "Timeout" end
	return ok, data
end

local loadPlayer

function DM.IsTestMode() return isS end
function DM.SyncAttributes(pl) PS.ApplyAttributes(pl, sess[pl.UserId]) end

function DM.GetSession(pl)
	local u = pl.UserId
	if init and not sess[u] and not loading[u] and pl.Parent == Players then task.spawn(loadPlayer, pl) end
	local d = os.clock() + 10
	while pl.Parent == Players and not sess[u] and os.clock() < d do task.wait(0.05) end
	return sess[u]
end
function DM.GetProfile(pl) local s = DM.GetSession(pl); return s and s.profile or nil end
function DM.HasBuild(pl) local s = sess[pl.UserId]; return s ~= nil and s.profile ~= nil and s.profile.IsNew == false end

function DM.RequireBuild(pl, mode)
	local s = DM.GetSession(pl); if s and s.profile and s.profile.IsNew == false then return true, nil end
	local m = tostring(mode or "Match")
	fire("BuildGateRejected", pl, { code = "BUILD_REQUIRED", mode = m, targetTab = "MYPLAYER", message = "Create a build in My Player before entering " .. m .. "." })
	return false, "BuildRequired"
end

function DM.MarkDirty(pl) local s = sess[pl.UserId]; if s then dirty(pl, s) end end

local function saveS(s, why)
	if not s.profile or not store then return false end
	if s.loadFailed then warn(LOG .. "Skip save " .. s.name .. " (loadFailed)"); return false end
	local rev = s.rev or 0; s.profile.LastSaved = os.time()
	local ok = retry("SaveAsync " .. s.name .. " (" .. tostring(why) .. ")", 3, function() store:SetAsync(s.key, s.profile) end)
	if ok then if (s.rev or 0) == rev then s.dirty = false end; s.lastSave = os.clock() end
	return ok
end

function DM.Save(pl, why) local s = sess[pl.UserId]; return s and saveS(s, why or "manual") or false end

function DM.ApplyClientPatch(pl, patch)
	local s = DM.GetSession(pl); if not s or not s.profile then return false, false, "ProfileNotLoaded" end
	local ch, unl, err = PS.ApplyClientPatch(s.profile, patch); if err then return false, false, err end
	if ch then dirty(pl, s) end; return ch, unl, nil
end

function DM.SaveAndAck(pl, patch)
	local s = DM.GetSession(pl); if not s or not s.profile then return { ok = false, saved = false, hasBuild = false, error = "ProfileNotLoaded" } end
	local _, unl, err = false, false, nil
	if type(patch) == "table" then _, unl, err = DM.ApplyClientPatch(pl, patch) end
	if err then return { ok = false, saved = false, hasBuild = s.profile.IsNew == false, error = err } end
	local saved, th = true, false
	if s.dirty then if unl or (os.clock() - (s.lastSave or 0)) >= 6 then saved = saveS(s, "client_save") else saved, th = false, true end end
	local ack = { ok = true, saved = saved, throttled = th, hasBuild = s.profile.IsNew == false, profile = s.profile }
	fire("PlayerProfileSaved", pl, ack); return ack
end

function DM.RecordMatchOutcome(pl, won, _m, mid)
	local s = sess[pl.UserId]; if not s or not s.profile then return false, 0, 0 end
	local sm = seen[pl.UserId] or {}; seen[pl.UserId] = sm
	if type(mid) == "string" and #mid > 0 then if sm[mid] then return false, s.profile.CareerStats.Wins, s.profile.CareerStats.Losses end; sm[mid] = true end
	local cs = s.profile.CareerStats; cs.GamesPlayed += 1; if won then cs.Wins += 1 else cs.Losses += 1 end
	dirty(pl, s); task.spawn(saveS, s, "match_outcome"); return true, cs.Wins, cs.Losses
end

function DM.ResetTestPlayer(pl)
	if not isS then return false end
	local s = sess[pl.UserId]; if not s then return false end
	s.profile = PT.Get(pl.Name); s.loadFailed, s.dirty = false, true; seen[pl.UserId] = {}; PS.ApplyAttributes(pl, s)
	return saveS(s, "studio_reset")
end

loadPlayer = function(pl)
	local u = pl.UserId; if sess[u] or loading[u] then return end
	loading[u] = true; local key = keyFor(pl); pl:SetAttribute("ProfileLoaded", false)
	local ok, data = readTO(pl, key)
	if pl.Parent ~= Players then loading[u] = nil; return end
	local prof
	if ok and type(data) == "table" then
		local sok, sp = pcall(PT.Sanitize, data, pl.Name)
		if sok and type(sp) == "table" then prof = sp else warn(LOG .. "Sanitize err: " .. tostring(sp)) end
	end
	if not prof then prof = PT.Get(pl.Name) end
	local lf = (not ok) or (data ~= nil and type(data) ~= "table")
	if lf then prof.StoreFailed = true; warn(LOG .. "Default profile " .. pl.Name) end
	local s = { name = pl.Name, key = key, profile = prof, dirty = false, rev = 0, loadFailed = lf, lastSave = (ok and type(data) == "table") and os.clock() or 0 }
	sess[u], seen[u], loading[u] = s, {}, nil
	local aok, ae = pcall(PS.ApplyAttributes, pl, s); if not aok then warn(LOG .. "ApplyAttributes err: " .. tostring(ae)) end
	pl:SetAttribute("ProfileLoaded", true); fire("PlayerProfileLoaded", pl, s.profile)
end

local function onRem(pl)
	local u = pl.UserId; local s = sess[u]; loading[u] = nil
	if s then if s.dirty and not s.loadFailed then saveS(s, "leave") end; sess[u], seen[u] = nil, nil end
end

function DM.Init()
	if init then return end; init = true
	local sn = isS and "GridironPlayerProfile_v2_StudioTest" or "GridironPlayerProfile_v2"
	local sok, st = pcall(function() return DSS:GetDataStore(sn) end)
	if sok then store = st else warn(LOG .. "GetDataStore failed (" .. sn .. "): " .. tostring(st)) end
	Players.PlayerAdded:Connect(loadPlayer); Players.PlayerRemoving:Connect(onRem)
	for _, p in ipairs(Players:GetPlayers()) do task.spawn(loadPlayer, p) end
	task.spawn(function() while true do task.wait(120); for _, s in pairs(sess) do if s.dirty and not s.loadFailed then task.spawn(saveS, s, "autosave") end end end end)
	game:BindToClose(function() if isS then return end; for _, s in pairs(sess) do if s.dirty and not s.loadFailed then saveS(s, "shutdown") end end end)
	print(LOG .. "Init (" .. sn .. ")")
end

return DM
]=]
mod.Parent = ds
print("[f17_gameplay 01c] Upgraded DataSystems.DataManager.")

-- f17_gameplay/01a2_data_manager_core.luau
-- Edit-mode idempotent chunk (<8KB): installs ServerScriptService.DataManager
-- preserving GridironPlayerProfile_v2 server fields, blocking client mutations of
-- currency/unlocks/ratings/record totals, and isolating Studio tests from production saves.

local SSS = game:GetService("ServerScriptService")
local old = SSS:FindFirstChild("DataManager")
if old then old:Destroy() end

local mod = Instance.new("ModuleScript")
mod.Name = "DataManager"
mod.Source = [=[
local Players = game:GetService("Players")
local DSS = game:GetService("DataStoreService")
local RS = game:GetService("ReplicatedStorage")
local Run = game:GetService("RunService")
local SS = game:GetService("ServerStorage")
local SSS = game:GetService("ServerScriptService")

local Schema = require(SSS:WaitForChild("DataProfileSchema"))

local PROD_STORE = "GridironPlayerProfile_v2"
local TEST_STORE = "GridironPlayerProfile_v2_StudioTest"
local DM = {}
local profiles: { [Player]: any } = {}
local loaded: { [Player]: boolean } = {}
local dirty: { [Player]: boolean } = {}
local seenMatches: { [Player]: { [string]: boolean } } = {}
local prodDS: DataStore? = nil
local testDS: DataStore? = nil

-- Studio never opens or writes the production DataStore.
if not Run:IsStudio() then pcall(function() prodDS = DSS:GetDataStore(PROD_STORE) end) end
pcall(function() testDS = DSS:GetDataStore(TEST_STORE) end)

local loadedRem = RS:WaitForChild("PlayerProfileLoaded") :: RemoteEvent
local savedRem = RS:WaitForChild("PlayerProfileSaved") :: RemoteEvent
local recRem = RS:WaitForChild("PlayerRecordUpdated") :: RemoteEvent
local gateRem = RS:WaitForChild("BuildGateRejected") :: RemoteEvent

function DM.IsTestMode(): boolean return Run:IsStudio() end
function DM.DefaultProfile() return Schema.DefaultProfile() end
function DM.Get(pl: Player) return profiles[pl] end
function DM.IsLoaded(pl: Player): boolean return loaded[pl] == true end
function DM.GetDirtyPlayers() return dirty end
function DM.GetAllProfiles() return profiles end
function DM.HasBuild(pl: Player): boolean local p = profiles[pl]; return p ~= nil and p.HasBuild == true end

local function activeDS(): DataStore? return if DM.IsTestMode() then testDS else prodDS end
local function keyFor(pl: Player): string
	if DM.IsTestMode() then
		local ns = tostring(SS:GetAttribute("GridironTestNamespace") or "studio")
		return "test_" .. ns .. "_" .. tostring(pl.UserId)
	end
	return tostring(pl.UserId)
end

function DM.WaitForProfile(pl: Player, sec: number?)
	local dl = os.clock() + (sec or 5)
	while pl.Parent == Players and not loaded[pl] and os.clock() < dl do task.wait(0.05) end
	return profiles[pl]
end

function DM.RequireBuild(pl: Player, mode: string?): (boolean, string?)
	local p = DM.WaitForProfile(pl, 5)
	if p and p.HasBuild == true then return true, nil end
	local m = tostring(mode or "Match")
	gateRem:FireClient(pl, {
		code = "BUILD_REQUIRED", mode = m, targetTab = "MY_PLAYER",
		message = "Create a build in My Player before entering " .. m .. ".",
	})
	return false, "BuildRequired"
end

function DM.Save(pl: Player): boolean
	local p, ds = profiles[pl], activeDS()
	if not p or not ds then return false end
	dirty[pl] = nil
	local snap = Schema.MergeProfile(p)
	local ok, err = pcall(function()
		ds:UpdateAsync(keyFor(pl), function(prev)
			local out = if type(prev) == "table" then table.clone(prev) else {}
			for _, k in ipairs(Schema.CLIENT_FIELDS) do out[k] = snap[k] end
			if DM.IsTestMode() then
				out.Wins, out.Losses = snap.Wins, snap.Losses
			else
				out.Wins = math.max(snap.Wins, math.floor(tonumber(out.Wins) or 0))
				out.Losses = math.max(snap.Losses, math.floor(tonumber(out.Losses) or 0))
			end
			return out
		end)
	end)
	if not ok then
		dirty[pl] = true
		if not Run:IsStudio() then warn("[DataManager] Save failed: " .. tostring(err)) end
		return false
	end
	return true
end

-- Strict client allowlist: never lets clients set currency, unlocks, ratings, or Wins/Losses.
function DM.Update(pl: Player, patch: any): boolean
	local p = profiles[pl]
	if not p or type(patch) ~= "table" then return false end
	local cb = Schema.CleanBuild(patch.ActiveBuild)
	if cb then p.ActiveBuild = cb; p.HasBuild = true end
	if patch.SkinTone ~= nil then p.SkinTone = Schema.ToRGB(patch.SkinTone, p.SkinTone) end
	if type(patch.Hair) == "string" and #patch.Hair <= 48 then p.Hair = patch.Hair end
	if patch.HairColor ~= nil then p.HairColor = Schema.ToRGB(patch.HairColor, p.HairColor) end
	if type(patch.FacialHair) == "string" and #patch.FacialHair <= 48 then p.FacialHair = patch.FacialHair end
	if patch.FacialHairColor ~= nil then p.FacialHairColor = Schema.ToRGB(patch.FacialHairColor, p.FacialHairColor) end
	if type(patch.EquippedOutfit) == "string" and #patch.EquippedOutfit > 0 and #patch.EquippedOutfit <= 48 then p.EquippedOutfit = patch.EquippedOutfit end
	if type(patch.EquippedGear) == "table" then
		for k, v in pairs(patch.EquippedGear) do
			if p.EquippedGear[k] ~= nil and type(v) == "string" and #v <= 48 then p.EquippedGear[k] = v end
		end
	end
	dirty[pl] = true; Schema.SyncAttrs(pl, p); return true
end

function DM.SaveAndAck(pl: Player, patch: any?)
	local p = DM.WaitForProfile(pl, 5)
	if not p then return { ok = false, saved = false, hasBuild = false, error = "ProfileNotLoaded" } end
	if type(patch) == "table" then DM.Update(pl, patch) end
	local saved = DM.Save(pl)
	local ack = { ok = true, saved = saved, hasBuild = p.HasBuild == true, profile = p }
	savedRem:FireClient(pl, ack)
	return ack
end

function DM.RecordMatchOutcome(pl: Player, won: boolean, _mode: string?, matchId: string?): (boolean, number, number)
	local p = profiles[pl]
	if not p then return false, 0, 0 end
	seenMatches[pl] = seenMatches[pl] or {}
	if type(matchId) == "string" and #matchId > 0 then
		if seenMatches[pl][matchId] then return false, p.Wins, p.Losses end
		seenMatches[pl][matchId] = true
	end
	if won then p.Wins += 1 else p.Losses += 1 end
	dirty[pl] = true; Schema.SyncAttrs(pl, p)
	recRem:FireAllClients(pl, p.Wins, p.Losses)
	task.spawn(DM.Save, pl)
	return true, p.Wins, p.Losses
end

function DM.ResetTestPlayer(pl: Player): boolean
	if not DM.IsTestMode() then return false end
	local p = Schema.DefaultProfile()
	profiles[pl] = p; seenMatches[pl] = {}; dirty[pl] = true
	Schema.SyncAttrs(pl, p); recRem:FireAllClients(pl, 0, 0)
	return DM.Save(pl)
end

function DM.LoadPlayer(pl: Player)
	if pl.Parent ~= Players or loaded[pl] then return end
	pl:SetAttribute("ProfileLoaded", false)
	local raw, ds = nil, activeDS()
	if ds then
		local ok, res = pcall(function() return ds:GetAsync(keyFor(pl)) end)
		if ok then raw = res end
	end
	if pl.Parent ~= Players then return end
	local p = Schema.MergeProfile(raw)
	profiles[pl] = p; loaded[pl] = true; seenMatches[pl] = {}
	Schema.SyncAttrs(pl, p); pl:SetAttribute("ProfileLoaded", true)
	loadedRem:FireClient(pl, p); recRem:FireAllClients(pl, p.Wins, p.Losses)
end

function DM.UnloadPlayer(pl: Player)
	if loaded[pl] then DM.Save(pl) end
	profiles[pl] = nil; loaded[pl] = nil; dirty[pl] = nil; seenMatches[pl] = nil
end

return DM
]=]
mod.Parent = SSS

print("[f17_gameplay 01a2] Installed DataManager (GridironPlayerProfile_v2 + Studio isolation).")

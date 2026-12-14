-- f17_gameplay/01a_data_profile_schema.luau
-- Edit-mode idempotent chunk (<8KB): creates hub/record remotes, removes stale top-level
-- DataManager, and upgrades ServerScriptService.DataSystems.ProfileTemplate with Appearance.

local RS = game:GetService("ReplicatedStorage")
local SSS = game:GetService("ServerScriptService")
local SS = game:GetService("ServerStorage")

local function ensure(parent: Instance, cls: string, name: string): Instance
	local ex = parent:FindFirstChild(name)
	if ex and ex:IsA(cls) then return ex end
	if ex then ex:Destroy() end
	local i = Instance.new(cls); i.Name = name; i.Parent = parent; return i
end

for _, stale in ipairs({ "DataManager", "DataProfileSchema" }) do
	local f = SSS:FindFirstChild(stale); if f then f:Destroy() end
end

for _, r in ipairs({
	{ RS, "RemoteFunction", "GetPlayerProfile" }, { RS, "RemoteFunction", "SavePlayerProfile" },
	{ RS, "RemoteFunction", "CheckBuildGate" }, { RS, "RemoteEvent", "PlayerProfileLoaded" },
	{ RS, "RemoteEvent", "PlayerProfileSaved" }, { RS, "RemoteEvent", "PlayerRecordUpdated" },
	{ RS, "RemoteEvent", "BuildGateRejected" }, { SS, "BindableEvent", "RecordMatchResult" },
}) do ensure(r[1], r[2], r[3]) end

local dsFolder = ensure(SSS, "Folder", "DataSystems")
local oldTpl = dsFolder:FindFirstChild("ProfileTemplate")
if oldTpl then oldTpl:Destroy() end

local tpl = Instance.new("ModuleScript")
tpl.Name = "ProfileTemplate"
tpl.Source = [=[
local RS = game:GetService("ReplicatedStorage")
local Positions = require(RS:WaitForChild("Config"):WaitForChild("Positions"))

local T = { VERSION = 2, MAX_COINS = 10000000, MAX_XP = 100000000, MAX_ATTR = 99, MIN_ATTR = 1 }
local EQUIP_SLOTS = { "Helmet", "Jersey", "Cleats", "Gloves", "ShoulderPads", "Accessory" }
local GEAR_SLOTS = { Helmet = "", Facemask = "", Visor = "", LeftArm = "", RightArm = "", LeftGlove = "", RightGlove = "", LeftLeg = "", RightLeg = "", Socks = "GDCrewWhite", Cleats = "GDCleatWhite" }
local STAT_KEYS = { "GamesPlayed", "Wins", "Losses", "PassingYards", "PassingTDs", "Interceptions", "Receptions", "ReceivingYards", "ReceivingTDs", "RushYards", "RushTDs", "Tackles", "Sacks", "InterceptionsDef", "PassBreakups", "FirstDowns", "FieldGoals", "Punts", "FumblesRecovered" }

local function clampInt(v, lo, hi) return math.clamp(math.floor((tonumber(v) or 0) + 0.5), lo, hi) end
function T.EquipmentSlots() return EQUIP_SLOTS end
function T.StatKeys() return STAT_KEYS end

function T.ToRGB(v, fb)
	if typeof(v) == "Color3" then return { math.round(v.R * 255), math.round(v.G * 255), math.round(v.B * 255) } end
	if type(v) == "table" and type(v[1]) == "number" then return { clampInt(v[1], 0, 255), clampInt(v[2] or 0, 0, 255), clampInt(v[3] or 0, 0, 255) } end
	return fb
end

function T.ToColor3(v, fb)
	if typeof(v) == "Color3" then return v end
	if type(v) == "table" and type(v[1]) == "number" then return Color3.fromRGB(clampInt(v[1], 0, 255), clampInt(v[2] or 0, 0, 255), clampInt(v[3] or 0, 0, 255)) end
	return fb
end

function T.DefaultAppearance()
	return { SkinTone = { 198, 146, 110 }, Hair = "DreadsFreeformLocs", HairColor = { 24, 20, 18 }, FacialHair = "None", FacialHairColor = { 24, 20, 18 }, EquippedOutfit = "GDStarterWhite", EquippedGear = table.clone(GEAR_SLOTS) }
end

function T.Get(playerName)
	local phys = Positions.GetPhysical("QB")
	local p = {
		Version = T.VERSION, PlayerName = playerName or "Athlete", Position = "QB", Build = "PocketPasser",
		OverallRating = 65, Attributes = Positions.MakeAttributeSet("QB", 65, nil, 25, 99),
		HeightInches = phys.height[3], WeightLbs = phys.weight[3],
		XP = 0, Level = 1, SkillPoints = 3, Coins = 500, IsNew = true,
		OwnedItems = {}, Badges = {}, Equipment = {}, CareerStats = {}, MatchHistory = {},
		Appearance = T.DefaultAppearance(), Settings = { Music = true, SFX = true }, CreatedAt = os.time(), LastSaved = 0,
	}
	for _, k in ipairs(STAT_KEYS) do p.CareerStats[k] = 0 end
	for _, s in ipairs(EQUIP_SLOTS) do p.Equipment[s] = "Default" end
	return p
end

function T.Migrate(d)
	if type(d) ~= "table" then return nil end
	if (tonumber(d.Version) or 1) < 2 then
		d.SkillPoints = d.SkillPoints or 3; d.Level = d.Level or 1
		d.MatchHistory = d.MatchHistory or {}; d.Settings = d.Settings or { Music = true, SFX = true }
		if type(d.CareerStats) == "table" and d.CareerStats.InterceptionsDef == nil then d.CareerStats.InterceptionsDef = 0 end
		d.IsNew = true; d.OwnedItems = d.OwnedItems or {}; d.Version = 2
	end
	return d
end

function T.Sanitize(data, playerName)
	local d = T.Migrate(data)
	if type(d) ~= "table" then return T.Get(playerName) end
	d.PlayerName = tostring(d.PlayerName or playerName or "Athlete")
	if #d.PlayerName < 1 or #d.PlayerName > 24 then d.PlayerName = playerName or "Athlete" end
	d.Position = Positions.IsValid(d.Position) and d.Position or "QB"
	local def = Positions.Definitions[d.Position]
	d.Build = def.builds[d.Build] and d.Build or (d.Position == "QB" and "PocketPasser" or next(def.builds))
	local phys = Positions.GetPhysical(d.Position)
	if phys then d.HeightInches = clampInt(d.HeightInches, phys.height[1], phys.height[2]); d.WeightLbs = clampInt(d.WeightLbs, phys.weight[1], phys.weight[2]) end
	local attrs = {}
	for a in pairs(Positions.AttributeMeta) do attrs[a] = clampInt(d.Attributes and d.Attributes[a], T.MIN_ATTR, T.MAX_ATTR) end
	d.Attributes = attrs
	d.XP = clampInt(d.XP, 0, T.MAX_XP); d.Level = clampInt(d.Level, 1, 99)
	d.SkillPoints = clampInt(d.SkillPoints, 0, 999); d.Coins = clampInt(d.Coins, 0, T.MAX_COINS)
	d.OverallRating = clampInt(d.OverallRating, 25, 99); d.IsNew = d.IsNew ~= false

	local owned, oc = {}, 0
	if type(d.OwnedItems) == "table" then
		for id in pairs(d.OwnedItems) do if oc >= 200 then break end; if type(id) == "string" and #id <= 48 then owned[id] = true; oc += 1 end end
	end
	d.OwnedItems = owned

	local badges = {}
	if type(d.Badges) == "table" then
		for _, b in ipairs(d.Badges) do if type(b) == "table" and type(b.id) == "string" and #b.id <= 48 then table.insert(badges, { id = b.id, tier = clampInt(b.tier, 1, 4) }) end end
	end
	d.Badges = badges

	local eq = {}
	for _, s in ipairs(EQUIP_SLOTS) do local v = d.Equipment and d.Equipment[s]; eq[s] = (type(v) == "string" and #v <= 48) and v or "Default" end
	d.Equipment = eq

	local stats = {}
	for _, k in ipairs(STAT_KEYS) do stats[k] = clampInt(d.CareerStats and d.CareerStats[k], 0, 1000000) end
	d.CareerStats = stats

	local hist = {}
	if type(d.MatchHistory) == "table" then
		for i, h in ipairs(d.MatchHistory) do
			if i > 10 then break end
			if type(h) == "table" then table.insert(hist, { Mode = tostring(h.Mode or "2v2"), Score = clampInt(h.Score, 0, 999), OppScore = clampInt(h.OppScore, 0, 999), Won = h.Won == true, XP = clampInt(h.XP, 0, 100000), Coins = clampInt(h.Coins, 0, 100000), Time = clampInt(h.Time, 0, os.time() + 60) }) end
		end
	end
	d.MatchHistory = hist

	local defA, rawA, gear = T.DefaultAppearance(), (type(d.Appearance) == "table" and d.Appearance or {}), table.clone(GEAR_SLOTS)
	if type(rawA.EquippedGear) == "table" then
		for k in pairs(gear) do if type(rawA.EquippedGear[k]) == "string" and #rawA.EquippedGear[k] <= 48 then gear[k] = rawA.EquippedGear[k] end end
	end
	d.Appearance = {
		SkinTone = T.ToRGB(rawA.SkinTone, defA.SkinTone),
		Hair = (type(rawA.Hair) == "string" and #rawA.Hair <= 48) and rawA.Hair or defA.Hair,
		HairColor = T.ToRGB(rawA.HairColor, defA.HairColor),
		FacialHair = (type(rawA.FacialHair) == "string" and #rawA.FacialHair <= 48) and rawA.FacialHair or defA.FacialHair,
		FacialHairColor = T.ToRGB(rawA.FacialHairColor, defA.FacialHairColor),
		EquippedOutfit = (type(rawA.EquippedOutfit) == "string" and #rawA.EquippedOutfit > 0 and #rawA.EquippedOutfit <= 48) and rawA.EquippedOutfit or defA.EquippedOutfit,
		EquippedGear = gear,
	}
	if type(d.Settings) ~= "table" then d.Settings = {} end
	d.Settings.Music = d.Settings.Music ~= false; d.Settings.SFX = d.Settings.SFX ~= false; d.Version = T.VERSION
	return d
end

return T
]=]
tpl.Parent = dsFolder
print("[f17_gameplay 01a] Upgraded DataSystems.ProfileTemplate + remotes.")

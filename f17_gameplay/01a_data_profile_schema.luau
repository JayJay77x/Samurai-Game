-- f17_gameplay/01a_data_profile_schema.luau
-- Edit-mode idempotent chunk (<8KB): creates persistence remotes and installs
-- ServerScriptService.DataProfileSchema for GridironPlayerProfile_v2 field preservation,
-- client-patch allowlist/sanitization, and Player attribute syncing.

local RS = game:GetService("ReplicatedStorage")
local SSS = game:GetService("ServerScriptService")
local SS = game:GetService("ServerStorage")

local function ensure(parent: Instance, cls: string, name: string): Instance
	local ex = parent:FindFirstChild(name)
	if ex and ex:IsA(cls) then return ex end
	if ex then ex:Destroy() end
	local i = Instance.new(cls); i.Name = name; i.Parent = parent; return i
end

ensure(RS, "RemoteFunction", "GetPlayerProfile")
ensure(RS, "RemoteFunction", "SavePlayerProfile")
ensure(RS, "RemoteEvent", "PlayerProfileLoaded")
ensure(RS, "RemoteEvent", "PlayerProfileSaved")
ensure(RS, "RemoteEvent", "PlayerRecordUpdated")
ensure(RS, "RemoteEvent", "BuildGateRejected")
ensure(SS, "BindableEvent", "RecordMatchResult")

local old = SSS:FindFirstChild("DataProfileSchema")
if old then old:Destroy() end

local mod = Instance.new("ModuleScript")
mod.Name = "DataProfileSchema"
mod.Source = [=[
local Http = game:GetService("HttpService")
local S = {}

-- Server-owned keys that client SavePlayerProfile patches can never set inside ActiveBuild.
local BLOCKED = {
	currency = true, coins = true, cash = true, vc = true, gems = true,
	unlocks = true, unlocked = true, inventory = true, owned = true,
	ratings = true, rating = true, ovr = true, overall = true,
	wins = true, losses = true, record = true, rep = true, xp = true, rank = true, mmr = true, elo = true,
}

S.CLIENT_FIELDS = {
	"HasBuild", "ActiveBuild", "SkinTone", "Hair", "HairColor",
	"FacialHair", "FacialHairColor", "EquippedOutfit", "EquippedGear",
}

function S.DefaultProfile()
	return {
		Wins = 0, Losses = 0, HasBuild = false, ActiveBuild = nil,
		SkinTone = { 198, 146, 110 },
		Hair = "DreadsFreeformLocs", HairColor = { 24, 20, 18 },
		FacialHair = "None", FacialHairColor = { 24, 20, 18 },
		EquippedOutfit = "GDStarterWhite",
		EquippedGear = {
			Helmet = "", Facemask = "", Visor = "",
			LeftArm = "", RightArm = "", LeftGlove = "", RightGlove = "",
			LeftLeg = "", RightLeg = "", Socks = "GDCrewWhite", Cleats = "GDCleatWhite",
		},
	}
end

function S.ToC3(v: any, fb: Color3): Color3
	if typeof(v) == "Color3" then return v end
	if type(v) == "table" and type(v[1]) == "number" then
		return Color3.fromRGB(math.clamp(math.round(v[1]), 0, 255), math.clamp(math.round(v[2] or 0), 0, 255), math.clamp(math.round(v[3] or 0), 0, 255))
	end
	return fb
end

function S.ToRGB(v: any, fb: { number }): { number }
	if typeof(v) == "Color3" then return { math.round(v.R * 255), math.round(v.G * 255), math.round(v.B * 255) } end
	if type(v) == "table" and type(v[1]) == "number" then
		return { math.clamp(math.round(v[1]), 0, 255), math.clamp(math.round(v[2] or 0), 0, 255), math.clamp(math.round(v[3] or 0), 0, 255) }
	end
	return fb
end

function S.CleanBuild(raw: any, depth: number?): any
	if type(raw) ~= "table" or (depth or 0) > 3 then return nil end
	local out, n = {}, 0
	for k, v in pairs(raw) do
		if type(k) == "string" and not BLOCKED[string.lower(k)] and n < 24 then
			local tv = type(v)
			if tv == "string" and #v <= 64 then out[k] = v; n += 1
			elseif tv == "number" and v == v and math.abs(v) < 1e6 then out[k] = v; n += 1
			elseif tv == "boolean" then out[k] = v; n += 1
			elseif tv == "table" then
				local sub = S.CleanBuild(v, (depth or 0) + 1)
				if sub then out[k] = sub; n += 1 end
			end
		end
	end
	return if n > 0 then out else nil
end

-- Preserves all unknown/server-owned fields from GridironPlayerProfile_v2 (currency, unlocks, ratings, etc.)
function S.MergeProfile(raw: any)
	local p = if type(raw) == "table" then table.clone(raw) else {}
	local def = S.DefaultProfile()
	p.Wins = math.max(0, math.floor(tonumber(p.Wins) or 0))
	p.Losses = math.max(0, math.floor(tonumber(p.Losses) or 0))
	p.ActiveBuild = if type(p.ActiveBuild) == "table" and next(p.ActiveBuild) ~= nil then p.ActiveBuild else nil
	p.HasBuild = (p.ActiveBuild ~= nil) or (p.HasBuild == true)
	p.SkinTone = S.ToRGB(p.SkinTone, def.SkinTone)
	p.Hair = if type(p.Hair) == "string" then p.Hair else def.Hair
	p.HairColor = S.ToRGB(p.HairColor, def.HairColor)
	p.FacialHair = if type(p.FacialHair) == "string" then p.FacialHair else def.FacialHair
	p.FacialHairColor = S.ToRGB(p.FacialHairColor, def.FacialHairColor)
	p.EquippedOutfit = if type(p.EquippedOutfit) == "string" and #p.EquippedOutfit > 0 then p.EquippedOutfit else def.EquippedOutfit
	local gear = table.clone(def.EquippedGear)
	if type(p.EquippedGear) == "table" then
		for k in pairs(gear) do if type(p.EquippedGear[k]) == "string" then gear[k] = p.EquippedGear[k] end end
	end
	p.EquippedGear = gear
	return p
end

function S.SyncAttrs(pl: Player, p: any)
	local hb = p.HasBuild == true
	pl:SetAttribute("Wins", p.Wins); pl:SetAttribute("Losses", p.Losses)
	pl:SetAttribute("HasBuild", hb); pl:SetAttribute("HasGridironBuild", hb)
	pl:SetAttribute("SkinTone", S.ToC3(p.SkinTone, Color3.fromRGB(198, 146, 110)))
	pl:SetAttribute("EquippedHair", p.Hair)
	pl:SetAttribute("EquippedHairColor", S.ToC3(p.HairColor, Color3.fromRGB(24, 20, 18)))
	pl:SetAttribute("EquippedFacialHair", p.FacialHair)
	pl:SetAttribute("EquippedFacialHairColor", S.ToC3(p.FacialHairColor, Color3.fromRGB(24, 20, 18)))
	pl:SetAttribute("EquippedOutfit", p.EquippedOutfit)
	local okG, gj = pcall(Http.JSONEncode, Http, p.EquippedGear)
	if okG then pl:SetAttribute("EquippedGearJSON", gj) end
	if p.ActiveBuild then
		local okB, bj = pcall(Http.JSONEncode, Http, p.ActiveBuild)
		if okB then pl:SetAttribute("ActiveBuildJSON", bj) end
	else
		pl:SetAttribute("ActiveBuildJSON", nil)
	end
end

return S
]=]
mod.Parent = SSS

print("[f17_gameplay 01a] Installed DataProfileSchema + remotes.")

-- f17_gameplay/01b_data_profile_sync.luau
-- Edit-mode idempotent chunk (<8KB): installs ServerScriptService.DataSystems.ProfileSync
-- handling Player attribute syncing (Wins, Losses, HasGridironBuild, Appearance) and
-- strict client-safe patch validation (blocking currency, unlocks, ratings, and W-L mutations).

local SSS = game:GetService("ServerScriptService")
local dsFolder = SSS:WaitForChild("DataSystems")
local old = dsFolder:FindFirstChild("ProfileSync")
if old then old:Destroy() end

local mod = Instance.new("ModuleScript")
mod.Name = "ProfileSync"
mod.Source = [=[
local Http = game:GetService("HttpService")
local RS = game:GetService("ReplicatedStorage")
local ProfileTemplate = require(script.Parent:WaitForChild("ProfileTemplate"))
local Config = RS:WaitForChild("Config")
local Positions = require(Config:WaitForChild("Positions"))
local bdgM = Config:FindFirstChild("BadgeConfig")
local BadgeConfig = if bdgM and bdgM:IsA("ModuleScript") then require(bdgM) else nil
local brMod = Config:FindFirstChild("BuilderRules")
local BuilderRules = if brMod and brMod:IsA("ModuleScript") then require(brMod) else nil

local Sync = {}

function Sync.CanEquip(profile, folderName, id)
	local cos = RS:FindFirstChild("GridironCosmetics")
	local fld = cos and cos:FindFirstChild(folderName)
	local item = fld and fld:FindFirstChild(id)
	if not item then return false end
	local price = tonumber(item:GetAttribute("Price")) or 0
	if price <= 0 or item:GetAttribute("IsFree") == true then return true end
	return type(profile.OwnedItems) == "table" and profile.OwnedItems[id] == true
end

function Sync.ApplyAttributes(pl, session)
	if not session or not session.profile then return end
	local p = session.profile
	local st = p.CareerStats or {}
	local w, l = math.floor(tonumber(st.Wins) or 0), math.floor(tonumber(st.Losses) or 0)
	local hb = p.IsNew == false
	local app = p.Appearance or ProfileTemplate.DefaultAppearance()
	p.Appearance = app

	local prevW, prevL = pl:GetAttribute("Wins"), pl:GetAttribute("Losses")
	pl:SetAttribute("Wins", w); pl:SetAttribute("Losses", l)
	pl:SetAttribute("HasBuild", hb); pl:SetAttribute("HasGridironBuild", hb)
	pl:SetAttribute("ProfileLoadError", session.loadFailed == true)
	pl:SetAttribute("SkinTone", ProfileTemplate.ToColor3(app.SkinTone, Color3.fromRGB(198, 146, 110)))
	pl:SetAttribute("EquippedHair", tostring(app.Hair or ""))
	pl:SetAttribute("EquippedHairColor", ProfileTemplate.ToColor3(app.HairColor, Color3.fromRGB(24, 20, 18)))
	pl:SetAttribute("EquippedFacialHair", tostring(app.FacialHair or "None"))
	pl:SetAttribute("EquippedFacialHairColor", ProfileTemplate.ToColor3(app.FacialHairColor, Color3.fromRGB(24, 20, 18)))
	pl:SetAttribute("EquippedOutfit", tostring(app.EquippedOutfit or "GDStarterWhite"))
	local okG, gj = pcall(Http.JSONEncode, Http, app.EquippedGear or {})
	if okG then pl:SetAttribute("EquippedGearJSON", gj) end

	if prevW ~= w or prevL ~= l then
		local r = RS:FindFirstChild("PlayerRecordUpdated")
		if r and r:IsA("RemoteEvent") then r:FireAllClients(pl, w, l) end
	end
end

-- Strict client allowlist: appearance + validated Position/Build/Physicals only.
-- Never allows client requests to set Coins, XP, SkillPoints, OverallRating, Attributes, OwnedItems, or Wins/Losses.
function Sync.ApplyClientPatch(profile, patch)
	if not profile or type(patch) ~= "table" then return false, false end
	local app = profile.Appearance or ProfileTemplate.DefaultAppearance()
	profile.Appearance = app
	local changed, unlockedBuild = false, false

	if patch.SkinTone ~= nil then app.SkinTone = ProfileTemplate.ToRGB(patch.SkinTone, app.SkinTone); changed = true end
	if type(patch.Hair) == "string" and #patch.Hair <= 48 then app.Hair = patch.Hair; changed = true end
	if patch.HairColor ~= nil then app.HairColor = ProfileTemplate.ToRGB(patch.HairColor, app.HairColor); changed = true end
	if type(patch.FacialHair) == "string" and #patch.FacialHair <= 48 then app.FacialHair = patch.FacialHair; changed = true end
	if patch.FacialHairColor ~= nil then app.FacialHairColor = ProfileTemplate.ToRGB(patch.FacialHairColor, app.FacialHairColor); changed = true end
	if type(patch.EquippedOutfit) == "string" and #patch.EquippedOutfit > 0 and Sync.CanEquip(profile, "Outfits", patch.EquippedOutfit) then
		app.EquippedOutfit = patch.EquippedOutfit; changed = true
	end
	if type(patch.EquippedGear) == "table" then
		for k, v in pairs(patch.EquippedGear) do
			if app.EquippedGear[k] ~= nil and type(v) == "string" and #v <= 48 then
				if v == "" or Sync.CanEquip(profile, "Gear", v) then app.EquippedGear[k] = v; changed = true end
			end
		end
	end

	local b = patch.ActiveBuild
	if type(b) == "table" then
		local br = BuilderRules
		if not br then local m = Config:FindFirstChild("BuilderRules"); if m and m:IsA("ModuleScript") then br = require(m); BuilderRules = br end end
		if br then
			local okB, errB, norm = br.ValidateBuild(b)
			if not okB then return false, false, errB end
			profile.Position, profile.Build = norm.Position, norm.Build
			profile.HeightInches, profile.WeightLbs = norm.HeightInches, norm.WeightLbs
			profile.WingspanInches, profile.BodyType = norm.WingspanInches, norm.BodyType
			profile.PotentialAttributes, profile.BuildPotential = norm.PotentialAttributes, norm.PotentialAttributes
			profile.PotentialOVR = norm.PotentialOVR
			profile.BadgeCounts = norm.Badges and norm.Badges.counts or nil
			if profile.IsNew then
				profile.Attributes = br.MakeStartingAttributes(norm.Position, norm.Build, norm.PotentialAttributes)
				profile.OverallRating = Positions.CalculateOVR(norm.Position, profile.Attributes)
				unlockedBuild = true
			end
			if BadgeConfig then profile.Badges = BadgeConfig.Evaluate(profile) end
			profile.IsNew = false; changed = true
		else
			local pos = tostring(b.Position or b.position or "")
			local bld = tostring(b.Build or b.build or b.Archetype or b.archetype or "")
			if Positions.IsValid(pos) and Positions.Definitions[pos].builds[bld] then
				local phys = Positions.GetPhysical(pos)
				profile.Position = pos; profile.Build = bld
				if phys then
					local hi = tonumber(b.HeightInches or b.heightInches) or phys.height[3]
					local wl = tonumber(b.WeightLbs or b.weightLbs) or phys.weight[3]
					profile.HeightInches = math.clamp(math.floor(hi + 0.5), phys.height[1], phys.height[2])
					profile.WeightLbs = math.clamp(math.floor(wl + 0.5), phys.weight[1], phys.weight[2])
				end
				if profile.IsNew then unlockedBuild = true end
				profile.IsNew = false; changed = true
			else
				return false, false, "InvalidBuild"
			end
		end
	end

	return changed, unlockedBuild, nil
end

return Sync
]=]
mod.Parent = dsFolder
print("[f17_gameplay 01b] Installed DataSystems.ProfileSync.")

-- Chunk 04: Build 4 Free Starter Clothes Sets + Apply Textured Starter Outfit to Rig 2
-- Run in Roblox Studio Edit mode via run_code (self-contained, idempotent, < 8KB)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local root = ReplicatedStorage:FindFirstChild("GridironCosmetics")
if not root then
	root = Instance.new("Folder")
	root.Name = "GridironCosmetics"
	root.Parent = ReplicatedStorage
end

local outfitsFolder = root:FindFirstChild("Outfits")
if not outfitsFolder then
	outfitsFolder = Instance.new("Folder")
	outfitsFolder.Name = "Outfits"
	outfitsFolder.Parent = root
end

local OUTFIT_SPECS = {
	{
		id = "StarterJerseySet",
		name = "Gridiron Home Jersey",
		desc = "Textured crimson mesh jersey, black athletic shorts, crew socks, and leather cleats.",
		primary = Color3.fromRGB(165, 28, 42),
		secondary = Color3.fromRGB(26, 28, 34),
		accent = Color3.fromRGB(244, 246, 250),
		jerseyNum = "1",
		topStyle = "Jersey",
		bottomStyle = "Shorts",
		cleatStyle = "Cleats",
	},
	{
		id = "AwayJerseySet",
		name = "Gridiron Away Jersey",
		desc = "Crisp white/navy away jersey, navy training shorts, and white/navy leather cleats.",
		primary = Color3.fromRGB(240, 243, 248),
		secondary = Color3.fromRGB(22, 42, 82),
		accent = Color3.fromRGB(22, 42, 82),
		jerseyNum = "7",
		topStyle = "Jersey",
		bottomStyle = "Shorts",
		cleatStyle = "Cleats",
	},
	{
		id = "PracticeHoodieSet",
		name = "Sideline Hoodie & Compression",
		desc = "Heather charcoal fleece hoodie with hood/pocket, black compression tights, and leather cleats.",
		primary = Color3.fromRGB(58, 62, 70),
		secondary = Color3.fromRGB(22, 24, 28),
		accent = Color3.fromRGB(224, 178, 56),
		jerseyNum = "12",
		topStyle = "Hoodie",
		bottomStyle = "Compression",
		cleatStyle = "Cleats",
	},
	{
		id = "CompressionProSet",
		name = "Pro Compression & Padded Shorts",
		desc = "Royal blue pro compression top, padded training shorts with thigh pads, and leather cleats.",
		primary = Color3.fromRGB(28, 78, 178),
		secondary = Color3.fromRGB(24, 26, 32),
		accent = Color3.fromRGB(242, 245, 250),
		jerseyNum = "24",
		topStyle = "Compression",
		bottomStyle = "Shorts",
		cleatStyle = "Cleats",
	},
}

for _, spec in ipairs(OUTFIT_SPECS) do
	local existing = outfitsFolder:FindFirstChild(spec.id)
	if existing then
		existing:Destroy()
	end
	local f = Instance.new("Folder")
	f.Name = spec.id
	f:SetAttribute("CosmeticId", spec.id)
	f:SetAttribute("DisplayName", spec.name)
	f:SetAttribute("Category", "Outfit")
	f:SetAttribute("Description", spec.desc)
	f:SetAttribute("Price", 0)
	f:SetAttribute("IsFree", true)
	f:SetAttribute("PrimaryColor", spec.primary)
	f:SetAttribute("SecondaryColor", spec.secondary)
	f:SetAttribute("AccentColor", spec.accent)
	f:SetAttribute("JerseyNumber", spec.jerseyNum)
	f:SetAttribute("TopStyle", spec.topStyle)
	f:SetAttribute("BottomStyle", spec.bottomStyle)
	f:SetAttribute("CleatStyle", spec.cleatStyle)
	f:SetAttribute("ShirtTemplateId", "")
	f:SetAttribute("PantsTemplateId", "")
	f:SetAttribute("FabricTextureId", "rbxasset://textures/SurfacesDefault.png")
	f.Parent = outfitsFolder
end

local outfitUtilMod = root:FindFirstChild("OutfitUtil")
local skinUtilMod = root:FindFirstChild("SkinToneUtil")
local starterSet = outfitsFolder:FindFirstChild("StarterJerseySet")

if outfitUtilMod and outfitUtilMod:IsA("ModuleScript") and starterSet then
	local tmpOutfit = outfitUtilMod:Clone()
	local okO, OutfitUtil = pcall(require, tmpOutfit)
	tmpOutfit:Destroy()

	local SkinToneUtil = nil
	if skinUtilMod and skinUtilMod:IsA("ModuleScript") then
		local tmpSkin = skinUtilMod:Clone()
		local okS, modS = pcall(require, tmpSkin)
		tmpSkin:Destroy()
		if okS then
			SkinToneUtil = modS
		end
	end

	if okO and OutfitUtil then
		local targets = {
			{ rig = workspace:FindFirstChild("football player rig 2"), label = 'Workspace["football player rig 2"]' },
			{ rig = StarterPlayer:FindFirstChild("StarterCharacter"), label = "StarterPlayer.StarterCharacter" },
		}
		for _, entry in ipairs(targets) do
			if entry.rig then
				OutfitUtil.ApplyOutfit(entry.rig, starterSet)
				if SkinToneUtil then
					SkinToneUtil.SyncFaceParts(entry.rig)
				end
				print("[Chunk 04] Applied StarterJerseySet to " .. entry.label)
			else
				print("[Chunk 04] Skipped (not found): " .. entry.label)
			end
		end
	else
		warn("[Chunk 04] Could not require OutfitUtil; run Chunks 02-03 first.")
	end
else
	warn("[Chunk 04] OutfitUtil missing; run Chunks 02-03 before Chunk 04.")
end

print("[Chunk 04] Done: 4 free starter outfits created & applied to rig 2.")

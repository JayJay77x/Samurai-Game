-- Chunk 03: Install ReplicatedStorage.GridironCosmetics.OutfitUtil (ModuleScript)
-- Run in Roblox Studio Edit mode via run_code (self-contained, idempotent, < 8KB)

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local root = ReplicatedStorage:FindFirstChild("GridironCosmetics")
if not root then
	root = Instance.new("Folder")
	root.Name = "GridironCosmetics"
	root.Parent = ReplicatedStorage
end

local outfitUtilSource = [[
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local root = ReplicatedStorage:WaitForChild("GridironCosmetics")
local OutfitDetails = require(root:WaitForChild("OutfitDetails"))

local OutfitUtil = {}

local DEFAULT_FABRIC_TEX = "rbxasset://textures/SurfacesDefault.png"
local TOP_PARTS = { UpperTorso = true, LowerTorso = true }
local LEG_PARTS = { LeftUpperLeg = true, RightUpperLeg = true }
local SOCK_PARTS = { LeftLowerLeg = true, RightLowerLeg = true }
local FOOT_PARTS = { LeftFoot = true, RightFoot = true }

local function ensureClassicClothing(rig: Instance, shirtId: string, pantsId: string)
	local shirt = rig:FindFirstChildOfClass("Shirt")
	if not shirt then
		shirt = Instance.new("Shirt")
		shirt.Name = "GridironStarterShirt"
		shirt.Parent = rig
	end
	if shirtId ~= "" then
		shirt.ShirtTemplate = shirtId
	end

	local pants = rig:FindFirstChildOfClass("Pants")
	if not pants then
		pants = Instance.new("Pants")
		pants.Name = "GridironStarterPants"
		pants.Parent = rig
	end
	if pantsId ~= "" then
		pants.PantsTemplate = pantsId
	end
end

local function styleExistingClothingMeshes(rig: Instance, primary: Color3, secondary: Color3, accent: Color3, texId: string)
	for _, desc in ipairs(rig:GetDescendants()) do
		if desc:IsA("BasePart") and not desc:FindFirstAncestor("GridironOutfitDetails") then
			local n = string.lower(desc.Name)
			if string.find(n, "jersey", 1, true) or string.find(n, "shirt", 1, true) or string.find(n, "hoodie", 1, true) then
				desc.Color = primary
				desc.Material = Enum.Material.Fabric
				OutfitDetails.ApplyFabricTex(desc, accent, texId, 1.4, 0.82)
			elseif string.find(n, "short", 1, true) or string.find(n, "pant", 1, true) then
				desc.Color = secondary
				desc.Material = Enum.Material.Fabric
				OutfitDetails.ApplyFabricTex(desc, primary, texId, 1.4, 0.84)
			elseif string.find(n, "cleat", 1, true) or string.find(n, "shoe", 1, true) or string.find(n, "glove", 1, true) then
				desc.Color = secondary
				desc.Material = Enum.Material.Leather
				OutfitDetails.ApplyFabricTex(desc, accent, texId, 0.9, 0.86)
			elseif string.find(n, "sock", 1, true) or string.find(n, "sleeve", 1, true) then
				desc.Color = accent
				desc.Material = Enum.Material.Fabric
				OutfitDetails.ApplyFabricTex(desc, secondary, texId, 1.2, 0.85)
			end
		end
	end
end

function OutfitUtil.ClearOutfit(rig: Instance)
	local prev = rig:FindFirstChild("GridironOutfitDetails")
	if prev then
		prev:Destroy()
	end
	for _, desc in ipairs(rig:GetDescendants()) do
		if desc:IsA("BasePart") then
			OutfitDetails.ClearTextures(desc)
		end
	end
end

function OutfitUtil.ApplyOutfit(rig: Instance, outfitFolder: Instance): boolean
	if not rig or not outfitFolder then
		return false
	end
	OutfitUtil.ClearOutfit(rig)

	local primary = outfitFolder:GetAttribute("PrimaryColor") or Color3.fromRGB(165, 28, 42)
	local secondary = outfitFolder:GetAttribute("SecondaryColor") or Color3.fromRGB(26, 28, 34)
	local accent = outfitFolder:GetAttribute("AccentColor") or Color3.fromRGB(244, 246, 250)
	local jerseyNum = tostring(outfitFolder:GetAttribute("JerseyNumber") or "1")
	local topStyle = tostring(outfitFolder:GetAttribute("TopStyle") or "Jersey")
	local bottomStyle = tostring(outfitFolder:GetAttribute("BottomStyle") or "Shorts")
	local shirtId = tostring(outfitFolder:GetAttribute("ShirtTemplateId") or "")
	local pantsId = tostring(outfitFolder:GetAttribute("PantsTemplateId") or "")
	local texId = tostring(outfitFolder:GetAttribute("FabricTextureId") or DEFAULT_FABRIC_TEX)
	if texId == "" then
		texId = DEFAULT_FABRIC_TEX
	end

	ensureClassicClothing(rig, shirtId, pantsId)
	styleExistingClothingMeshes(rig, primary, secondary, accent, texId)

	for _, child in ipairs(rig:GetChildren()) do
		if child:IsA("BasePart") then
			if TOP_PARTS[child.Name] then
				child.Color = primary
				child.Material = Enum.Material.Fabric
				OutfitDetails.ApplyFabricTex(child, accent, texId, 1.4, 0.82)
			elseif LEG_PARTS[child.Name] then
				child.Color = secondary
				child.Material = Enum.Material.Fabric
				OutfitDetails.ApplyFabricTex(child, primary, texId, 1.4, 0.84)
			elseif SOCK_PARTS[child.Name] then
				local sockCol = if bottomStyle == "Compression" then secondary else accent
				child.Color = sockCol
				child.Material = Enum.Material.Fabric
				OutfitDetails.ApplyFabricTex(child, primary, texId, 1.2, 0.86)
			elseif FOOT_PARTS[child.Name] then
				child.Color = secondary
				child.Material = Enum.Material.Leather
				OutfitDetails.ApplyFabricTex(child, accent, texId, 0.8, 0.86)
			end
		end
	end

	OutfitDetails.Build3DDetails(rig, primary, secondary, accent, jerseyNum, topStyle, texId)
	rig:SetAttribute("EquippedOutfit", outfitFolder.Name)
	return true
end

return OutfitUtil
]]

local old = root:FindFirstChild("OutfitUtil")
if old then
	old:Destroy()
end
local mod = Instance.new("ModuleScript")
mod.Name = "OutfitUtil"
mod.Source = outfitUtilSource
mod.Parent = root
print("[Chunk 03] Done: ReplicatedStorage.GridironCosmetics.OutfitUtil installed.")

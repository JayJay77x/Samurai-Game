-- Chunk 03: Install Upgraded OutfitUtil (Fitted R15 GD Sportswear, Natural Bare Limbs)
-- Run in Roblox Studio Edit mode via run_code (self-contained, idempotent, < 8 KB)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local root = ReplicatedStorage:FindFirstChild("GridironCosmetics")
if not root then
	root = Instance.new("Folder")
	root.Name = "GridironCosmetics"
	root.Parent = ReplicatedStorage
end

local utilSource = [[
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local root = ReplicatedStorage:WaitForChild("GridironCosmetics")
local OutfitDetails = require(root:WaitForChild("OutfitDetails"))
local SkinToneUtil = require(root:WaitForChild("SkinToneUtil"))

local OutfitUtil = {}

local TORSO_PARTS = { UpperTorso = true, LowerTorso = true }
local UPPER_ARMS = { LeftUpperArm = true, RightUpperArm = true }
local LOWER_ARMS = { LeftLowerArm = true, RightLowerArm = true }
local HANDS = { LeftHand = true, RightHand = true }
local UPPER_LEGS = { LeftUpperLeg = true, RightUpperLeg = true }
local LOWER_LEGS = { LeftLowerLeg = true, RightLowerLeg = true }
local FEET = { LeftFoot = true, RightFoot = true }

local function syncOptionalClassicClothing(rig: Instance, shirtId: string, pantsId: string)
	for _, child in ipairs(rig:GetChildren()) do
		if child:IsA("Shirt") and (shirtId == "" or child.ShirtTemplate == "") then
			child:Destroy()
		elseif child:IsA("Pants") and (pantsId == "" or child.PantsTemplate == "") then
			child:Destroy()
		end
	end
	if shirtId ~= "" then
		local shirt = rig:FindFirstChildOfClass("Shirt") or Instance.new("Shirt")
		shirt.Name = "GDClassicShirt"
		shirt.ShirtTemplate = shirtId
		shirt.Parent = rig
	end
	if pantsId ~= "" then
		local pants = rig:FindFirstChildOfClass("Pants") or Instance.new("Pants")
		pants.Name = "GDClassicPants"
		pants.PantsTemplate = pantsId
		pants.Parent = rig
	end
end

local function stylePart(part: BasePart, color: Color3, material: Enum.Material, covered: boolean)
	SkinToneUtil.StripStaleBodyTexture(part, part.Name == "Head")
	OutfitDetails.ClearTextures(part)
	part.Color = color
	part.Material = material
	part:SetAttribute("GDGarmentCovered", covered)
end

function OutfitUtil.ClearOutfit(rig: Instance)
	for _, name in ipairs({ "GridironOutfitDetails", "GDOutfitBranding" }) do
		local prev = rig:FindFirstChild(name)
		if prev then
			prev:Destroy()
		end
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

	local skinColor = SkinToneUtil.GetSkinTone(rig)
	SkinToneUtil.EnsureBodyColors(rig, skinColor)

	local topColor = outfitFolder:GetAttribute("PrimaryColor") or Color3.fromRGB(246, 248, 250)
	local bottomColor = outfitFolder:GetAttribute("SecondaryColor") or Color3.fromRGB(242, 245, 248)
	local accentColor = outfitFolder:GetAttribute("AccentColor") or Color3.fromRGB(34, 197, 94)
	local logoColor = outfitFolder:GetAttribute("LogoColor") or Color3.fromRGB(18, 22, 30)
	local shoeColor = outfitFolder:GetAttribute("ShoeColor") or Color3.fromRGB(238, 240, 244)
	local topStyle = tostring(outfitFolder:GetAttribute("TopStyle") or "Tee")
	local bottomStyle = tostring(outfitFolder:GetAttribute("BottomStyle") or "Shorts")
	local shirtId = tostring(outfitFolder:GetAttribute("ShirtTemplateId") or "")
	local pantsId = tostring(outfitFolder:GetAttribute("PantsTemplateId") or "")

	syncOptionalClassicClothing(rig, shirtId, pantsId)

	local coverLowerArms = (topStyle == "Hoodie" or topStyle == "LongSleeve")
	local coverUpperArms = (topStyle ~= "Tank")
	local coverLowerLegs = (bottomStyle == "Compression" or bottomStyle == "Pants")

	for _, child in ipairs(rig:GetChildren()) do
		if child:IsA("BasePart") and child.Name ~= "HumanoidRootPart" then
			local n = child.Name
			if n == "Head" then
				stylePart(child, skinColor, Enum.Material.SmoothPlastic, false)
			elseif TORSO_PARTS[n] then
				-- LowerTorso matches topColor on tees/hoodies for a smooth untucked athletic tee silhouette
				stylePart(child, topColor, Enum.Material.Fabric, true)
			elseif UPPER_ARMS[n] then
				if coverUpperArms then
					stylePart(child, topColor, Enum.Material.Fabric, true)
				else
					stylePart(child, skinColor, Enum.Material.SmoothPlastic, false)
				end
			elseif LOWER_ARMS[n] then
				if coverLowerArms then
					stylePart(child, topColor, Enum.Material.Fabric, true)
				else
					stylePart(child, skinColor, Enum.Material.SmoothPlastic, false)
				end
			elseif HANDS[n] then
				stylePart(child, skinColor, Enum.Material.SmoothPlastic, false)
			elseif UPPER_LEGS[n] then
				stylePart(child, bottomColor, Enum.Material.Fabric, true)
			elseif LOWER_LEGS[n] then
				if coverLowerLegs then
					stylePart(child, bottomColor, Enum.Material.Fabric, true)
				else
					stylePart(child, skinColor, Enum.Material.SmoothPlastic, false)
				end
			elseif FEET[n] then
				stylePart(child, shoeColor, Enum.Material.SmoothPlastic, true)
			end
		end
	end

	OutfitDetails.BuildGDBranding(rig, logoColor, accentColor, topStyle, bottomStyle)
	SkinToneUtil.SyncFaceParts(rig, skinColor)
	rig:SetAttribute("EquippedOutfit", outfitFolder.Name)
	return true
end

return OutfitUtil
]]

local existing = root:FindFirstChild("OutfitUtil")
if existing then
	existing:Destroy()
end
local mod = Instance.new("ModuleScript")
mod.Name = "OutfitUtil"
mod.Source = utilSource
mod.Parent = root

print("[Chunk 03] Done: Upgraded GD OutfitUtil installed.")

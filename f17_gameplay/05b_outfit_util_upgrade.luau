-- f17_gameplay/05b_outfit_util_upgrade.luau
-- Edit-mode idempotent chunk (<8KB): upgrades ReplicatedStorage.GridironCosmetics.OutfitUtil
-- so ApplyOutfit preserves natural skin on all R15 limbs and delegates garment shells to
-- FittedGarmentBuilder (eliminating the painted-on "skinny suit" look).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local root = ReplicatedStorage:WaitForChild("GridironCosmetics")

local oldUtil = root:FindFirstChild("OutfitUtil")
if oldUtil then oldUtil:Destroy() end

local uMod = Instance.new("ModuleScript")
uMod.Name = "OutfitUtil"
uMod.Source = [=[
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local root = ReplicatedStorage:WaitForChild("GridironCosmetics")
local SkinToneUtil = require(root:WaitForChild("SkinToneUtil"))
local Garments = require(root:WaitForChild("FittedGarmentBuilder"))

local OutfitUtil = {}

local BODY_PARTS = {
	Head = true, UpperTorso = true, LowerTorso = true,
	LeftUpperArm = true, LeftLowerArm = true, LeftHand = true,
	RightUpperArm = true, RightLowerArm = true, RightHand = true,
	LeftUpperLeg = true, LeftLowerLeg = true, LeftFoot = true,
	RightUpperLeg = true, RightLowerLeg = true, RightFoot = true,
}

function OutfitUtil.ClearOutfit(rig: Instance)
	for _, n in ipairs({ "GDLayeredOutfit", "GDOutfitBranding", "GridironOutfitDetails" }) do
		local c = rig:FindFirstChild(n)
		if c then c:Destroy() end
	end
end

function OutfitUtil.ApplyOutfit(rig: Instance, outfitFolder: Instance): boolean
	if not rig or not outfitFolder then return false end
	local skinColor = SkinToneUtil.GetSkinTone(rig)
	SkinToneUtil.EnsureBodyColors(rig, skinColor)

	-- Keep all underlying R15 limbs natural skin (never paint body parts as clothes)
	for _, c in ipairs(rig:GetChildren()) do
		if c:IsA("Shirt") or c:IsA("Pants") then
			c:Destroy()
		elseif c:IsA("BasePart") and BODY_PARTS[c.Name] then
			SkinToneUtil.StripStaleBodyTexture(c, c.Name == "Head")
			c.Color = skinColor
			c.Material = Enum.Material.SmoothPlastic
			c:SetAttribute("GDGarmentCovered", false)
		end
	end

	Garments.BuildOutfit(rig, {
		topColor = outfitFolder:GetAttribute("PrimaryColor") or Color3.fromRGB(246, 248, 250),
		bottomColor = outfitFolder:GetAttribute("SecondaryColor") or Color3.fromRGB(242, 245, 248),
		logoColor = outfitFolder:GetAttribute("LogoColor") or Color3.fromRGB(16, 22, 34),
		accentColor = outfitFolder:GetAttribute("AccentColor") or Color3.fromRGB(34, 197, 94),
		shoeColor = outfitFolder:GetAttribute("ShoeColor") or Color3.fromRGB(242, 244, 248),
		sockColor = outfitFolder:GetAttribute("SockColor") or Color3.fromRGB(244, 246, 249),
		topStyle = tostring(outfitFolder:GetAttribute("TopStyle") or "Tee"),
		bottomStyle = tostring(outfitFolder:GetAttribute("BottomStyle") or "Shorts"),
		jerseyNumber = tostring(outfitFolder:GetAttribute("JerseyNumber") or "1"),
	})

	SkinToneUtil.SyncFaceParts(rig, skinColor)
	rig:SetAttribute("EquippedOutfit", outfitFolder.Name)
	return true
end

return OutfitUtil
]=]
uMod.Parent = root

print("[f17_gameplay 05b] Upgraded OutfitUtil to real layered GD clothing.")

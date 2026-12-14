-- Chunk 05: Verify Rig Skin Tone, Clean GD Starter Outfit, Sculpted Hair Fit & Zero Blocky Parts
-- Run in Roblox Studio Edit mode via run_code (self-contained, idempotent, < 8 KB)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local root = ReplicatedStorage:FindFirstChild("GridironCosmetics")
assert(root, "[Chunk 05] GridironCosmetics missing; run Chunks 01-04 first.")

local hairsFolder = root:FindFirstChild("Hairs")
local outfitsFolder = root:FindFirstChild("Outfits")

local function auditRig(rig: Instance?, label: string)
	if not rig then
		print("[Chunk 05] Missing: " .. label)
		return
	end
	local hasLegacyBlocks = rig:FindFirstChild("GridironOutfitDetails") ~= nil
	local hasEmptyShirt = false
	for _, c in ipairs(rig:GetChildren()) do
		if (c:IsA("Shirt") and c.ShirtTemplate == "") or (c:IsA("Pants") and c.PantsTemplate == "") then
			hasEmptyShirt = true
		end
	end
	local branding = rig:FindFirstChild("GDOutfitBranding")
	local strokeCount = if branding then #branding:GetChildren() else 0
	local head = rig:FindFirstChild("Head")
	local headCol = if head and head:IsA("BasePart") then head.Color else Color3.new(0, 0, 0)
	local ut = rig:FindFirstChild("UpperTorso")
	local utCol = if ut and ut:IsA("BasePart") then ut.Color else Color3.new(0, 0, 0)
	local ul = rig:FindFirstChild("LeftUpperLeg")
	local ulCol = if ul and ul:IsA("BasePart") then ul.Color else Color3.new(0, 0, 0)
	local ll = rig:FindFirstChild("LeftLowerLeg")
	local llCol = if ll and ll:IsA("BasePart") then ll.Color else Color3.new(0, 0, 0)

	print(string.format(
		"[Chunk 05] %s | Outfit=%s | LegacyBlocks=%s | EmptyShirt=%s | GDBrandStrokes=%d | HeadRGB=(%d,%d,%d) | TeeRGB=(%d,%d,%d) | ShortsRGB=(%d,%d,%d) | CalfRGB=(%d,%d,%d)",
		label,
		tostring(rig:GetAttribute("EquippedOutfit")),
		tostring(hasLegacyBlocks),
		tostring(hasEmptyShirt),
		strokeCount,
		math.round(headCol.R * 255), math.round(headCol.G * 255), math.round(headCol.B * 255),
		math.round(utCol.R * 255), math.round(utCol.G * 255), math.round(utCol.B * 255),
		math.round(ulCol.R * 255), math.round(ulCol.G * 255), math.round(ulCol.B * 255),
		math.round(llCol.R * 255), math.round(llCol.G * 255), math.round(llCol.B * 255)
	))
end

auditRig(StarterPlayer:FindFirstChild("StarterCharacter"), "StarterPlayer.StarterCharacter")
auditRig(workspace:FindFirstChild("football player rig 2"), 'Workspace["football player rig 2"]')

local hairCount = if hairsFolder then #hairsFolder:GetChildren() else 0
local outfitCount = if outfitsFolder then #outfitsFolder:GetChildren() else 0
print(string.format("[Chunk 05] Catalog ready: %d sculpted hairs, %d GD-branded outfits.", hairCount, outfitCount))

-- Chunk 01: Install Upgraded SkinToneUtil + Strip Blocky Parts & Grey Texture Overrides
-- Run in Roblox Studio Edit mode via run_code (self-contained, idempotent, < 8 KB)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local function ensureFolder(parent: Instance, name: string): Folder
	local existing = parent:FindFirstChild(name)
	if existing and existing:IsA("Folder") then
		return existing
	end
	if existing then
		existing:Destroy()
	end
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = parent
	return f
end

local root = ensureFolder(ReplicatedStorage, "GridironCosmetics")
ensureFolder(root, "Hairs")
ensureFolder(root, "Outfits")

local skinUtilSource = [[
local SkinToneUtil = {}

SkinToneUtil.DEFAULT_SKIN = Color3.fromRGB(198, 146, 110)

local FACE_PART_PATTERNS = { "ear", "nose", "nostril", "snout", "neck" }

local ALL_SKIN_PARTS = {
	Head = true,
	LeftUpperArm = true,
	LeftLowerArm = true,
	LeftHand = true,
	RightUpperArm = true,
	RightLowerArm = true,
	RightHand = true,
	LeftLowerLeg = true,
	RightLowerLeg = true,
}

local function isFacePart(inst: Instance): boolean
	local lower = string.lower(inst.Name)
	for _, pat in ipairs(FACE_PART_PATTERNS) do
		if string.find(lower, pat, 1, true) then
			return true
		end
	end
	local parent = inst.Parent
	if parent and parent ~= workspace then
		local pLower = string.lower(parent.Name)
		for _, pat in ipairs(FACE_PART_PATTERNS) do
			if string.find(pLower, pat, 1, true) then
				return true
			end
		end
	end
	return false
end

local function isGreyDefault(c: Color3): boolean
	local r, g, b = c.R * 255, c.G * 255, c.B * 255
	local spread = math.max(r, g, b) - math.min(r, g, b)
	return spread < 12 and r > 120 and r < 200
end

function SkinToneUtil.GetSkinTone(rig: Instance): Color3
	local attr = rig:GetAttribute("SkinTone")
	if typeof(attr) == "Color3" and not isGreyDefault(attr) then
		return attr
	end
	local head = rig:FindFirstChild("Head")
	if head and head:IsA("BasePart") and not isGreyDefault(head.Color) then
		return head.Color
	end
	local bc = rig:FindFirstChildOfClass("BodyColors")
	if bc and not isGreyDefault(bc.HeadColor3) then
		return bc.HeadColor3
	end
	return SkinToneUtil.DEFAULT_SKIN
end

function SkinToneUtil.EnsureHairAttachment(rig: Instance): Attachment?
	local head = rig:FindFirstChild("Head")
	if not (head and head:IsA("BasePart")) then
		return nil
	end
	local att = head:FindFirstChild("HairAttachment")
	if att and att:IsA("Attachment") then
		return att
	end
	local newAtt = Instance.new("Attachment")
	newAtt.Name = "HairAttachment"
	newAtt.Position = Vector3.new(0, head.Size.Y * 0.5, 0)
	newAtt.Parent = head
	return newAtt
end

function SkinToneUtil.EnsureBodyColors(rig: Instance, skinColor: Color3)
	local bc = rig:FindFirstChildOfClass("BodyColors")
	if not bc then
		bc = Instance.new("BodyColors")
		bc.Name = "Body Colors"
		bc.Parent = rig
	end
	bc.HeadColor3 = skinColor
	bc.LeftArmColor3 = skinColor
	bc.RightArmColor3 = skinColor
	bc.TorsoColor3 = skinColor
	bc.LeftLegColor3 = skinColor
	bc.RightLegColor3 = skinColor
end

function SkinToneUtil.StripStaleBodyTexture(part: BasePart, keepFaceDecal: boolean)
	if part:IsA("MeshPart") and part.TextureID ~= "" then
		if part:GetAttribute("_OrigTextureID") == nil then
			part:SetAttribute("_OrigTextureID", part.TextureID)
		end
		part.TextureID = ""
	end
	for _, child in ipairs(part:GetChildren()) do
		if child:IsA("SurfaceAppearance") or child:IsA("Texture") then
			child:Destroy()
		elseif child:IsA("Decal") and not keepFaceDecal then
			child:Destroy()
		end
	end
end

function SkinToneUtil.SyncFaceParts(rig: Instance, overrideColor: Color3?): number
	local skinColor = overrideColor or SkinToneUtil.GetSkinTone(rig)
	rig:SetAttribute("SkinTone", skinColor)
	SkinToneUtil.EnsureBodyColors(rig, skinColor)

	local head = rig:FindFirstChild("Head")
	if head and head:IsA("BasePart") then
		SkinToneUtil.StripStaleBodyTexture(head, true)
		head.Color = skinColor
		head.Material = Enum.Material.SmoothPlastic
	end

	local fixed = 0
	for _, desc in ipairs(rig:GetDescendants()) do
		if desc:IsA("BasePart") and desc ~= head and isFacePart(desc) then
			SkinToneUtil.StripStaleBodyTexture(desc, false)
			desc.Color = skinColor
			desc.Material = Enum.Material.SmoothPlastic
			desc:SetAttribute("GridironSkinSynced", true)
			fixed += 1
		end
	end

	SkinToneUtil.EnsureHairAttachment(rig)
	return fixed
end

function SkinToneUtil.SetSkinTone(rig: Instance, skinColor: Color3, includeLimbs: boolean?): number
	SkinToneUtil.EnsureBodyColors(rig, skinColor)
	if includeLimbs ~= false then
		for _, child in ipairs(rig:GetChildren()) do
			if child:IsA("BasePart") and ALL_SKIN_PARTS[child.Name] then
				if child:GetAttribute("GDGarmentCovered") ~= true then
					SkinToneUtil.StripStaleBodyTexture(child, child.Name == "Head")
					child.Color = skinColor
					child.Material = Enum.Material.SmoothPlastic
				end
			end
		end
	end
	return SkinToneUtil.SyncFaceParts(rig, skinColor)
end

return SkinToneUtil
]]

local oldUtil = root:FindFirstChild("SkinToneUtil")
if oldUtil then
	oldUtil:Destroy()
end
local skinMod = Instance.new("ModuleScript")
skinMod.Name = "SkinToneUtil"
skinMod.Source = skinUtilSource
skinMod.Parent = root

local R15_BODY = {
	Head = true, UpperTorso = true, LowerTorso = true, HumanoidRootPart = true,
	LeftUpperArm = true, LeftLowerArm = true, LeftHand = true,
	RightUpperArm = true, RightLowerArm = true, RightHand = true,
	LeftUpperLeg = true, LeftLowerLeg = true, LeftFoot = true,
	RightUpperLeg = true, RightLowerLeg = true, RightFoot = true,
}

local function cleanRig(rig: Instance?, label: string)
	if not rig then
		print("[Chunk 01] Skipped (not found): " .. label)
		return
	end
	local removed = 0
	for _, name in ipairs({ "GridironOutfitDetails", "GDOutfitBranding", "GridironStarterShirt", "GridironStarterPants" }) do
		local c = rig:FindFirstChild(name)
		if c then
			c:Destroy()
			removed += 1
		end
	end
	for _, child in ipairs(rig:GetChildren()) do
		if child:IsA("Shirt") and child.ShirtTemplate == "" then
			child:Destroy()
			removed += 1
		elseif child:IsA("Pants") and child.PantsTemplate == "" then
			child:Destroy()
			removed += 1
		elseif child:IsA("BasePart") and not R15_BODY[child.Name] then
			local ln = string.lower(child.Name)
			if string.find(ln, "pedestal", 1, true) or string.find(ln, "cleat", 1, true) or string.find(ln, "plate", 1, true) then
				child:Destroy()
				removed += 1
			end
		end
	end
	local skinColor = Color3.fromRGB(198, 146, 110)
	rig:SetAttribute("SkinTone", skinColor)
	local bc = rig:FindFirstChildOfClass("BodyColors")
	if not bc then
		bc = Instance.new("BodyColors")
		bc.Name = "Body Colors"
		bc.Parent = rig
	end
	bc.HeadColor3, bc.LeftArmColor3, bc.RightArmColor3 = skinColor, skinColor, skinColor
	bc.TorsoColor3, bc.LeftLegColor3, bc.RightLegColor3 = skinColor, skinColor, skinColor

	for _, desc in ipairs(rig:GetDescendants()) do
		if desc:IsA("BasePart") and desc.Name ~= "HumanoidRootPart" then
			desc:SetAttribute("GDGarmentCovered", nil)
			if desc:IsA("MeshPart") and desc.TextureID ~= "" then
				if desc:GetAttribute("_OrigTextureID") == nil then
					desc:SetAttribute("_OrigTextureID", desc.TextureID)
				end
				desc.TextureID = ""
			end
			for _, sub in ipairs(desc:GetChildren()) do
				if sub:IsA("SurfaceAppearance") or sub:IsA("Texture") or (sub:IsA("SurfaceGui") and string.find(sub.Name, "Gridiron", 1, true)) then
					sub:Destroy()
					removed += 1
				end
			end
			desc.Color = skinColor
			desc.Material = Enum.Material.SmoothPlastic
		end
	end
	print(string.format("[Chunk 01] Cleaned %s (removed %d blocky/stale items, restored natural skin tone)", label, removed))
end

cleanRig(workspace:FindFirstChild("football player rig 2"), 'Workspace["football player rig 2"]')
cleanRig(StarterPlayer:FindFirstChild("StarterCharacter"), "StarterPlayer.StarterCharacter")
print("[Chunk 01] Done.")

-- Chunk 01: Setup GridironCosmetics + SkinToneUtil + Fix Rig 2 Ear/Nose Colors
-- Run in Roblox Studio Edit mode via run_code (self-contained, idempotent, < 8KB)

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

local FACE_PART_PATTERNS = {
	"ear",
	"nose",
	"nostril",
	"snout",
}

local LIMB_NAMES = {
	Head = true,
	LeftUpperArm = true,
	LeftLowerArm = true,
	LeftHand = true,
	RightUpperArm = true,
	RightLowerArm = true,
	RightHand = true,
	Neck = true,
}

local function matchesFacePart(inst: Instance): boolean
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

function SkinToneUtil.GetSkinTone(rig: Instance): Color3
	local attr = rig:GetAttribute("SkinTone")
	if typeof(attr) == "Color3" then
		return attr
	end
	local head = rig:FindFirstChild("Head")
	if head and head:IsA("BasePart") then
		return head.Color
	end
	local bodyColors = rig:FindFirstChildOfClass("BodyColors")
	if bodyColors then
		return bodyColors.HeadColor3
	end
	return Color3.fromRGB(198, 148, 114)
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

function SkinToneUtil.SyncFaceParts(rig: Instance, overrideColor: Color3?): number
	local skinColor = overrideColor or SkinToneUtil.GetSkinTone(rig)
	local head = rig:FindFirstChild("Head")
	local targetMaterial = Enum.Material.SmoothPlastic
	if head and head:IsA("BasePart") then
		targetMaterial = head.Material
		if overrideColor then
			head.Color = skinColor
		end
	end

	rig:SetAttribute("SkinTone", skinColor)

	local bodyColors = rig:FindFirstChildOfClass("BodyColors")
	if bodyColors and overrideColor then
		bodyColors.HeadColor3 = skinColor
	end

	local fixedCount = 0
	for _, desc in ipairs(rig:GetDescendants()) do
		if desc:IsA("BasePart") and desc ~= head and matchesFacePart(desc) then
			desc.Color = skinColor
			desc.Material = targetMaterial
			if desc:IsA("MeshPart") then
				if desc.TextureID ~= "" then
					if desc:GetAttribute("_OrigTextureID") == nil then
						desc:SetAttribute("_OrigTextureID", desc.TextureID)
					end
					desc.TextureID = ""
				end
			end
			for _, child in ipairs(desc:GetChildren()) do
				if child:IsA("SurfaceAppearance") or child:IsA("Texture") or child:IsA("Decal") then
					child:Destroy()
				elseif child:IsA("SpecialMesh") then
					child.TextureId = ""
					child.VertexColor = Vector3.new(1, 1, 1)
				end
			end
			desc:SetAttribute("GridironSkinSynced", true)
			fixedCount += 1
		end
	end

	SkinToneUtil.EnsureHairAttachment(rig)
	return fixedCount
end

function SkinToneUtil.SetSkinTone(rig: Instance, skinColor: Color3, includeLimbs: boolean?): number
	local bodyColors = rig:FindFirstChildOfClass("BodyColors")
	if bodyColors then
		bodyColors.HeadColor3 = skinColor
		if includeLimbs then
			bodyColors.LeftArmColor3 = skinColor
			bodyColors.RightArmColor3 = skinColor
		end
	end
	if includeLimbs then
		for _, child in ipairs(rig:GetChildren()) do
			if child:IsA("BasePart") and LIMB_NAMES[child.Name] then
				child.Color = skinColor
			end
		end
	end
	return SkinToneUtil.SyncFaceParts(rig, skinColor)
end

return SkinToneUtil
]]

local existingUtil = root:FindFirstChild("SkinToneUtil")
if existingUtil then
	existingUtil:Destroy()
end
local skinUtil = Instance.new("ModuleScript")
skinUtil.Name = "SkinToneUtil"
skinUtil.Source = skinUtilSource
skinUtil.Parent = root

-- Run inline fix right now on Workspace["football player rig 2"] and StarterPlayer.StarterCharacter
local function fixRig(rig: Instance?, label: string)
	if not rig then
		print("[Chunk 01] Skipped (not found): " .. label)
		return
	end
	local head = rig:FindFirstChild("Head")
	local skinColor = Color3.fromRGB(198, 148, 114)
	local targetMat = Enum.Material.SmoothPlastic
	if head and head:IsA("BasePart") then
		skinColor = head.Color
		targetMat = head.Material
	else
		local bc = rig:FindFirstChildOfClass("BodyColors")
		if bc then
			skinColor = bc.HeadColor3
		end
	end
	rig:SetAttribute("SkinTone", skinColor)

	local fixed = 0
	for _, desc in ipairs(rig:GetDescendants()) do
		if desc:IsA("BasePart") and desc ~= head then
			local n = string.lower(desc.Name)
			local pn = desc.Parent and string.lower(desc.Parent.Name) or ""
			local isFacePart = string.find(n, "ear", 1, true)
				or string.find(n, "nose", 1, true)
				or string.find(n, "nostril", 1, true)
				or string.find(pn, "ear", 1, true)
				or string.find(pn, "nose", 1, true)
			if isFacePart then
				desc.Color = skinColor
				desc.Material = targetMat
				if desc:IsA("MeshPart") and desc.TextureID ~= "" then
					if desc:GetAttribute("_OrigTextureID") == nil then
						desc:SetAttribute("_OrigTextureID", desc.TextureID)
					end
					desc.TextureID = ""
				end
				for _, child in ipairs(desc:GetChildren()) do
					if child:IsA("SurfaceAppearance") or child:IsA("Texture") or child:IsA("Decal") then
						child:Destroy()
					elseif child:IsA("SpecialMesh") then
						child.TextureId = ""
						child.VertexColor = Vector3.new(1, 1, 1)
					end
				end
				desc:SetAttribute("GridironSkinSynced", true)
				fixed += 1
			end
		end
	end

	if head and head:IsA("BasePart") and not head:FindFirstChild("HairAttachment") then
		local att = Instance.new("Attachment")
		att.Name = "HairAttachment"
		att.Position = Vector3.new(0, head.Size.Y * 0.5, 0)
		att.Parent = head
	end
	print(string.format("[Chunk 01] Fixed %d ear/nose part(s) on %s (SkinTone=%s)", fixed, label, tostring(skinColor)))
end

fixRig(workspace:FindFirstChild("football player rig 2"), 'Workspace["football player rig 2"]')
fixRig(StarterPlayer:FindFirstChild("StarterCharacter"), "StarterPlayer.StarterCharacter")
print("[Chunk 01] Done: SkinToneUtil installed & rig 2 ear/nose colors fixed.")

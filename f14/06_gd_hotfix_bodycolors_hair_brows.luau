-- Chunk 06 (Hotfix): Destroy BodyColors Override, Restore Dark EyeBrows, Equip Default Hair, Re-Apply GDStarterWhite
-- Run in Roblox Studio Edit mode via run_code (self-contained, idempotent, < 8 KB)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local root = ReplicatedStorage:WaitForChild("GridironCosmetics")
local outfitsFolder = root:WaitForChild("Outfits")
local hairsFolder = root:WaitForChild("Hairs")

-- 1. Patch SkinToneUtil so BodyColors is always removed and EyeBrows stay dark
local skinMod = root:FindFirstChild("SkinToneUtil")
if skinMod and skinMod:IsA("ModuleScript") then
	skinMod.Source = [[
local SkinToneUtil = {}
SkinToneUtil.DEFAULT_SKIN = Color3.fromRGB(198, 146, 110)
SkinToneUtil.BROW_COLOR = Color3.fromRGB(28, 22, 20)

local FACE_PATTERNS = { "ear", "nose", "nostril", "snout", "neck" }
local ALL_SKIN_PARTS = {
	Head = true, LeftUpperArm = true, LeftLowerArm = true, LeftHand = true,
	RightUpperArm = true, RightLowerArm = true, RightHand = true,
	LeftLowerLeg = true, RightLowerLeg = true,
}

local function hasPat(s: string, list: { string }): boolean
	local l = string.lower(s)
	for _, p in ipairs(list) do
		if string.find(l, p, 1, true) then
			return true
		end
	end
	return false
end

local function isGreyDefault(c: Color3): boolean
	local r, g, b = c.R * 255, c.G * 255, c.B * 255
	return (math.max(r, g, b) - math.min(r, g, b)) < 12 and r > 120 and r < 200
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
	local a = Instance.new("Attachment")
	a.Name = "HairAttachment"
	a.Position = Vector3.new(0, head.Size.Y * 0.5, 0)
	a.Parent = head
	return a
end

function SkinToneUtil.EnsureBodyColors(rig: Instance, _skinColor: Color3)
	for _, c in ipairs(rig:GetChildren()) do
		if c:IsA("BodyColors") then
			c:Destroy()
		end
	end
end

function SkinToneUtil.StripStaleBodyTexture(part: BasePart, keepFaceDecal: boolean)
	if part:IsA("MeshPart") and part.TextureID ~= "" then
		if part:GetAttribute("_OrigTextureID") == nil then
			part:SetAttribute("_OrigTextureID", part.TextureID)
		end
		part.TextureID = ""
	end
	for _, c in ipairs(part:GetChildren()) do
		if c:IsA("SurfaceAppearance") or c:IsA("Texture") then
			c:Destroy()
		elseif c:IsA("Decal") and not keepFaceDecal then
			c:Destroy()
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
	for _, d in ipairs(rig:GetDescendants()) do
		if d:IsA("BasePart") and d ~= head then
			local ln = string.lower(d.Name)
			if string.find(ln, "brow", 1, true) then
				d.Color = SkinToneUtil.BROW_COLOR
				d.Material = Enum.Material.SmoothPlastic
			elseif hasPat(d.Name, FACE_PATTERNS) or (d.Parent and hasPat(d.Parent.Name, FACE_PATTERNS)) then
				SkinToneUtil.StripStaleBodyTexture(d, false)
				d.Color = skinColor
				d.Material = Enum.Material.SmoothPlastic
				d:SetAttribute("GridironSkinSynced", true)
				fixed += 1
			end
		end
	end
	SkinToneUtil.EnsureHairAttachment(rig)
	return fixed
end

function SkinToneUtil.SetSkinTone(rig: Instance, skinColor: Color3, includeLimbs: boolean?): number
	SkinToneUtil.EnsureBodyColors(rig, skinColor)
	if includeLimbs ~= false then
		for _, c in ipairs(rig:GetChildren()) do
			if c:IsA("BasePart") and ALL_SKIN_PARTS[c.Name] and c:GetAttribute("GDGarmentCovered") ~= true then
				SkinToneUtil.StripStaleBodyTexture(c, c.Name == "Head")
				c.Color = skinColor
				c.Material = Enum.Material.SmoothPlastic
			end
		end
	end
	return SkinToneUtil.SyncFaceParts(rig, skinColor)
end

return SkinToneUtil
]]
end

-- 2. Make GD chest monogram slightly bolder & crisp dark navy/charcoal (no backing rectangle)
local detailsMod = root:FindFirstChild("OutfitDetails")
if detailsMod and detailsMod:IsA("ModuleScript") then
	local s = detailsMod.Source
	s = string.gsub(s, "math%.clamp%(sx / 1%.9, 0%.72, 1%.15%)", "math.clamp(sx / 1.6, 0.88, 1.32)")
	s = string.gsub(s, "math%.clamp%(sx / 1%.65, 0%.85, 1%.3%)", "math.clamp(sx / 1.6, 0.88, 1.32)")
	detailsMod.Source = s
end

local starterSet = outfitsFolder:FindFirstChild("GDStarterWhite")
assert(starterSet, "[Chunk 06] GDStarterWhite missing; run Chunk 04 first.")
starterSet:SetAttribute("LogoColor", Color3.fromRGB(14, 22, 38))

local function freshRequire(mod: Instance?)
	if not (mod and mod:IsA("ModuleScript")) then
		return nil
	end
	local tmp = mod:Clone()
	local ok, res = pcall(require, tmp)
	tmp:Destroy()
	return if ok then res else nil
end

local OutfitUtil = freshRequire(root:FindFirstChild("OutfitUtil"))
local HairEquipUtil = freshRequire(root:FindFirstChild("HairEquipUtil"))
assert(OutfitUtil, "[Chunk 06] Could not require OutfitUtil.")

local defaultHairName = if hairsFolder:FindFirstChild("DreadsFreeformLocs") then "DreadsFreeformLocs"
	elseif hairsFolder:FindFirstChild("TaperWaves") then "TaperWaves"
	else (hairsFolder:GetChildren()[1] and hairsFolder:GetChildren()[1].Name or "")

local function fixAndVerify(rig: Instance?, label: string)
	if not rig then
		print("[Chunk 06] Skipped (not found): " .. label)
		return
	end
	for _, c in ipairs(rig:GetChildren()) do
		if c:IsA("BodyColors") then
			c:Destroy()
		end
	end
	OutfitUtil.ApplyOutfit(rig, starterSet)

	-- Ensure EyeBrows are dark hair color
	local browRgb = "none"
	for _, d in ipairs(rig:GetDescendants()) do
		if d:IsA("BasePart") and string.find(string.lower(d.Name), "brow", 1, true) then
			d.Color = Color3.fromRGB(28, 22, 20)
			d.Material = Enum.Material.SmoothPlastic
			browRgb = "(28,22,20)"
		end
	end

	-- Equip default sculpted hair if none equipped
	local equippedHair = "none"
	if HairEquipUtil and defaultHairName ~= "" then
		if HairEquipUtil.EquipHair(rig, defaultHairName, Color3.fromRGB(24, 20, 18)) then
			equippedHair = defaultHairName
			rig:SetAttribute("EquippedHair", defaultHairName)
		end
	end

	local ut = rig:FindFirstChild("UpperTorso") :: BasePart?
	local ul = rig:FindFirstChild("LeftUpperLeg") :: BasePart?
	local ll = rig:FindFirstChild("LeftLowerLeg") :: BasePart?
	local hd = rig:FindFirstChild("Head") :: BasePart?
	local function rgb(p: BasePart?)
		if not p then return "nil" end
		return string.format("(%d,%d,%d)", math.round(p.Color.R * 255), math.round(p.Color.G * 255), math.round(p.Color.B * 255))
	end
	print(string.format(
		"[Chunk 06] %s | BodyColors=%s | Hair=%s | Brows=%s | Head=%s | Tee=%s | Shorts=%s | Calf=%s",
		label, tostring(rig:FindFirstChildOfClass("BodyColors") ~= nil), equippedHair, browRgb,
		rgb(hd), rgb(ut), rgb(ul), rgb(ll)
	))
end

fixAndVerify(StarterPlayer:FindFirstChild("StarterCharacter"), "StarterPlayer.StarterCharacter")
fixAndVerify(workspace:FindFirstChild("football player rig 2"), 'Workspace["football player rig 2"]')
print("[Chunk 06] Hotfix complete.")

-- Chunk 06: Build Free R15 Hair Accessories Part 2 (High Top Fade, Taper Waves, Curly Fro, Slick Back, Buzz Cut)
-- Run in Roblox Studio Edit mode via run_code (self-contained, idempotent, < 8KB)

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local root = ReplicatedStorage:FindFirstChild("GridironCosmetics")
if not root then
	root = Instance.new("Folder")
	root.Name = "GridironCosmetics"
	root.Parent = ReplicatedStorage
end
local hairs = root:FindFirstChild("Hairs")
if not hairs then
	hairs = Instance.new("Folder")
	hairs.Name = "Hairs"
	hairs.Parent = root
end

local BASE_DARK = Color3.fromRGB(24, 20, 18)
local ALT_DARK = Color3.fromRGB(38, 32, 28)
local FADE_MID = Color3.fromRGB(58, 48, 42)

local function addStrandTex(part: BasePart, tint: Color3)
	local t = Instance.new("Texture")
	t.Name = "GridironHairTex"
	t.Face = Enum.NormalId.Top
	t.Texture = "rbxasset://textures/SurfacesDefault.png"
	t.Color3 = tint
	t.StudsPerTileU = 0.55
	t.StudsPerTileV = 0.55
	t.Transparency = 0.84
	t.Parent = part
end

local function makeAccessory(id: string, displayName: string, tags: string, capSize: Vector3, attY: number, capShape: Enum.PartType?): (Accessory, Part)
	local old = hairs:FindFirstChild(id)
	if old then
		old:Destroy()
	end
	local acc = Instance.new("Accessory")
	acc.Name = id
	acc.AccessoryType = Enum.AccessoryType.Hair
	acc:SetAttribute("CosmeticId", id)
	acc:SetAttribute("DisplayName", displayName)
	acc:SetAttribute("Category", "Hair")
	acc:SetAttribute("Price", 0)
	acc:SetAttribute("IsFree", true)
	acc:SetAttribute("CreatorAssetId", 0)
	acc:SetAttribute("HairColor", BASE_DARK)
	acc:SetAttribute("Tags", tags)

	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Size = capSize
	handle.Color = BASE_DARK
	handle.Material = Enum.Material.Fabric
	handle.Shape = capShape or Enum.PartType.Ball
	handle.CanCollide = false
	handle.CanQuery = false
	handle.CanTouch = false
	handle.Massless = true
	handle.Anchored = false
	handle.CFrame = CFrame.new(0, 0, 0)
	handle.Parent = acc
	addStrandTex(handle, ALT_DARK)

	local att = Instance.new("Attachment")
	att.Name = "HairAttachment"
	att.Position = Vector3.new(0, attY, 0)
	att.Parent = handle

	acc.Parent = hairs
	return acc, handle
end

local function addPiece(acc: Accessory, handle: Part, name: string, size: Vector3, cf: CFrame, color: Color3, shape: Enum.PartType?): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.Color = color
	p.Material = Enum.Material.Fabric
	if shape then
		p.Shape = shape
	end
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Massless = true
	p.Anchored = false
	p.CFrame = handle.CFrame * cf
	p.Parent = acc

	local w = Instance.new("WeldConstraint")
	w.Part0 = handle
	w.Part1 = p
	w.Parent = p
	return p
end

-- 6. High Top Fade
do
	local acc, h = makeAccessory("HighTopFade", "High Top Fade", "fade,hightop,sponge,athletic", Vector3.new(1.18, 0.34, 1.18), -0.14, Enum.PartType.Block)
	addPiece(acc, h, "FadeLower", Vector3.new(1.22, 0.16, 1.22), CFrame.new(0, -0.18, 0.02), FADE_MID, Enum.PartType.Block)
	addPiece(acc, h, "HighTopCrown", Vector3.new(1.08, 0.56, 1.12), CFrame.new(0, 0.32, 0), BASE_DARK, Enum.PartType.Block)
	for i = 1, 14 do
		local gx = ((i - 1) % 4 - 1.5) * 0.26
		local gz = (math.floor((i - 1) / 4) - 1.5) * 0.26
		local col = if i % 2 == 0 then ALT_DARK else BASE_DARK
		addPiece(acc, h, "SpongeCurl_" .. i, Vector3.new(0.24, 0.2, 0.24), CFrame.new(gx, 0.62 + (i % 2) * 0.04, gz), col, Enum.PartType.Ball)
	end
end

-- 7. Taper Waves
do
	local acc, h = makeAccessory("TaperWaves", "Taper Waves", "waves,taper,360,clean", Vector3.new(1.24, 0.46, 1.24), -0.18, Enum.PartType.Ball)
	for i = 1, 6 do
		local r = 0.22 + i * 0.14
		local y = 0.24 - i * 0.032
		local col = if i % 2 == 0 then ALT_DARK else BASE_DARK
		addPiece(acc, h, "WaveArc_" .. i, Vector3.new(r, 0.055, r), CFrame.new(0, y, 0.02), col, Enum.PartType.Ball)
	end
	addPiece(acc, h, "LineupFront", Vector3.new(1.06, 0.12, 0.12), CFrame.new(0, -0.02, -0.58), BASE_DARK, Enum.PartType.Block)
	addPiece(acc, h, "TaperSideL", Vector3.new(0.08, 0.24, 0.62), CFrame.new(-0.6, -0.14, 0.06), FADE_MID, Enum.PartType.Block)
	addPiece(acc, h, "TaperSideR", Vector3.new(0.08, 0.24, 0.62), CFrame.new(0.6, -0.14, 0.06), FADE_MID, Enum.PartType.Block)
end

-- 8. Curly Fro
do
	local acc, h = makeAccessory("CurlyFro", "Curly Fro", "fro,curly,afro,athletic", Vector3.new(1.36, 0.72, 1.36), -0.22, Enum.PartType.Ball)
	for i = 1, 22 do
		local layer = if i <= 8 then 1 elseif i <= 16 then 2 else 3
		local idx = if layer == 1 then i elseif layer == 2 then (i - 8) else (i - 16)
		local count = if layer == 1 then 8 elseif layer == 2 then 8 else 6
		local ang = (idx / count) * math.pi * 2 + layer * 0.5
		local rad = if layer == 1 then 0.58 elseif layer == 2 then 0.44 else 0.22
		local y = if layer == 1 then 0.08 elseif layer == 2 then 0.36 else 0.56
		local sz = 0.38 + (i % 3) * 0.06
		local col = if i % 3 == 0 then ALT_DARK else BASE_DARK
		addPiece(acc, h, "FroCurl_" .. i, Vector3.new(sz, sz, sz), CFrame.new(math.cos(ang) * rad, y, math.sin(ang) * rad), col, Enum.PartType.Ball)
	end
end

-- 9. Slick Back
do
	local acc, h = makeAccessory("SlickBack", "Slick Back", "slickback,flow,athletic", Vector3.new(1.22, 0.48, 1.28), -0.16, Enum.PartType.Ball)
	for i = -3, 3 do
		local x = i * 0.16
		local col = if i % 2 == 0 then BASE_DARK else ALT_DARK
		addPiece(acc, h, "SweepTop_" .. (i + 4), Vector3.new(0.18, 0.2, 0.96), CFrame.new(x, 0.22 - math.abs(i) * 0.025, 0.04) * CFrame.Angles(math.rad(-14), 0, 0), col, Enum.PartType.Block)
		addPiece(acc, h, "SweepTail_" .. (i + 4), Vector3.new(0.16, 0.24, 0.46), CFrame.new(x, -0.04 - math.abs(i) * 0.02, 0.56) * CFrame.Angles(math.rad(-48), 0, 0), col, Enum.PartType.Block)
	end
	addPiece(acc, h, "FadeL", Vector3.new(0.08, 0.28, 0.82), CFrame.new(-0.6, -0.1, 0.06), FADE_MID, Enum.PartType.Block)
	addPiece(acc, h, "FadeR", Vector3.new(0.08, 0.28, 0.82), CFrame.new(0.6, -0.1, 0.06), FADE_MID, Enum.PartType.Block)
end

-- 10. Buzz Cut
do
	local acc, h = makeAccessory("BuzzCut", "Buzz Cut", "buzz,short,clean,lineup", Vector3.new(1.23, 0.44, 1.23), -0.18, Enum.PartType.Ball)
	addPiece(acc, h, "BuzzLineup", Vector3.new(1.08, 0.1, 0.1), CFrame.new(0, -0.02, -0.58), BASE_DARK, Enum.PartType.Block)
	addPiece(acc, h, "BuzzTempleL", Vector3.new(0.08, 0.22, 0.24), CFrame.new(-0.58, -0.1, -0.34), FADE_MID, Enum.PartType.Block)
	addPiece(acc, h, "BuzzTempleR", Vector3.new(0.08, 0.22, 0.24), CFrame.new(0.58, -0.1, -0.34), FADE_MID, Enum.PartType.Block)
	addPiece(acc, h, "BuzzBack", Vector3.new(1.04, 0.26, 0.14), CFrame.new(0, -0.14, 0.56), FADE_MID, Enum.PartType.Block)
end

print("[Chunk 06] Done: Built 5 hair accessories (HighTopFade, TaperWaves, CurlyFro, SlickBack, BuzzCut).")

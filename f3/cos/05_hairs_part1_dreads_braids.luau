-- Chunk 05: Build Free R15 Hair Accessories Part 1 (Dreads, Long Dreads, Twists, Box Braids, Cornrows)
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
local ALT_DARK = Color3.fromRGB(36, 30, 26)
local TIP_WARM = Color3.fromRGB(54, 42, 34)
local GOLD_CUFF = Color3.fromRGB(218, 178, 72)

local function addStrandTex(part: BasePart, tint: Color3)
	local t = Instance.new("Texture")
	t.Name = "GridironHairTex"
	t.Face = Enum.NormalId.Top
	t.Texture = "rbxasset://textures/SurfacesDefault.png"
	t.Color3 = tint
	t.StudsPerTileU = 0.6
	t.StudsPerTileV = 0.6
	t.Transparency = 0.85
	t.Parent = part
end

local function makeAccessory(id: string, displayName: string, tags: string, capSize: Vector3, attY: number): (Accessory, Part)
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
	handle.Shape = Enum.PartType.Ball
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

local function addPiece(acc: Accessory, handle: Part, name: string, size: Vector3, cf: CFrame, color: Color3, mat: Enum.Material?, shape: Enum.PartType?): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.Color = color
	p.Material = mat or Enum.Material.Fabric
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

-- 1. Dreads / Freeform Locs
do
	local acc, h = makeAccessory("DreadsFreeformLocs", "Dreads / Freeform Locs", "dreads,locs,freeform,athletic", Vector3.new(1.24, 0.56, 1.24), -0.14)
	for i = 1, 22 do
		local ring = if i <= 8 then 1 elseif i <= 16 then 2 else 3
		local idx = if ring == 1 then i elseif ring == 2 then (i - 8) else (i - 16)
		local count = if ring == 1 then 8 elseif ring == 2 then 8 else 6
		local ang = (idx / count) * math.pi * 2 + ring * 0.42
		local rad = if ring == 1 then 0.2 else (if ring == 2 then 0.44 else 0.58)
		local len = if ring == 1 then 0.62 else (if ring == 2 then 0.78 else 0.92)
		local thick = 0.14 + ((i % 3) * 0.015)
		local col = if i % 4 == 0 then TIP_WARM elseif i % 2 == 0 then ALT_DARK else BASE_DARK
		local tilt = if ring == 1 then 24 else (if ring == 2 then 52 else 74)
		local x, z = math.cos(ang) * rad, math.sin(ang) * rad
		local y = if ring == 1 then 0.34 else (if ring == 2 then 0.16 else -0.08)
		local cf = CFrame.new(x, y, z) * CFrame.Angles(0, -ang, 0) * CFrame.Angles(0, 0, math.rad(-tilt)) * CFrame.Angles(0, 0, math.rad(90))
		addPiece(acc, h, "Loc_" .. i, Vector3.new(len, thick, thick), cf, col, Enum.Material.Fabric, Enum.PartType.Cylinder)
		if i % 7 == 0 then
			addPiece(acc, h, "Cuff_" .. i, Vector3.new(0.08, thick + 0.03, thick + 0.03), cf * CFrame.new(len * 0.25, 0, 0), GOLD_CUFF, Enum.Material.Metal, Enum.PartType.Cylinder)
		end
	end
end

-- 2. Long Dreads
do
	local acc, h = makeAccessory("LongDreads", "Long Dreads", "dreads,long,locs,athletic", Vector3.new(1.26, 0.58, 1.26), -0.14)
	for i = 1, 20 do
		local ang = math.rad(-35 + ((i - 1) / 19) * 250) -- drapes sides & back, keeps face clear
		local col = if i % 5 == 0 then TIP_WARM elseif i % 2 == 0 then ALT_DARK else BASE_DARK
		local rad = 0.56
		local x, z = math.cos(ang) * rad, math.sin(ang) * rad
		local upperCF = CFrame.new(x * 0.82, 0.04, z * 0.82) * CFrame.Angles(0, -ang, 0) * CFrame.Angles(0, 0, math.rad(-68)) * CFrame.Angles(0, 0, math.rad(90))
		addPiece(acc, h, "LongLocTop_" .. i, Vector3.new(0.68, 0.15, 0.15), upperCF, col, Enum.Material.Fabric, Enum.PartType.Cylinder)
		local lowerCF = CFrame.new(x * 1.12, -0.68 - (i % 3) * 0.08, z * 1.12) * CFrame.Angles(0, -ang, math.rad(90))
		addPiece(acc, h, "LongLocDrop_" .. i, Vector3.new(1.18, 0.14, 0.14), lowerCF, col, Enum.Material.Fabric, Enum.PartType.Cylinder)
		if i % 6 == 1 then
			addPiece(acc, h, "Band_" .. i, Vector3.new(0.09, 0.17, 0.17), lowerCF * CFrame.new(0.32, 0, 0), GOLD_CUFF, Enum.Material.Metal, Enum.PartType.Cylinder)
		end
	end
end

-- 3. Twists
do
	local acc, h = makeAccessory("AthleticTwists", "Twists", "twists,athletic,short", Vector3.new(1.22, 0.52, 1.22), -0.14)
	for i = 1, 18 do
		local ring = if i <= 7 then 1 else 2
		local idx = if ring == 1 then i else (i - 7)
		local count = if ring == 1 then 7 else 11
		local ang = (idx / count) * math.pi * 2 + ring * 0.3
		local rad = if ring == 1 then 0.24 else 0.48
		local x, z = math.cos(ang) * rad, math.sin(ang) * rad
		local tilt = if ring == 1 then 18 else 46
		local baseCF = CFrame.new(x, if ring == 1 then 0.34 else 0.18, z) * CFrame.Angles(0, -ang, math.rad(-tilt)) * CFrame.Angles(0, 0, math.rad(90))
		addPiece(acc, h, "TwistA_" .. i, Vector3.new(0.54, 0.09, 0.09), baseCF * CFrame.new(0, 0.025, 0), BASE_DARK, Enum.Material.Fabric, Enum.PartType.Cylinder)
		addPiece(acc, h, "TwistB_" .. i, Vector3.new(0.52, 0.09, 0.09), baseCF * CFrame.new(0, -0.025, 0.02), ALT_DARK, Enum.Material.Fabric, Enum.PartType.Cylinder)
	end
end

-- 4. Box Braids
do
	local acc, h = makeAccessory("BoxBraids", "Box Braids", "braids,boxbraids,athletic", Vector3.new(1.24, 0.54, 1.24), -0.14)
	for i = 1, 18 do
		local ang = math.rad(-25 + ((i - 1) / 17) * 230)
		local x, z = math.cos(ang) * 0.58, math.sin(ang) * 0.58
		local cf = CFrame.new(x, -0.36, z) * CFrame.Angles(0, -ang, math.rad(90))
		local col = if i % 2 == 0 then ALT_DARK else BASE_DARK
		addPiece(acc, h, "Braid_" .. i, Vector3.new(0.96, 0.12, 0.12), cf, col, Enum.Material.Fabric, Enum.PartType.Cylinder)
		addPiece(acc, h, "Tip_" .. i, Vector3.new(0.11, 0.11, 0.11), CFrame.new(x, -0.84, z), if i % 3 == 0 then GOLD_CUFF else TIP_WARM, Enum.Material.SmoothPlastic, Enum.PartType.Ball)
	end
end

-- 5. Cornrows
do
	local acc, h = makeAccessory("Cornrows", "Cornrows", "cornrows,braids,clean,athletic", Vector3.new(1.22, 0.52, 1.22), -0.16)
	for row = -3, 3 do
		local xOff = row * 0.16
		local col = if row % 2 == 0 then BASE_DARK else ALT_DARK
		for seg = 1, 5 do
			local t = (seg - 1) / 4 -- 0 front -> 1 back
			local zOff = -0.48 + t * 1.02
			local yOff = 0.24 - math.abs(t - 0.45) * 0.36 - math.abs(row) * 0.03
			local pitch = math.rad(28 - t * 68)
			addPiece(acc, h, string.format("Row_%d_%d", row + 4, seg), Vector3.new(0.11, 0.11, 0.26), CFrame.new(xOff, yOff, zOff) * CFrame.Angles(pitch, 0, 0), col, Enum.Material.Fabric)
		end
	end
end

print("[Chunk 05] Done: Built 5 hair accessories (DreadsFreeformLocs, LongDreads, AthleticTwists, BoxBraids, Cornrows).")

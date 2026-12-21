-- Gridiron Park Upgrade — Chunk 02b: Human-Scale Streetlamps with Banners & Coastal Palm Trees
-- 24 proportioned 16.5-stud streetlamps with illuminated Gridiron banners, 20 curved
-- coastal palm trees in concrete planters, hydrants & harbor shipping containers.

local CollectionService = game:GetService("CollectionService")
local PARK_TAG = "GridironPark"
local SW_Y = 0.68

local function tag(inst)
	CollectionService:AddTag(inst, PARK_TAG)
	return inst
end

local mapFolder = workspace:FindFirstChild("Map")
local parkRoot = mapFolder and mapFolder:FindFirstChild("Park")
assert(parkRoot, "Run Chunk 01 first")
local blvd = parkRoot:FindFirstChild("SunsetBoulevard") or tag(Instance.new("Folder"))
blvd.Name = "SunsetBoulevard"
blvd.Parent = parkRoot

local function makePart(parent, name, size, cf, color, mat, opts)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Anchored = name, size, cf, true
	p.Color, p.Material = color, mat
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	if opts then for k, v in pairs(opts) do p[k] = v end end
	p.Parent = parent
	return tag(p)
end

local function makeBox(parent, name, x0, x1, y0, y1, z0, z1, color, mat, opts)
	return makePart(parent, name, Vector3.new(x1 - x0, y1 - y0, z1 - z0),
		CFrame.new((x0 + x1) * 0.5, (y0 + y1) * 0.5, (z0 + z1) * 0.5), color, mat, opts)
end

-- 1. 24 Human-Scale Streetlamps (16.5 studs tall, slender 0.55-stud poles) + Glowing Banners
local bannerColors = {
	{ Color3.fromRGB(235, 58, 184), "GRIDIRON", "PARK" },
	{ Color3.fromRGB(44, 214, 255), "GD", "SUNSET" },
	{ Color3.fromRGB(255, 192, 48), "GD", "BLVD" },
}

local function buildStreetlamp(idx, x, z, side)
	local m = tag(Instance.new("Model"))
	m.Name = "Streetlamp_" .. (side < 0 and "W" or "E") .. "_" .. idx
	m.Parent = blvd

	local steel = Color3.fromRGB(36, 38, 44)
	makePart(m, "Base", Vector3.new(1.2, 1.3, 1.3), CFrame.new(x, SW_Y + 0.6, z) * CFrame.Angles(0, 0, math.rad(90)), steel, Enum.Material.Metal, { Shape = Enum.PartType.Cylinder })
	makePart(m, "Pole", Vector3.new(16.0, 0.55, 0.55), CFrame.new(x, SW_Y + 8.6, z) * CFrame.Angles(0, 0, math.rad(90)), steel, Enum.Material.Metal, { Shape = Enum.PartType.Cylinder })

	local dir = -side
	makeBox(m, "Arm", math.min(x, x + dir * 5.2), math.max(x, x + dir * 5.2), SW_Y + 16.2, SW_Y + 16.6, z - 0.2, z + 0.2, steel, Enum.Material.Metal)

	local lx = x + dir * 4.8
	local head = makeBox(m, "LampHead", lx - 0.9, lx + 0.9, SW_Y + 15.85, SW_Y + 16.2, z - 0.55, z + 0.55, Color3.fromRGB(255, 224, 170), Enum.Material.Neon, { CastShadow = false })
	local spot = tag(Instance.new("SpotLight"))
	spot.Face, spot.Color, spot.Brightness, spot.Range, spot.Angle, spot.Shadows = Enum.NormalId.Bottom, Color3.fromRGB(255, 206, 138), 3.0, 48, 115, false
	spot.Parent = head

	local bSpec = bannerColors[((idx - 1) % #bannerColors) + 1]
	local bx = x + dir * 1.5
	makeBox(m, "BannerTopBar", math.min(x, bx + dir * 1.1), math.max(x, bx + dir * 1.1), SW_Y + 13.0, SW_Y + 13.2, z - 0.1, z + 0.1, steel, Enum.Material.Metal)
	makeBox(m, "BannerBotBar", math.min(x, bx + dir * 1.1), math.max(x, bx + dir * 1.1), SW_Y + 8.4, SW_Y + 8.6, z - 0.1, z + 0.1, steel, Enum.Material.Metal)
	local banner = makeBox(m, "Banner", bx - 1.0, bx + 1.0, SW_Y + 8.6, SW_Y + 13.0, z - 0.1, z + 0.1, bSpec[1], Enum.Material.Neon, { CastShadow = false })

	for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back }) do
		local sg = tag(Instance.new("SurfaceGui"))
		sg.Face, sg.LightInfluence, sg.Parent = face, 0, banner
		local lbl = tag(Instance.new("TextLabel"))
		lbl.Size, lbl.BackgroundTransparency = UDim2.fromScale(1, 1), 1
		lbl.Font, lbl.TextScaled, lbl.TextColor3, lbl.TextStrokeTransparency = Enum.Font.GothamBlack, true, Color3.fromRGB(255, 255, 255), 0.2
		lbl.Text = bSpec[2] .. "\n" .. bSpec[3]
		lbl.Parent = sg
	end
end

local lampIdx = 0
for lz = 264, 996, 66 do
	lampIdx += 1
	buildStreetlamp(lampIdx, -26.2, lz, -1)
	buildStreetlamp(lampIdx, 26.2, lz, 1)
end

-- 2. 20 Human-Scale Curved Coastal Palm Trees in Raised Planters (~17 studs tall)
local function buildPalm(name, px, pz, leanDir)
	local m = tag(Instance.new("Model"))
	m.Name, m.Parent = name, blvd

	makePart(m, "Planter", Vector3.new(0.85, 5.2, 5.2), CFrame.new(px, SW_Y + 0.42, pz) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(142, 140, 144), Enum.Material.Concrete, { Shape = Enum.PartType.Cylinder })
	makePart(m, "Soil", Vector3.new(0.3, 4.4, 4.4), CFrame.new(px, SW_Y + 0.78, pz) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(58, 44, 34), Enum.Material.Ground, { Shape = Enum.PartType.Cylinder })

	local cx, cy, cz, segH = px, SW_Y + 0.78, pz, 4.0
	for s = 1, 4 do
		local rad = 0.68 - s * 0.08
		local tilt = math.rad(leanDir * (s * 4.2))
		local nx = cx + math.sin(tilt) * segH
		local ny = cy + math.cos(tilt) * segH
		makePart(m, "Trunk_" .. s, Vector3.new(segH + 0.3, rad * 2, rad * 2),
			CFrame.new((cx + nx) * 0.5, (cy + ny) * 0.5, cz) * CFrame.Angles(0, 0, math.rad(90) - tilt),
			Color3.fromRGB(102, 74, 52), Enum.Material.Wood, { Shape = Enum.PartType.Cylinder })
		cx, cy = nx, ny
	end

	local crown = Vector3.new(cx, cy + 0.3, cz)
	for f = 1, 7 do
		local yaw = (f / 7) * math.pi * 2 + leanDir * 0.4
		local fCol = (f % 2 == 0) and Color3.fromRGB(36, 94, 44) or Color3.fromRGB(48, 114, 52)
		makePart(m, "FrondA_" .. f, Vector3.new(1.5, 0.22, 6.4), CFrame.new(crown) * CFrame.Angles(0, yaw, 0) * CFrame.Angles(math.rad(-18), 0, 0) * CFrame.new(0, 0, -3.2), fCol, Enum.Material.Grass, { CanCollide = false })
		makePart(m, "FrondB_" .. f, Vector3.new(1.05, 0.18, 4.8), CFrame.new(crown) * CFrame.Angles(0, yaw, 0) * CFrame.new(0, 0.95, -6.0) * CFrame.Angles(math.rad(28), 0, 0) * CFrame.new(0, 0, -2.3), fCol, Enum.Material.Grass, { CanCollide = false })
	end
end

local palmIdx = 0
for pz = 296, 962, 74 do
	palmIdx += 1
	buildPalm("Palm_W_" .. palmIdx, -36.0, pz, 1)
	buildPalm("Palm_E_" .. palmIdx, 36.0, pz, -1)
end

-- 3. Realistic Harbor Shipping Containers (8.5 studs tall) & Fire Hydrants (2.4 studs tall)
makeBox(blvd, "HarborContainerE", 48, 58, 0, 8.5, 424, 448, Color3.fromRGB(192, 86, 36), Enum.Material.CorrugatedMetal)
makeBox(blvd, "HarborContainerW", -390, -380, 0, 8.5, 1002, 1026, Color3.fromRGB(42, 78, 122), Enum.Material.CorrugatedMetal)
for _, hz in ipairs({ 455, 705, 945 }) do
	makePart(blvd, "HydrantW_" .. hz, Vector3.new(2.4, 0.9, 0.9), CFrame.new(-25.6, SW_Y + 1.2, hz) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(204, 42, 42), Enum.Material.Metal, { Shape = Enum.PartType.Cylinder })
end

print("[GridironPark 02b] Built 24 human-scale banner streetlamps, 20 coastal palms & harbor details.")

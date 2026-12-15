-- Gridiron Park Upgrade — Chunk 04: 3v3 & 4v4 Named Custom-Turf Courts (West Side)
-- Builds TIDAL COURT (3v3 teal/obsidian swirl), CRIMSON YARD (3v3 red),
-- SUNSET PLAZA (4v4 violet/amber swirl), SKYLINE FIELD (4v4 navy/cyan)
-- plus illuminated cross-walkways and perimeter bollard lamps.

local CollectionService = game:GetService("CollectionService")
local ServerStorage = game:GetService("ServerStorage")
local PARK_TAG = "GridironPark"

local function tag(inst)
	CollectionService:AddTag(inst, PARK_TAG)
	return inst
end

local mapFolder = workspace:FindFirstChild("Map")
local parkRoot = mapFolder and mapFolder:FindFirstChild("Park")
assert(parkRoot, "Run Chunk 01 first")

local mod = ServerStorage:FindFirstChild("GridironParkCourtBuilder")
assert(mod, "Run Chunk 03 first to install GridironParkCourtBuilder")
local CourtBuilder = require(mod)

local courtsFolder = parkRoot:FindFirstChild("Courts") or tag(Instance.new("Folder"))
courtsFolder.Name = "Courts"
courtsFolder.Parent = parkRoot

-- 4 West-Side Courts (3v3 & 4v4), CenterX = -220
local westCourts = {
	{
		Id = "Court_3v3_TidalCourt", Name = "TIDAL COURT", Mode = "3v3",
		CenterX = -220, CenterZ = 575,
		TurfA = Color3.fromRGB(14, 48, 56), TurfB = Color3.fromRGB(10, 32, 40),
		EndzoneCol = Color3.fromRGB(12, 86, 92),
		TextCol = Color3.fromRGB(242, 248, 252), StrokeCol = Color3.fromRGB(6, 22, 28),
		AccentCol = Color3.fromRGB(36, 232, 224),
		Swirl = true, SwirlCol = Color3.fromRGB(26, 178, 174),
	},
	{
		Id = "Court_3v3_CrimsonYard", Name = "CRIMSON YARD", Mode = "3v3",
		CenterX = -220, CenterZ = 701,
		TurfA = Color3.fromRGB(132, 24, 28), TurfB = Color3.fromRGB(104, 18, 22),
		EndzoneCol = Color3.fromRGB(82, 14, 18),
		TextCol = Color3.fromRGB(255, 240, 220), StrokeCol = Color3.fromRGB(28, 6, 8),
		AccentCol = Color3.fromRGB(242, 68, 58),
	},
	{
		Id = "Court_4v4_SunsetPlaza", Name = "SUNSET PLAZA", Mode = "4v4",
		CenterX = -220, CenterZ = 827,
		TurfA = Color3.fromRGB(58, 28, 78), TurfB = Color3.fromRGB(44, 20, 62),
		EndzoneCol = Color3.fromRGB(168, 76, 30),
		TextCol = Color3.fromRGB(255, 234, 186), StrokeCol = Color3.fromRGB(24, 10, 30),
		AccentCol = Color3.fromRGB(255, 168, 56),
		Swirl = true, SwirlCol = Color3.fromRGB(218, 106, 44),
	},
	{
		Id = "Court_4v4_SkylineField", Name = "SKYLINE FIELD", Mode = "4v4",
		CenterX = -220, CenterZ = 953,
		TurfA = Color3.fromRGB(20, 32, 64), TurfB = Color3.fromRGB(14, 24, 50),
		EndzoneCol = Color3.fromRGB(16, 56, 98),
		TextCol = Color3.fromRGB(118, 240, 255), StrokeCol = Color3.fromRGB(6, 12, 26),
		AccentCol = Color3.fromRGB(56, 218, 255),
	},
}

for _, spec in ipairs(westCourts) do
	CourtBuilder.BuildCourt(courtsFolder, spec)
end

-- Illuminated walkway strips & low warm bollard lamps between court rows
local walkFolder = tag(Instance.new("Folder"))
walkFolder.Name = "CourtWalkways"
walkFolder.Parent = parkRoot

local function makeBox(name, x0, x1, y0, y1, z0, z1, col, mat, opts)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = Vector3.new(x1 - x0, y1 - y0, z1 - z0)
	p.CFrame = CFrame.new((x0 + x1) * 0.5, (y0 + y1) * 0.5, (z0 + z1) * 0.5)
	p.Anchored = true
	p.Color = col
	p.Material = mat
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if opts then
		for k, v in pairs(opts) do
			p[k] = v
		end
	end
	p.Parent = walkFolder
	return tag(p)
end

local function addBollard(name, bx, bz)
	local post = Instance.new("Part")
	post.Name = name
	post.Shape = Enum.PartType.Cylinder
	post.Size = Vector3.new(4.2, 0.9, 0.9)
	post.CFrame = CFrame.new(bx, 2.1, bz) * CFrame.Angles(0, 0, math.rad(90))
	post.Anchored = true
	post.Color = Color3.fromRGB(36, 38, 44)
	post.Material = Enum.Material.Metal
	post.Parent = walkFolder
	tag(post)

	local glow = Instance.new("Part")
	glow.Name = name .. "_Lamp"
	glow.Shape = Enum.PartType.Ball
	glow.Size = Vector3.new(1.2, 1.2, 1.2)
	glow.CFrame = CFrame.new(bx, 4.5, bz)
	glow.Anchored = true
	glow.Color = Color3.fromRGB(255, 224, 168)
	glow.Material = Enum.Material.Neon
	glow.CastShadow = false
	glow.Parent = walkFolder
	tag(glow)

	local pl = tag(Instance.new("PointLight"))
	pl.Color = Color3.fromRGB(255, 206, 138)
	pl.Brightness = 1.4
	pl.Range = 24
	pl.Shadows = false
	pl.Parent = glow
end

for _, wz in ipairs({ 638, 764, 890 }) do
	makeBox("WalkwayW_" .. wz, -378, -42, 0, 0.22, wz - 6, wz + 6, Color3.fromRGB(98, 96, 102), Enum.Material.Concrete)
	makeBox("WalkwayE_" .. wz, 42, 378, 0, 0.22, wz - 6, wz + 6, Color3.fromRGB(98, 96, 102), Enum.Material.Concrete)
	for _, bx in ipairs({ -310, -220, -130, 130, 220, 310 }) do
		addBollard("Bollard_" .. wz .. "_" .. bx, bx, wz)
	end
end

print("[GridironPark 04] Built 4 West courts (TIDAL COURT 3v3, CRIMSON YARD 3v3, SUNSET PLAZA 4v4, SKYLINE FIELD 4v4) & illuminated walkways.")

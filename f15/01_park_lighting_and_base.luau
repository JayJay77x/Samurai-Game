-- Gridiron Park Upgrade — Chunk 01: Full Park/Lighting Cleanup, Golden-Hour Sunset & Base
-- Clears ALL duplicate Lighting effects (Sky/Atmosphere/Bloom/CC/SunRays/DoF) and installs
-- ONE clean sunset Sky, Atmosphere, BloomEffect, ColorCorrectionEffect & SunRaysEffect.
-- Clears old Workspace.Map.Park props + GridironPark-tagged items cleanly.
-- Never touches StarterGui.GridironUI or Workspace.GridironShowcaseStage.

local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local PARK_TAG = "GridironPark"

local function tag(inst)
	CollectionService:AddTag(inst, PARK_TAG)
	return inst
end

-- 1. Clean ALL GridironPark-tagged instances AND any legacy untagged props inside Workspace.Map.Park
local removed = 0
for _, inst in ipairs(CollectionService:GetTagged(PARK_TAG)) do
	if inst and inst.Parent then
		inst:Destroy()
		removed += 1
	end
end

local mapFolder = workspace:FindFirstChild("Map")
if not mapFolder then
	mapFolder = Instance.new("Folder")
	mapFolder.Name = "Map"
	mapFolder.Parent = workspace
end

local oldPark = mapFolder:FindFirstChild("Park")
if oldPark then
	for _, child in ipairs(oldPark:GetChildren()) do
		child:Destroy()
		removed += 1
	end
	tag(oldPark)
end
local parkRoot = oldPark or tag(Instance.new("Folder"))
parkRoot.Name = "Park"
parkRoot.Parent = mapFolder

-- 2. Clear ALL stacked/conflicting Lighting children (Sky, Atmosphere, Bloom, CC, SunRays, DoF)
local clearClasses = {
	Sky = true,
	Atmosphere = true,
	BloomEffect = true,
	ColorCorrectionEffect = true,
	SunRaysEffect = true,
	DepthOfFieldEffect = true,
}
local clearedLights = 0
for _, child in ipairs(Lighting:GetChildren()) do
	if clearClasses[child.ClassName] then
		child:Destroy()
		clearedLights += 1
	end
end

-- Install ONE clean Golden-Hour Coastal Sunset Lighting rig
Lighting.ClockTime = 18.18
Lighting.GeographicLatitude = 24
Lighting.Brightness = 2.35
Lighting.GlobalShadows = true
Lighting.ShadowSoftness = 0.25
Lighting.Ambient = Color3.fromRGB(34, 24, 38)
Lighting.OutdoorAmbient = Color3.fromRGB(82, 52, 46)
Lighting.ColorShift_Top = Color3.fromRGB(255, 164, 86)
Lighting.ColorShift_Bottom = Color3.fromRGB(38, 24, 44)
Lighting.EnvironmentDiffuseScale = 0.65
Lighting.EnvironmentSpecularScale = 1.0

local sky = tag(Instance.new("Sky"))
sky.Name = "GridironSunsetSky"
sky.CelestialBodiesShown = true
sky.SunAngularSize = 22
sky.MoonAngularSize = 8
sky.StarCount = 1200
sky.Parent = Lighting

local atmo = tag(Instance.new("Atmosphere"))
atmo.Name = "GridironSunsetAtmosphere"
atmo.Density = 0.31
atmo.Offset = 0.14
atmo.Color = Color3.fromRGB(240, 148, 84)
atmo.Decay = Color3.fromRGB(118, 58, 48)
atmo.Glare = 0.58
atmo.Haze = 2.4
atmo.Parent = Lighting

local sunRays = tag(Instance.new("SunRaysEffect"))
sunRays.Name = "GridironSunsetRays"
sunRays.Intensity = 0.18
sunRays.Spread = 0.85
sunRays.Enabled = true
sunRays.Parent = Lighting

local bloom = tag(Instance.new("BloomEffect"))
bloom.Name = "GridironParkBloom"
bloom.Intensity = 0.65
bloom.Size = 24
bloom.Threshold = 1.08
bloom.Enabled = true
bloom.Parent = Lighting

local cc = tag(Instance.new("ColorCorrectionEffect"))
cc.Name = "GridironSunsetCC"
cc.Brightness = 0.02
cc.Contrast = 0.14
cc.Saturation = 0.16
cc.TintColor = Color3.fromRGB(255, 244, 232)
cc.Enabled = true
cc.Parent = Lighting

-- 3. Base Ground & Coastal Environment
local function makeBox(parent, name, x0, x1, y0, y1, z0, z1, color, mat, opts)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = Vector3.new(x1 - x0, y1 - y0, z1 - z0)
	p.CFrame = CFrame.new((x0 + x1) * 0.5, (y0 + y1) * 0.5, (z0 + z1) * 0.5)
	p.Anchored = true
	p.Color = color
	p.Material = mat
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if opts then for k, v in pairs(opts) do p[k] = v end end
	p.Parent = parent
	return tag(p)
end

local baseFolder = tag(Instance.new("Folder"))
baseFolder.Name = "Foundation"
baseFolder.Parent = parkRoot

makeBox(baseFolder, "ParkFoundation", -400, 400, -4, 0, 420, 1050, Color3.fromRGB(58, 60, 66), Enum.Material.Concrete)
makeBox(baseFolder, "ConnectorFoundation", -46, 46, -4, 0, 240, 420, Color3.fromRGB(58, 60, 66), Enum.Material.Concrete)

makeBox(baseFolder, "NorthBayWater", -400, 400, -1.2, -0.35, 1034, 1050, Color3.fromRGB(24, 58, 86), Enum.Material.Glass, {
	Reflectance = 0.55, Transparency = 0.18, CanCollide = false, CastShadow = false,
})
makeBox(baseFolder, "NorthSeawall", -400, 400, 0, 2.0, 1030, 1034, Color3.fromRGB(96, 98, 104), Enum.Material.Concrete)
makeBox(baseFolder, "BoardwalkCoveWater", -94, -46, -0.2, 0.18, 421, 456, Color3.fromRGB(26, 72, 108), Enum.Material.Glass, {
	Reflectance = 0.48, Transparency = 0.15, CanCollide = false, CastShadow = false,
})

makeBox(baseFolder, "WestCurbWall", -400, -396, 0, 2.2, 420, 1034, Color3.fromRGB(84, 86, 92), Enum.Material.Concrete)
makeBox(baseFolder, "EastCurbWall", 396, 400, 0, 2.2, 420, 1034, Color3.fromRGB(84, 86, 92), Enum.Material.Concrete)
makeBox(baseFolder, "SouthWestCurb", -400, -46, 0, 1.2, 420, 422.5, Color3.fromRGB(92, 94, 100), Enum.Material.Concrete)
makeBox(baseFolder, "SouthEastCurb", 46, 400, 0, 1.2, 420, 422.5, Color3.fromRGB(92, 94, 100), Enum.Material.Concrete)

local horizon = tag(Instance.new("Model"))
horizon.Name = "CoastalHorizon"
horizon.Parent = baseFolder

for i, r in ipairs({
	{ -280, 1044, 150, 42, 10, Color3.fromRGB(32, 24, 30) },
	{ -140, 1045, 130, 56, 10, Color3.fromRGB(28, 22, 28) },
	{ 160, 1045, 140, 64, 10, Color3.fromRGB(30, 22, 26) },
	{ 310, 1044, 150, 48, 10, Color3.fromRGB(34, 24, 28) },
}) do
	local w = Instance.new("WedgePart")
	w.Name = "SunsetRidge_" .. i
	w.Size = Vector3.new(r[5], r[4], r[3])
	w.CFrame = CFrame.new(r[1], r[4] * 0.5, r[2]) * CFrame.Angles(0, math.rad(90), 0)
	w.Anchored, w.CanCollide, w.Color, w.Material = true, false, r[6], Enum.Material.Slate
	w.Parent = horizon
	tag(w)
end

for s = 0, 2 do
	local silo = Instance.new("Part")
	silo.Name = "HarborSilo_" .. (s + 1)
	silo.Shape = Enum.PartType.Cylinder
	silo.Size = Vector3.new(48, 16, 16)
	silo.CFrame = CFrame.new(72 + s * 17, 24, 1041) * CFrame.Angles(0, 0, math.rad(90))
	silo.Anchored, silo.CanCollide = true, false
	silo.Color, silo.Material = Color3.fromRGB(48, 42, 44), Enum.Material.Concrete
	silo.Parent = horizon
	tag(silo)
end

print(string.format("[GridironPark 01] Cleared %d old Park items & %d stacked Lighting effects; installed clean Sunset Lighting & coastal base.", removed, clearedLights))

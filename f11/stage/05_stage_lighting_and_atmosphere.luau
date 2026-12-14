-- 05_stage_lighting_and_atmosphere.luau
-- Edit-mode chunk 5/8: Builds the 3-point + turf-pool + midfield-wash studio lighting
-- rig around RigStandPoint, backs up original place Lighting for gameplay restore,
-- and applies the Night Stadium Lighting, Atmosphere, Bloom, and ColorCorrection.

local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

if (game.PlaceId ~= 113912396823399 and game.PlaceId ~= 0) or RunService:IsRunning() then
	warn("[GridironBackdrop][05] Run in Studio Edit mode on Gridiron (PlaceId 113912396823399) only.")
	return
end

local stage = workspace:FindFirstChild("GridironShowcaseStage")
if not stage then
	error("[GridironBackdrop][05] Run 01_turf_field_and_yardlines.luau first.")
end

local ORIGIN = Vector3.new(
	stage:GetAttribute("OriginX") or 0,
	stage:GetAttribute("OriginY") or 220,
	stage:GetAttribute("OriginZ") or 4000
)

local old = stage:FindFirstChild("StageLighting")
if old then
	old:Destroy()
end
local lightRig = Instance.new("Folder")
lightRig.Name = "StageLighting"
lightRig.Parent = stage

local function makeHolder(name, cf)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = false
	p.Transparency = 1
	p.Size = Vector3.new(1, 1, 1)
	p.CFrame = cf
	p.Parent = lightRig
	return p
end

local function addSpot(name, pos, lookAt, color, brightness, range, angle, shadows)
	local holder = makeHolder(name, CFrame.lookAt(ORIGIN + pos, ORIGIN + lookAt))
	local s = Instance.new("SpotLight")
	s.Face = Enum.NormalId.Front
	s.Color = color
	s.Brightness = brightness
	s.Range = range
	s.Angle = angle
	s.Shadows = shadows
	s.Parent = holder
end

-- Warm-neutral front-left hero key light (casts grounded shadow onto turf)
addSpot("HeroKeyLight", Vector3.new(-7.5, 11.5, 10.5), Vector3.new(0, 2.8, 0),
	Color3.fromRGB(255, 250, 242), 2.9, 48, 56, true)

-- Overhead stadium turf pool light (lush lit green around cleats, fades into shadow)
addSpot("TurfPoolLight", Vector3.new(0, 16.5, 1.5), Vector3.new(0, 0, -2),
	Color3.fromRGB(242, 255, 242), 3.4, 46, 74, true)

-- Cool stadium rim/backlight separating hair & shoulders from dark bleachers
addSpot("StadiumRimLight", Vector3.new(5.5, 9.5, -9.0), Vector3.new(0, 3.6, 0),
	Color3.fromRGB(214, 232, 255), 2.5, 42, 52, false)

-- Subtle front-right fill so unlit side of face/kit stays clean
local fillPart = makeHolder("SoftFillLight", CFrame.new(ORIGIN + Vector3.new(8.5, 5.2, 8.0)))
local fill = Instance.new("PointLight")
fill.Color = Color3.fromRGB(210, 224, 248)
fill.Brightness = 0.72
fill.Range = 28
fill.Shadows = false
fill.Parent = fillPart

-- Midground field wash so yard lines & hash marks stay crisp across the backdrop
addSpot("MidfieldWashLight", Vector3.new(0, 24, -22), Vector3.new(0, 0, -40),
	Color3.fromRGB(220, 238, 225), 1.65, 60, 88, false)

-- Backup original place Lighting once so gameplay restores cleanly
local rsFolder = ReplicatedStorage:FindFirstChild("GridironShowcase")
if not rsFolder then
	rsFolder = Instance.new("Folder")
	rsFolder.Name = "GridironShowcase"
	rsFolder.Parent = ReplicatedStorage
end

if not rsFolder:FindFirstChild("OriginalLighting") then
	local orig = Instance.new("Configuration")
	orig.Name = "OriginalLighting"
	orig:SetAttribute("ClockTime", Lighting.ClockTime)
	orig:SetAttribute("Brightness", Lighting.Brightness)
	orig:SetAttribute("Ambient", Lighting.Ambient)
	orig:SetAttribute("OutdoorAmbient", Lighting.OutdoorAmbient)
	orig:SetAttribute("EnvironmentDiffuseScale", Lighting.EnvironmentDiffuseScale)
	orig:SetAttribute("EnvironmentSpecularScale", Lighting.EnvironmentSpecularScale)
	orig.Parent = rsFolder
end

pcall(function()
	Lighting.Technology = Enum.Technology.Future
end)
Lighting.ClockTime = 21.85
Lighting.Brightness = 1.65
Lighting.Ambient = Color3.fromRGB(22, 26, 38)
Lighting.OutdoorAmbient = Color3.fromRGB(30, 36, 52)
Lighting.EnvironmentDiffuseScale = 0.55
Lighting.EnvironmentSpecularScale = 0.75
Lighting.GlobalShadows = true

local function upsertEffect(className, name)
	local existing = Lighting:FindFirstChild(name)
	if existing and existing.ClassName ~= className then
		existing:Destroy()
		existing = nil
	end
	if not existing then
		existing = Instance.new(className)
		existing.Name = name
		existing.Parent = Lighting
	end
	return existing
end

local atmo = upsertEffect("Atmosphere", "GridironNightAtmosphere")
atmo.Density = 0.30
atmo.Offset = 0.14
atmo.Color = Color3.fromRGB(16, 20, 36)
atmo.Decay = Color3.fromRGB(10, 12, 24)
atmo.Glare = 0.22
atmo.Haze = 2.0

local bloom = upsertEffect("BloomEffect", "GridironNightBloom")
bloom.Enabled = true
bloom.Intensity = 0.42
bloom.Size = 26
bloom.Threshold = 1.18

local cc = upsertEffect("ColorCorrectionEffect", "GridironNightColor")
cc.Enabled = true
cc.Brightness = 0.02
cc.Contrast = 0.08
cc.Saturation = 0.06
cc.TintColor = Color3.fromRGB(248, 250, 255)

print("[GridironBackdrop][05] Installed StageLighting rig and Night Stadium Atmosphere/Bloom preset.")

-- Chunk 01: Gridiron Park Lighting & 2022 PBR Materials (edit-mode run_code)
-- Enables Future lighting, Use2022Materials, GoldenHour Atmosphere/Sky/Clouds/PostFX.
-- Never touches StarterGui. Safe to rerun (clears only GridironParkLighting-tagged items).

local CS = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local MaterialService = game:GetService("MaterialService")

local TAG = "GridironParkLighting"
for _, inst in ipairs(CS:GetTagged(TAG)) do
	if inst and inst.Parent then inst:Destroy() end
end

local function tag(i) CS:AddTag(i, TAG) return i end

pcall(function() MaterialService.Use2022Materials = true end)
pcall(function() Lighting.Technology = Enum.Technology.Future end)

Lighting.GlobalShadows = true
Lighting.ClockTime = 17.35
Lighting.GeographicLatitude = 33.8
Lighting.Brightness = 2.65
Lighting.Ambient = Color3.fromRGB(58, 62, 72)
Lighting.OutdoorAmbient = Color3.fromRGB(96, 98, 108)
Lighting.ColorShift_Top = Color3.fromRGB(255, 224, 186)
Lighting.ColorShift_Bottom = Color3.fromRGB(64, 72, 86)
Lighting.EnvironmentDiffuseScale = 0.85
Lighting.EnvironmentSpecularScale = 0.90
Lighting.ExposureCompensation = 0.12
Lighting.ShadowSoftness = 0.18

local atmo = tag(Instance.new("Atmosphere"))
atmo.Name = "GridironPark_Atmosphere"
atmo.Density = 0.28
atmo.Offset = 0.18
atmo.Color = Color3.fromRGB(228, 206, 182)
atmo.Decay = Color3.fromRGB(142, 114, 96)
atmo.Glare = 0.35
atmo.Haze = 1.65
atmo.Parent = Lighting

local sky = tag(Instance.new("Sky"))
sky.Name = "GridironPark_Sky"
sky.CelestialBodiesShown = true
sky.SunAngularSize = 14
sky.MoonAngularSize = 8
sky.StarCount = 1200
sky.Parent = Lighting

local terrain = workspace:FindFirstChildOfClass("Terrain")
if terrain then
	local clouds = tag(Instance.new("Clouds"))
	clouds.Name = "GridironPark_Clouds"
	clouds.Cover = 0.42
	clouds.Density = 0.52
	clouds.Color = Color3.fromRGB(248, 224, 198)
	clouds.Enabled = true
	clouds.Parent = terrain
end

local bloom = tag(Instance.new("BloomEffect"))
bloom.Name = "GridironPark_Bloom"
bloom.Intensity = 0.32
bloom.Size = 22
bloom.Threshold = 1.35
bloom.Enabled = true
bloom.Parent = Lighting

local cc = tag(Instance.new("ColorCorrectionEffect"))
cc.Name = "GridironPark_ColorCorrection"
cc.Brightness = 0.02
cc.Contrast = 0.12
cc.Saturation = 0.14
cc.TintColor = Color3.fromRGB(255, 248, 240)
cc.Enabled = true
cc.Parent = Lighting

local rays = tag(Instance.new("SunRaysEffect"))
rays.Name = "GridironPark_SunRays"
rays.Intensity = 0.09
rays.Spread = 0.68
rays.Enabled = true
rays.Parent = Lighting

local dof = tag(Instance.new("DepthOfFieldEffect"))
dof.Name = "GridironPark_DepthOfField"
dof.FarIntensity = 0.08
dof.FocusDistance = 180
dof.InFocusRadius = 260
dof.NearIntensity = 0.0
dof.Enabled = true
dof.Parent = Lighting

print("[GridironPark] Chunk 01 OK: Future GoldenHour lighting + 2022 PBR materials applied.")

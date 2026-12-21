-- Studio command bar, edit mode. Neutralize global post effects and warm the park.
local lighting = game:GetService("Lighting")
local cs = game:GetService("CollectionService")
local rs = game:GetService("ReplicatedStorage")
local rgb = Color3.fromRGB
local map = workspace:FindFirstChild("Map")
local park = assert(map and map:FindFirstChild("Park"), "Install f15 park first")

local settings = {
	ClockTime = 17.72,
	Brightness = 2,
	Ambient = rgb(74, 67, 63),
	OutdoorAmbient = rgb(125, 114, 103),
}
for key, value in pairs(settings) do lighting[key] = value end
lighting.GeographicLatitude = 25
lighting.GlobalShadows, lighting.ShadowSoftness = true, 0.36
lighting.ColorShift_Top, lighting.ColorShift_Bottom = rgb(24, 13, 5), rgb(0, 0, 0)
lighting.ExposureCompensation = -0.12
lighting.EnvironmentDiffuseScale, lighting.EnvironmentSpecularScale = 0.4, 0.32

local atmo
for _, effect in ipairs(lighting:GetChildren()) do
	if effect:IsA("BloomEffect") or effect:IsA("ColorCorrectionEffect") or effect:IsA("SunRaysEffect")
		or effect:IsA("DepthOfFieldEffect") then
		effect.Enabled = false
		if effect.Name == "GridironNightBloom" then
			effect.Intensity = 0
		elseif effect.Name == "GridironNightColor" then
			effect.TintColor = rgb(255, 255, 255)
			effect.Brightness, effect.Contrast, effect.Saturation = 0, 0, 0
		end
	elseif effect:IsA("Atmosphere") and effect.Name == "GridironSunsetAtmosphere" then
		atmo = effect
	elseif effect:IsA("Atmosphere") then
		effect.Density, effect.Glare, effect.Haze = 0, 0, 0
	end
end
if not atmo then
	atmo = Instance.new("Atmosphere")
	atmo.Name, atmo.Parent = "GridironSunsetAtmosphere", lighting
end
atmo.Color, atmo.Decay = rgb(245, 218, 189), rgb(171, 146, 131)
atmo.Density, atmo.Offset, atmo.Glare, atmo.Haze = 0.22, 0.08, 0.07, 0.75
cs:AddTag(atmo, "GridironPark")

local sky = lighting:FindFirstChild("GridironSunsetSky")
if sky and sky:IsA("Sky") then sky.SunAngularSize = 12 end

local boulevard = park:FindFirstChild("SunsetBoulevard")
if boulevard then
	for _, lamp in ipairs(boulevard:GetChildren()) do
		if lamp.Name:match("^Streetlamp_[WE]_") then
			local banner = lamp:FindFirstChild("Banner")
			if banner and banner:IsA("BasePart") then
				banner.Material = Enum.Material.Fabric
				banner.Color = if banner.Color.B > banner.Color.R then rgb(40, 87, 102)
					elseif banner.Color.B > banner.Color.G then rgb(124, 54, 82) else rgb(173, 105, 49)
			end
			local head = lamp:FindFirstChild("LampHead")
			local spot = head and head:FindFirstChildOfClass("SpotLight")
			if spot then
				spot.Color, spot.Brightness, spot.Range = rgb(255, 219, 171), 1.8, 37
			end
		end
	end
end

local showcase = rs:FindFirstChild("GridironShowcase")
local original = showcase and showcase:FindFirstChild("OriginalLighting")
if original then
	for key, value in pairs(settings) do original:SetAttribute(key, value) end
end
print("[Gridiron f17] Warm park sunset installed; global bloom and color correction disabled")

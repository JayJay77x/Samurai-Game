-- 04_floodlights_and_beams.luau
-- Edit-mode chunk 4/8: Builds 6 glowing night stadium floodlight banks along the
-- upper roof canopy with 3x5 Neon bulb grids, angled volumetric light beams, and
-- subtle floating night stadium air/dust motes.

local RunService = game:GetService("RunService")
if (game.PlaceId ~= 113912396823399 and game.PlaceId ~= 0) or RunService:IsRunning() then
	warn("[GridironBackdrop][04] Run in Studio Edit mode on Gridiron (PlaceId 113912396823399) only.")
	return
end

local stage = workspace:FindFirstChild("GridironShowcaseStage")
if not stage then
	error("[GridironBackdrop][04] Run 01_turf_field_and_yardlines.luau first.")
end

local ORIGIN = Vector3.new(
	stage:GetAttribute("OriginX") or 0,
	stage:GetAttribute("OriginY") or 220,
	stage:GetAttribute("OriginZ") or 4000
)

local old = stage:FindFirstChild("Floodlights")
if old then
	old:Destroy()
end
local floodFolder = Instance.new("Folder")
floodFolder.Name = "Floodlights"
floodFolder.Parent = stage

local function makePart(props)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Material = props.Material or Enum.Material.Metal
	p.Color = props.Color or Color3.fromRGB(18, 22, 32)
	p.Size = props.Size or Vector3.new(2, 2, 2)
	p.CFrame = props.CFrame or CFrame.new(ORIGIN)
	p.Transparency = props.Transparency or 0
	p.Name = props.Name or "Part"
	p.Parent = props.Parent
	return p
end

local BANK_XS = { -95, -57, -19, 19, 57, 95 }
local BANK_Y = 46.5
local BANK_Z = -148.0

for idx, bx in ipairs(BANK_XS) do
	local bankModel = Instance.new("Model")
	bankModel.Name = string.format("FloodlightBank_%02d", idx)
	bankModel.Parent = floodFolder

	for _, ox in ipairs({ -4.2, 4.2 }) do
		makePart({
			Name = "Pylon",
			Size = Vector3.new(0.85, 8.5, 0.85),
			CFrame = CFrame.new(ORIGIN + Vector3.new(bx + ox, BANK_Y - 3.2, BANK_Z - 0.8)),
			Parent = bankModel,
		})
	end

	local housingCF = CFrame.new(ORIGIN + Vector3.new(bx, BANK_Y, BANK_Z)) * CFrame.Angles(math.rad(-22), 0, 0)
	local housing = makePart({
		Name = "Housing",
		Size = Vector3.new(13.6, 5.4, 1.4),
		CFrame = housingCF,
		Color = Color3.fromRGB(16, 19, 28),
		Parent = bankModel,
	})

	for r = -1, 1 do
		for c = -2, 2 do
			makePart({
				Name = "Bulb",
				Size = Vector3.new(2.05, 1.15, 0.35),
				CFrame = housingCF * CFrame.new(c * 2.45, r * 1.48, 0.72),
				Material = Enum.Material.Neon,
				Color = Color3.fromRGB(246, 248, 255),
				Parent = bankModel,
			})
		end
	end

	local att0 = Instance.new("Attachment")
	att0.Position = Vector3.new(0, -1.2, 0.9)
	att0.Parent = housing

	local targetPart = makePart({
		Name = "BeamTarget",
		Size = Vector3.new(1, 1, 1),
		CFrame = CFrame.new(ORIGIN + Vector3.new(bx * 0.55, 1.0, -32)),
		Transparency = 1,
		Parent = bankModel,
	})
	local att1 = Instance.new("Attachment")
	att1.Parent = targetPart

	local beam = Instance.new("Beam")
	beam.Attachment0 = att0
	beam.Attachment1 = att1
	beam.FaceCamera = true
	beam.LightEmission = 0.85
	beam.LightInfluence = 0
	beam.Width0 = 11.5
	beam.Width1 = 44.0
	beam.Color = ColorSequence.new(Color3.fromRGB(240, 236, 210))
	beam.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0.0, 0.84),
		NumberSequenceKeypoint.new(0.45, 0.93),
		NumberSequenceKeypoint.new(1.0, 1.0),
	})
	beam.Parent = housing
end

-- Subtle floating night stadium air / dust motes in the floodlight glow
local dustPart = makePart({
	Name = "StadiumAirMotes",
	Size = Vector3.new(60, 18, 44),
	CFrame = CFrame.new(ORIGIN + Vector3.new(0, 12, -26)),
	Transparency = 1,
	Parent = floodFolder,
})
local emitter = Instance.new("ParticleEmitter")
emitter.Color = ColorSequence.new(Color3.fromRGB(245, 240, 220))
emitter.Size = NumberSequence.new(0.08, 0.04)
emitter.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 1),
	NumberSequenceKeypoint.new(0.3, 0.62),
	NumberSequenceKeypoint.new(0.7, 0.72),
	NumberSequenceKeypoint.new(1, 1),
})
emitter.Lifetime = NumberRange.new(6, 11)
emitter.Rate = 18
emitter.Speed = NumberRange.new(0.25, 0.65)
emitter.SpreadAngle = Vector2.new(180, 180)
emitter.LightEmission = 0.8
emitter.Parent = dustPart

print("[GridironBackdrop][04] Built 6 FloodlightBanks, volumetric Beams, and StadiumAirMotes.")

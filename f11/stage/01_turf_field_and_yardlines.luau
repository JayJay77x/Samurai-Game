-- 01_turf_field_and_yardlines.luau
-- Edit-mode chunk 1/6: Creates Workspace.GridironShowcaseStage, realistic mowed night
-- stadium turf field, crisp white yard lines, hash marks,
-- RigStandPoint, and CameraMarkers folder.

local RunService = game:GetService("RunService")
if (game.PlaceId ~= 113912396823399 and game.PlaceId ~= 0) or RunService:IsRunning() then
	warn("[GridironBackdrop][01] Run in Studio Edit mode on Gridiron (PlaceId 113912396823399) only.")
	return
end

local stage = workspace:FindFirstChild("GridironShowcaseStage")
if not stage then
	stage = Instance.new("Model")
	stage.Name = "GridironShowcaseStage"
	stage:SetAttribute("BackdropVersion", "2.0-NightStadium")
	stage.Parent = workspace
end
assert(stage:IsA("Model") or stage:IsA("Folder"), "Unexpected GridironShowcaseStage type")
local function originAxis(name, default)
	local value = stage:GetAttribute(name)
	if value ~= nil then return value end
	stage:SetAttribute(name, default)
	return default
end
local ORIGIN = Vector3.new(originAxis("OriginX", 0), originAxis("OriginY", 220), originAxis("OriginZ", 4000))

local function makePart(props)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = props.CanCollide ~= false
	p.CanTouch = false
	p.CanQuery = props.CanQuery ~= false
	p.CastShadow = props.CastShadow ~= false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Material = props.Material or Enum.Material.SmoothPlastic
	p.Color = props.Color or Color3.fromRGB(255, 255, 255)
	p.Size = props.Size or Vector3.new(4, 1, 4)
	p.CFrame = props.CFrame or CFrame.new(ORIGIN)
	p.Transparency = props.Transparency or 0
	p.Reflectance = props.Reflectance or 0
	p.Name = props.Name or "Part"
	p.Parent = props.Parent
	return p
end

-- Root anchor & rig stand point
local anchor = stage:FindFirstChild("StageAnchor") or makePart({
	Name = "StageAnchor",
	Size = Vector3.new(2, 0.2, 2),
	CFrame = CFrame.new(ORIGIN - Vector3.new(0, 0.6, 0)),
	Transparency = 1,
	CanCollide = false,
	CastShadow = false,
	Parent = stage,
})
if stage:IsA("Model") and not stage.PrimaryPart and anchor:IsA("BasePart") then
	stage.PrimaryPart = anchor
end

if not stage:FindFirstChild("RigStandPoint") then
	makePart({
		Name = "RigStandPoint",
		Size = Vector3.new(3, 0.1, 3),
		CFrame = CFrame.new(ORIGIN) * CFrame.Angles(0, math.rad(-8), 0),
		Transparency = 1,
		CanCollide = false,
		CastShadow = false,
		Parent = stage,
	})
end

if not stage:FindFirstChild("CameraMarkers") then
	local camMarkers = Instance.new("Folder")
	camMarkers.Name = "CameraMarkers"
	camMarkers.Parent = stage
end

if stage:FindFirstChild("TurfField") then
	print("[GridironBackdrop][01] Preserved existing TurfField.")
	return
end

local turfFolder = Instance.new("Folder")
turfFolder.Name = "TurfField"
turfFolder.Parent = stage

-- Dark rubber-crumb sub-base beneath turf so zero light leaks through seams
makePart({
	Name = "TurfSubBase",
	Size = Vector3.new(300, 2, 220),
	CFrame = CFrame.new(ORIGIN + Vector3.new(0, -1.52, -72)),
	Material = Enum.Material.Ground,
	Color = Color3.fromRGB(12, 20, 14),
	CastShadow = false,
	Parent = turfFolder,
})

-- Alternating mowed stadium turf bands (28 bands, 6.5 studs deep each, Z from +26 to -156)
local FIELD_WIDTH = 280
local STRIPE_DEPTH = 6.5
local DARK_TURF = Color3.fromRGB(20, 58, 24)
local LIGHT_TURF = Color3.fromRGB(27, 74, 31)

for i = 0, 27 do
	local zCenter = 26 - (i + 0.5) * STRIPE_DEPTH
	local isLight = (i % 2 == 0)
	local band = makePart({
		Name = string.format("TurfBand_%02d", i + 1),
		Size = Vector3.new(FIELD_WIDTH, 1.0, STRIPE_DEPTH),
		CFrame = CFrame.new(ORIGIN + Vector3.new(0, -0.5, zCenter)),
		Material = Enum.Material.Grass,
		Color = isLight and LIGHT_TURF or DARK_TURF,
		CastShadow = false,
		Parent = turfFolder,
	})
	band:SetAttribute("MowStripe", isLight and "Light" or "Dark")
end

-- Subtle dark endzone / sideline apron behind far yard line (Z = -66 to -78)
makePart({
	Name = "SidelineApron",
	Size = Vector3.new(FIELD_WIDTH, 1.02, 14),
	CFrame = CFrame.new(ORIGIN + Vector3.new(0, -0.5, -72)),
	Material = Enum.Material.Grass,
	Color = Color3.fromRGB(16, 40, 20),
	CastShadow = false,
	Parent = turfFolder,
})

-- Crisp white yard lines running horizontally across the field (flush on turf top)
local linesFolder = Instance.new("Folder")
linesFolder.Name = "YardLines"
linesFolder.Parent = turfFolder

local LINE_COLOR = Color3.fromRGB(236, 242, 236)
local LINE_Y = 0.016

-- Prominent foreground sideline/yard line right near the player's front cleats (matches Home ref)
makePart({
	Name = "YardLine_Foreground",
	Size = Vector3.new(FIELD_WIDTH - 8, 0.032, 0.55),
	CFrame = CFrame.new(ORIGIN + Vector3.new(0, LINE_Y, 1.85)),
	Material = Enum.Material.SmoothPlastic,
	Color = LINE_COLOR,
	CastShadow = false,
	CanCollide = false,
	Parent = linesFolder,
})

-- Regular 5-yard / 10-yard lines receding cleanly toward the sideline wall
local yardZs = { 12, -8, -18, -28, -38, -48, -58, -66 }
for idx, zPos in ipairs(yardZs) do
	local isMajor = (idx % 2 == 0)
	makePart({
		Name = string.format("YardLine_%02d", idx),
		Size = Vector3.new(FIELD_WIDTH - 8, 0.032, isMajor and 0.42 or 0.30),
		CFrame = CFrame.new(ORIGIN + Vector3.new(0, LINE_Y, zPos)),
		Material = Enum.Material.SmoothPlastic,
		Color = LINE_COLOR,
		CastShadow = false,
		CanCollide = false,
		Parent = linesFolder,
	})
end

-- Crisp white hash marks across the field (authentic stadium texture)
local hashFolder = Instance.new("Folder")
hashFolder.Name = "HashMarks"
hashFolder.Parent = turfFolder

local HASH_XS = { -42, -26, -11, 11, 26, 42 }
for z = 8, -64, -2.5 do
	local skipNearLine = math.abs(z - 1.85) < 1.0
	if not skipNearLine then
		for _, yz in ipairs(yardZs) do
			if math.abs(z - yz) < 0.9 then
				skipNearLine = true
				break
			end
		end
	end
	if not skipNearLine then
		for _, hx in ipairs(HASH_XS) do
			makePart({
				Name = "Hash",
				Size = Vector3.new(1.75, 0.03, 0.24),
				CFrame = CFrame.new(ORIGIN + Vector3.new(hx, LINE_Y, z)),
				Material = Enum.Material.SmoothPlastic,
				Color = Color3.fromRGB(224, 232, 224),
				CastShadow = false,
				CanCollide = false,
				Parent = hashFolder,
			})
		end
	end
end

-- Subtle painted field yard numbers (20 / 30 / 40) on the midground turf
local function addFieldNumber(text, xPos, zPos)
	local p = makePart({
		Name = "FieldNum_" .. text,
		Size = Vector3.new(9, 0.025, 6),
		CFrame = CFrame.new(ORIGIN + Vector3.new(xPos, LINE_Y + 0.004, zPos)),
		Transparency = 1,
		CanCollide = false,
		CastShadow = false,
		Parent = linesFolder,
	})
	local sg = Instance.new("SurfaceGui")
	sg.Face = Enum.NormalId.Top
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = 36
	sg.LightInfluence = 0.85
	sg.Parent = p
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamBlack
	lbl.Text = text
	lbl.TextColor3 = Color3.fromRGB(235, 240, 235)
	lbl.TextTransparency = 0.28
	lbl.TextScaled = true
	lbl.Parent = sg
end

addFieldNumber("30", -22, -23)
addFieldNumber("40", -22, -43)
addFieldNumber("30", 22, -23)
addFieldNumber("40", 22, -43)

print("[GridironBackdrop][01] Built TurfField, YardLines, HashMarks, RigStandPoint at " .. tostring(ORIGIN))

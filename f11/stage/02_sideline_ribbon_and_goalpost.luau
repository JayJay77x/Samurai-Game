-- 02_sideline_ribbon_and_goalpost.luau
-- Edit-mode chunk 2/6: Adds the dark stadium sideline retaining wall, glowing gold
-- "GRIDIRON FOOTBALL" LED ribbon board, field access tunnels, corner pylons, and
-- realistic yellow football goalpost uprights behind the showcase rig.

local RunService = game:GetService("RunService")
if (game.PlaceId ~= 113912396823399 and game.PlaceId ~= 0) or RunService:IsRunning() then
	warn("[GridironBackdrop][02] Run in Studio Edit mode on Gridiron (PlaceId 113912396823399) only.")
	return
end

local stage = workspace:FindFirstChild("GridironShowcaseStage")
if not stage then
	error("[GridironBackdrop][02] Run 01_turf_field_and_yardlines.luau first.")
end

local ORIGIN = Vector3.new(
	stage:GetAttribute("OriginX") or 0,
	stage:GetAttribute("OriginY") or 220,
	stage:GetAttribute("OriginZ") or 4000
)

local function resetFolder(name)
	local old = stage:FindFirstChild(name)
	if old then
		old:Destroy()
	end
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = stage
	return f
end

local function makePart(props)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = props.CanCollide ~= false
	p.CanTouch = false
	p.CanQuery = props.CanQuery ~= false
	p.CastShadow = props.CastShadow ~= false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Shape = props.Shape or Enum.PartType.Block
	p.Material = props.Material or Enum.Material.Concrete
	p.Color = props.Color or Color3.fromRGB(20, 24, 34)
	p.Size = props.Size or Vector3.new(4, 4, 4)
	p.CFrame = props.CFrame or CFrame.new(ORIGIN)
	p.Transparency = props.Transparency or 0
	p.Name = props.Name or "Part"
	p.Parent = props.Parent
	return p
end

local wallFolder = resetFolder("SidelineWall")
local WALL_Z = -76
local WALL_W = 264
local GOLD = Color3.fromRGB(220, 176, 56)

-- Main dark concrete stadium perimeter wall
makePart({
	Name = "PerimeterWall",
	Size = Vector3.new(WALL_W, 7.6, 3.2),
	CFrame = CFrame.new(ORIGIN + Vector3.new(0, 3.8, WALL_Z)),
	Material = Enum.Material.Concrete,
	Color = Color3.fromRGB(14, 17, 25),
	Parent = wallFolder,
})

-- Padded top coping rail
makePart({
	Name = "WallTopCoping",
	Size = Vector3.new(WALL_W + 2, 0.7, 3.8),
	CFrame = CFrame.new(ORIGIN + Vector3.new(0, 7.85, WALL_Z)),
	Material = Enum.Material.SmoothPlastic,
	Color = Color3.fromRGB(24, 29, 40),
	Parent = wallFolder,
})

-- Thin glowing gold LED trim strips framing the ribbon board
makePart({
	Name = "RibbonTrimTop",
	Size = Vector3.new(WALL_W, 0.22, 0.2),
	CFrame = CFrame.new(ORIGIN + Vector3.new(0, 6.25, WALL_Z + 1.66)),
	Material = Enum.Material.Neon,
	Color = Color3.fromRGB(212, 168, 52),
	CastShadow = false,
	Parent = wallFolder,
})

makePart({
	Name = "RibbonTrimBottom",
	Size = Vector3.new(WALL_W, 0.18, 0.2),
	CFrame = CFrame.new(ORIGIN + Vector3.new(0, 2.55, WALL_Z + 1.66)),
	Material = Enum.Material.Neon,
	Color = Color3.fromRGB(165, 130, 42),
	CastShadow = false,
	Parent = wallFolder,
})

-- Segmented glowing LED ribbon panels reading "GRIDIRON FOOTBALL" in warm stadium gold
local PANEL_COUNT = 6
local PANEL_W = WALL_W / PANEL_COUNT
for i = 1, PANEL_COUNT do
	local xPos = -WALL_W / 2 + (i - 0.5) * PANEL_W
	local panel = makePart({
		Name = string.format("LEDRibbon_%02d", i),
		Size = Vector3.new(PANEL_W - 0.2, 3.4, 0.18),
		CFrame = CFrame.new(ORIGIN + Vector3.new(xPos, 4.4, WALL_Z + 1.64)),
		Material = Enum.Material.SmoothPlastic,
		Color = Color3.fromRGB(10, 12, 19),
		CastShadow = false,
		Parent = wallFolder,
	})
	local sg = Instance.new("SurfaceGui")
	sg.Face = Enum.NormalId.Back -- Faces +Z toward camera
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = 32
	sg.LightInfluence = 0.2
	sg.Brightness = 1.45
	sg.Parent = panel

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromScale(1, 0.72)
	lbl.Position = UDim2.fromScale(0, 0.14)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamBlack
	lbl.Text = "GRIDIRON FOOTBALL   ·   GD   ·   GRIDIRON FOOTBALL   ·"
	lbl.TextColor3 = GOLD
	lbl.TextTransparency = 0.12
	lbl.TextScaled = true
	lbl.Parent = sg
end

-- Two recessed field-access player tunnels on the flanks for depth & scale
for _, side in ipairs({ -1, 1 }) do
	local tx = side * 66
	makePart({
		Name = side < 0 and "TunnelVoid_L" or "TunnelVoid_R",
		Size = Vector3.new(12, 6.2, 4.0),
		CFrame = CFrame.new(ORIGIN + Vector3.new(tx, 3.1, WALL_Z + 0.3)),
		Material = Enum.Material.SmoothPlastic,
		Color = Color3.fromRGB(4, 5, 9),
		CastShadow = false,
		Parent = wallFolder,
	})
	local lightHolder = makePart({
		Name = side < 0 and "TunnelGlow_L" or "TunnelGlow_R",
		Size = Vector3.new(4, 0.3, 0.5),
		CFrame = CFrame.new(ORIGIN + Vector3.new(tx, 5.8, WALL_Z + 1.2)),
		Material = Enum.Material.Neon,
		Color = Color3.fromRGB(255, 210, 130),
		Transparency = 0.35,
		CastShadow = false,
		Parent = wallFolder,
	})
	local pl = Instance.new("PointLight")
	pl.Color = Color3.fromRGB(255, 198, 110)
	pl.Brightness = 1.1
	pl.Range = 22
	pl.Parent = lightHolder
end

-- Subtle sideline corner pylons along the far endzone edge
for _, px in ipairs({ -46, 46 }) do
	makePart({
		Name = "EndzonePylon",
		Size = Vector3.new(0.45, 1.8, 0.45),
		CFrame = CFrame.new(ORIGIN + Vector3.new(px, 0.9, -65.8)),
		Material = Enum.Material.SmoothPlastic,
		Color = Color3.fromRGB(235, 128, 24),
		Parent = wallFolder,
	})
end

-- Realistic Yellow Football Goalpost (Uprights) framed behind the player in Home view
local gpFolder = resetFolder("Goalpost")
local GP_POS = ORIGIN + Vector3.new(18, 0, -64)
local GP_YELLOW = Color3.fromRGB(236, 194, 34)
local CROSSBAR_Y = 10.2
local CROSSBAR_W = 18.6
local UPRIGHT_H = 19.5

-- Padded dark navy base sleeve
makePart({
	Name = "BasePad",
	Shape = Enum.PartType.Cylinder,
	Size = Vector3.new(6.8, 1.75, 1.75),
	CFrame = CFrame.new(GP_POS + Vector3.new(0, 3.4, -3.2)) * CFrame.Angles(0, 0, math.rad(90)),
	Material = Enum.Material.SmoothPlastic,
	Color = Color3.fromRGB(18, 22, 34),
	Parent = gpFolder,
})

-- Vertical steel gooseneck support post
makePart({
	Name = "SupportPost",
	Shape = Enum.PartType.Cylinder,
	Size = Vector3.new(CROSSBAR_Y, 0.72, 0.72),
	CFrame = CFrame.new(GP_POS + Vector3.new(0, CROSSBAR_Y / 2, -3.2)) * CFrame.Angles(0, 0, math.rad(90)),
	Material = Enum.Material.Metal,
	Color = GP_YELLOW,
	Parent = gpFolder,
})

-- Forward gooseneck arm connecting support post to crossbar
makePart({
	Name = "GooseneckArm",
	Shape = Enum.PartType.Cylinder,
	Size = Vector3.new(3.5, 0.68, 0.68),
	CFrame = CFrame.new(GP_POS + Vector3.new(0, CROSSBAR_Y, -1.6)) * CFrame.Angles(0, math.rad(90), 0),
	Material = Enum.Material.Metal,
	Color = GP_YELLOW,
	Parent = gpFolder,
})

-- Horizontal crossbar
makePart({
	Name = "Crossbar",
	Shape = Enum.PartType.Cylinder,
	Size = Vector3.new(CROSSBAR_W + 0.6, 0.56, 0.56),
	CFrame = CFrame.new(GP_POS + Vector3.new(0, CROSSBAR_Y, 0)),
	Material = Enum.Material.Metal,
	Color = GP_YELLOW,
	Parent = gpFolder,
})

-- Left & right vertical yellow uprights + wind ribbons
for _, side in ipairs({ -1, 1 }) do
	local ux = side * (CROSSBAR_W / 2)
	makePart({
		Name = side < 0 and "Upright_L" or "Upright_R",
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(UPRIGHT_H, 0.44, 0.44),
		CFrame = CFrame.new(GP_POS + Vector3.new(ux, CROSSBAR_Y + UPRIGHT_H / 2, 0)) * CFrame.Angles(0, 0, math.rad(90)),
		Material = Enum.Material.Metal,
		Color = GP_YELLOW,
		Parent = gpFolder,
	})
	makePart({
		Name = side < 0 and "WindRibbon_L" or "WindRibbon_R",
		Size = Vector3.new(0.18, 1.6, 0.08),
		CFrame = CFrame.new(GP_POS + Vector3.new(ux + 0.3, CROSSBAR_Y + UPRIGHT_H - 0.5, 0)) * CFrame.Angles(0, 0, math.rad(-14)),
		Material = Enum.Material.SmoothPlastic,
		Color = Color3.fromRGB(220, 62, 42),
		CastShadow = false,
		Parent = gpFolder,
	})
end

print("[GridironBackdrop][02] Built SidelineWall (GRIDIRON FOOTBALL gold LED ribbon) and Goalpost.")

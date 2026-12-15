-- 03_stadium_bleachers_and_upper_deck.luau
-- Edit-mode chunk 3/6: Builds the multi-tier night stadium bleachers behind the
-- sideline wall: 16-row lower bowl with aisle stairs & handrails, mid concourse with
-- warm gold upper fascia band, 10-row upper deck, skybox suites, roof canopy, and
-- angled side wing stands for wide-aspect coverage.

local RunService = game:GetService("RunService")
if (game.PlaceId ~= 113912396823399 and game.PlaceId ~= 0) or RunService:IsRunning() then
	warn("[GridironBackdrop][03] Run in Studio Edit mode on Gridiron (PlaceId 113912396823399) only.")
	return
end

local stage = workspace:FindFirstChild("GridironShowcaseStage")
if not stage then
	error("[GridironBackdrop][03] Run 01_turf_field_and_yardlines.luau first.")
end

local ORIGIN = Vector3.new(
	stage:GetAttribute("OriginX") or 0,
	stage:GetAttribute("OriginY") or 220,
	stage:GetAttribute("OriginZ") or 4000
)

local old = stage:FindFirstChild("StadiumStands")
if old then
	old:Destroy()
end

local stands = Instance.new("Folder")
stands.Name = "StadiumStands"
stands.Parent = stage

local function makePart(props)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = props.CastShadow == true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Material = props.Material or Enum.Material.Concrete
	p.Color = props.Color or Color3.fromRGB(18, 22, 34)
	p.Size = props.Size or Vector3.new(4, 2, 4)
	p.CFrame = props.CFrame or CFrame.new(ORIGIN)
	p.Transparency = props.Transparency or 0
	p.Name = props.Name or "Part"
	p.Parent = props.Parent or stands
	return p
end

local BOWL_W = 264
local RISER_COLOR = Color3.fromRGB(16, 20, 32)
local BENCH_COLOR = Color3.fromRGB(24, 30, 46)
local AISLE_COLOR = Color3.fromRGB(30, 36, 52)
local GOLD_ACCENT = Color3.fromRGB(214, 170, 54)

-- LOWER BOWL: 16 stepped tiers rising from Z=-80, Y=7.8 to Z=-112, Y=20.6
local lowerFolder = Instance.new("Folder")
lowerFolder.Name = "LowerBowl"
lowerFolder.Parent = stands

for row = 0, 15 do
	local yPos = 8.2 + row * 0.80
	local zPos = -80.5 - row * 2.0
	makePart({
		Name = string.format("LowerRiser_%02d", row + 1),
		Size = Vector3.new(BOWL_W, 0.82, 2.1),
		CFrame = CFrame.new(ORIGIN + Vector3.new(0, yPos, zPos)),
		Material = Enum.Material.Concrete,
		Color = RISER_COLOR,
		Parent = lowerFolder,
	})
	makePart({
		Name = string.format("LowerSeat_%02d", row + 1),
		Size = Vector3.new(BOWL_W - 2, 0.26, 0.85),
		CFrame = CFrame.new(ORIGIN + Vector3.new(0, yPos + 0.52, zPos + 0.35)),
		Material = Enum.Material.Metal,
		Color = BENCH_COLOR,
		Parent = lowerFolder,
	})
end

-- 7 vertical concrete aisle staircases cutting through the lower bowl
local AISLE_XS = { -102, -68, -34, 0, 34, 68, 102 }
for idx, ax in ipairs(AISLE_XS) do
	makePart({
		Name = string.format("LowerAisle_%02d", idx),
		Size = Vector3.new(3.4, 1.1, 34.5),
		CFrame = CFrame.new(ORIGIN + Vector3.new(ax, 14.5, -95.5)) * CFrame.Angles(math.rad(-21.8), 0, 0),
		Material = Enum.Material.Concrete,
		Color = AISLE_COLOR,
		Parent = lowerFolder,
	})
	-- Subtle warm aisle safety step-glow rail
	makePart({
		Name = string.format("AisleRail_%02d", idx),
		Size = Vector3.new(0.18, 0.18, 33.5),
		CFrame = CFrame.new(ORIGIN + Vector3.new(ax, 15.25, -95.5)) * CFrame.Angles(math.rad(-21.8), 0, 0),
		Material = Enum.Material.Neon,
		Color = Color3.fromRGB(120, 102, 56),
		Transparency = 0.55,
		Parent = lowerFolder,
	})
end

-- Front metal safety handrail above the sideline wall
makePart({
	Name = "FrontHandrail",
	Size = Vector3.new(BOWL_W, 0.16, 0.16),
	CFrame = CFrame.new(ORIGIN + Vector3.new(0, 9.2, -78.2)),
	Material = Enum.Material.Metal,
	Color = Color3.fromRGB(58, 66, 84),
	Parent = lowerFolder,
})

-- MID-LEVEL CONCOURSE & UPPER DECK FASCIA (with signature warm gold horizontal trim)
local midFolder = Instance.new("Folder")
midFolder.Name = "MidConcourseAndFascia"
midFolder.Parent = stands

makePart({
	Name = "ConcourseBackWall",
	Size = Vector3.new(BOWL_W, 5.5, 2.0),
	CFrame = CFrame.new(ORIGIN + Vector3.new(0, 22.8, -116.5)),
	Material = Enum.Material.Concrete,
	Color = Color3.fromRGB(10, 13, 22),
	Parent = midFolder,
})

makePart({
	Name = "UpperFasciaBeam",
	Size = Vector3.new(BOWL_W + 4, 2.6, 2.2),
	CFrame = CFrame.new(ORIGIN + Vector3.new(0, 23.0, -113.5)),
	Material = Enum.Material.Metal,
	Color = Color3.fromRGB(18, 22, 34),
	Parent = midFolder,
})

-- Crisp gold upper bowl accent stripe (matches the glowing gold line in reference images)
makePart({
	Name = "UpperFasciaGoldStripe",
	Size = Vector3.new(BOWL_W + 4, 0.34, 0.24),
	CFrame = CFrame.new(ORIGIN + Vector3.new(0, 22.15, -112.35)),
	Material = Enum.Material.Neon,
	Color = GOLD_ACCENT,
	Parent = midFolder,
})

-- Structural dark steel support columns along the concourse
for cx = -112, 112, 28 do
	makePart({
		Name = "ConcourseColumn",
		Size = Vector3.new(1.8, 12.0, 1.8),
		CFrame = CFrame.new(ORIGIN + Vector3.new(cx, 25.0, -114.8)),
		Material = Enum.Material.Metal,
		Color = Color3.fromRGB(22, 26, 38),
		Parent = midFolder,
	})
end

-- UPPER DECK: 10 stepped rows rising from Z=-115, Y=24.8 to Z=-138, Y=35.8
local upperFolder = Instance.new("Folder")
upperFolder.Name = "UpperDeck"
upperFolder.Parent = stands

for row = 0, 9 do
	local yPos = 24.8 + row * 1.15
	local zPos = -115.5 - row * 2.4
	makePart({
		Name = string.format("UpperRiser_%02d", row + 1),
		Size = Vector3.new(BOWL_W + 4, 1.18, 2.5),
		CFrame = CFrame.new(ORIGIN + Vector3.new(0, yPos, zPos)),
		Material = Enum.Material.Concrete,
		Color = Color3.fromRGB(14, 18, 28),
		Parent = upperFolder,
	})
	makePart({
		Name = string.format("UpperSeat_%02d", row + 1),
		Size = Vector3.new(BOWL_W, 0.28, 0.9),
		CFrame = CFrame.new(ORIGIN + Vector3.new(0, yPos + 0.72, zPos + 0.4)),
		Material = Enum.Material.Metal,
		Color = Color3.fromRGB(22, 27, 42),
		Parent = upperFolder,
	})
end

-- Press box / skybox suite gallery & dark steel stadium roof canopy
makePart({
	Name = "SkyboxWall",
	Size = Vector3.new(BOWL_W + 8, 7.5, 4.0),
	CFrame = CFrame.new(ORIGIN + Vector3.new(0, 38.5, -143.5)),
	Material = Enum.Material.Concrete,
	Color = Color3.fromRGB(11, 14, 23),
	Parent = upperFolder,
})

for sx = -100, 100, 25 do
	makePart({
		Name = "SkyboxWindow",
		Size = Vector3.new(19.5, 3.4, 0.3),
		CFrame = CFrame.new(ORIGIN + Vector3.new(sx, 38.6, -141.35)),
		Material = Enum.Material.Glass,
		Color = Color3.fromRGB(34, 44, 68),
		Transparency = 0.25,
		Parent = upperFolder,
	})
end

makePart({
	Name = "StadiumRoofCanopy",
	Size = Vector3.new(BOWL_W + 24, 2.2, 26),
	CFrame = CFrame.new(ORIGIN + Vector3.new(0, 42.2, -140.0)) * CFrame.Angles(math.rad(-6), 0, 0),
	Material = Enum.Material.Metal,
	Color = Color3.fromRGB(12, 15, 24),
	Parent = upperFolder,
})

-- Angled left & right stadium wing stands so wide aspect ratios never see empty void
for _, side in ipairs({ -1, 1 }) do
	local wing = makePart({
		Name = side < 0 and "SideWing_L" or "SideWing_R",
		Size = Vector3.new(110, 36, 28),
		CFrame = CFrame.new(ORIGIN + Vector3.new(side * 158, 19, -56)) * CFrame.Angles(0, math.rad(side * 68), 0),
		Material = Enum.Material.Concrete,
		Color = Color3.fromRGB(13, 17, 28),
		Parent = stands,
	})
	wing:SetAttribute("WingSide", side < 0 and "Left" or "Right")
end

print("[GridironBackdrop][03] Built StadiumStands (LowerBowl, GoldFascia, UpperDeck, RoofCanopy, SideWings).")

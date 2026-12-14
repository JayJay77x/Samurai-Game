-- f17_hub/05_hub_cards_3d_poses.luau
-- Idempotent patch on top of f17_hub/04: installs four distinct, original Gridiron card subjects
-- (NO repeated player clones):
--   1. PlayNowCard   -> 3D night stadium turf field, yard lines, goalposts & stadium floodlights
--   2. MyPlayerCard  -> 3D warm-lit 3-build athlete lineup in front of locker room backlighting
--   3. StoreCard     -> Tailored studio-lit GRIDIRON / GD jersey close-up artwork
--   4. SeasonPassCard-> Editorial royal-navy diagonal-striped "01" Season One artwork

local StarterGui = game:GetService("StarterGui")
local grid = StarterGui:WaitForChild("GridironUI"):WaitForChild("Root"):WaitForChild("Views"):WaitForChild("HubView"):WaitForChild("CardGrid")

local function mk(cls: string, parent: Instance, props: { [string]: any }): any
	local inst = Instance.new(cls)
	for k, v in pairs(props) do (inst :: any)[k] = v end
	inst.Parent = parent
	return inst
end
local function corner(p: Instance, px: number) mk("UICorner", p, { CornerRadius = UDim.new(0, px) }) end
local function stroke(p: Instance, hex: string, t: number, tr: number?)
	mk("UIStroke", p, { Color = Color3.fromHex(hex), Thickness = t, Transparency = tr or 0 })
end
local function part(parent: Instance, size: Vector3, cf: CFrame, hex: string, mat: Enum.Material?): Part
	return mk("Part", parent, {
		Size = size, CFrame = cf, Anchored = true, CanCollide = false, TopSurface = Enum.SurfaceType.Smooth,
		BottomSurface = Enum.SurfaceType.Smooth, Color = Color3.fromHex(hex), Material = mat or Enum.Material.SmoothPlastic,
	})
end
local function clearArt(card: Instance)
	for _, n in ipairs({ "CardViewport", "CardArt" }) do
		local old = card:FindFirstChild(n)
		if old then old:Destroy() end
	end
end

-- 1. PLAY NOW: 3D Stadium Turf, Yard Lines, Goalposts & Night Floodlights
local playCard = grid:FindFirstChild("PlayNowCard")
if playCard then
	clearArt(playCard)
	local vp = mk("ViewportFrame", playCard, {
		Name = "CardViewport", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
		LightColor = Color3.fromRGB(235, 248, 255), Ambient = Color3.fromRGB(140, 175, 195),
		LightDirection = Vector3.new(-0.3, -0.8, -0.5), ZIndex = 2,
	})
	vp:SetAttribute("CardSubject", "Stadium")
	local wm = mk("WorldModel", vp, { Name = "WorldModel" })
	-- Mowed turf stripes & yard lines
	for i = -5, 5 do
		part(wm, Vector3.new(44, 0.4, 4), CFrame.new(0, 0, i * 4), (i % 2 == 0) and "#166534" or "#15803D", Enum.Material.Grass)
		part(wm, Vector3.new(40, 0.44, 0.18), CFrame.new(0, 0.02, i * 4 - 2), "#E2E8F0")
	end
	part(wm, Vector3.new(44, 0.44, 6), CFrame.new(0, 0.02, -25), "#0F172A")
	-- Gold goalpost
	part(wm, Vector3.new(0.45, 5, 0.45), CFrame.new(0, 2.5, -26), "#FACC15", Enum.Material.Metal)
	part(wm, Vector3.new(8, 0.4, 0.4), CFrame.new(0, 5, -26), "#FACC15", Enum.Material.Metal)
	part(wm, Vector3.new(0.35, 9, 0.35), CFrame.new(-4, 9.5, -26), "#FACC15", Enum.Material.Metal)
	part(wm, Vector3.new(0.35, 9, 0.35), CFrame.new(4, 9.5, -26), "#FACC15", Enum.Material.Metal)
	-- Stadium stands & glowing floodlight towers
	for tier = 0, 3 do
		part(wm, Vector3.new(54, 1.4, 3), CFrame.new(0, 1.8 + tier * 2.1, -32 - tier * 2.8), (tier % 2 == 0) and "#1E293B" or "#0F172A")
	end
	for _, x in ipairs({ -16, 16 }) do
		part(wm, Vector3.new(0.9, 18, 0.9), CFrame.new(x, 9, -34), "#334155", Enum.Material.Metal)
		part(wm, Vector3.new(5.5, 2.2, 0.8), CFrame.new(x, 18.5, -33.5), "#FEF9C3", Enum.Material.Neon)
	end
	local cam = mk("Camera", vp, { Name = "ViewportCamera", FieldOfView = 46, CFrame = CFrame.lookAt(Vector3.new(-10, 6.2, 13), Vector3.new(2, 4.2, -24)) })
	vp.CurrentCamera = cam
end

-- 2. MYPLAYER: 3D Warm-Lit 3-Build Locker Lineup
local mpCard = grid:FindFirstChild("MyPlayerCard")
if mpCard then
	clearArt(mpCard)
	local vp = mk("ViewportFrame", mpCard, {
		Name = "CardViewport", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
		LightColor = Color3.fromRGB(255, 214, 138), Ambient = Color3.fromRGB(120, 88, 42),
		LightDirection = Vector3.new(0, -0.35, -0.9), ZIndex = 2,
	})
	vp:SetAttribute("CardSubject", "Lineup")
	local wm = mk("WorldModel", vp, { Name = "WorldModel" })
	part(wm, Vector3.new(24, 0.4, 14), CFrame.new(0, 0, 0), "#291C0E")
	part(wm, Vector3.new(22, 1.4, 2.2), CFrame.new(0, 0.9, -4.5), "#784917")
	part(wm, Vector3.new(22, 0.14, 0.25), CFrame.new(0, 1.65, -3.4), "#FACC15", Enum.Material.Neon)
	for _, slot in ipairs({ { -4.4, 0.92, "#9A7440" }, { 0, 1.04, "#C69754" }, { 4.4, 0.95, "#9A7440" } }) do
		local x, s, hex = slot[1], slot[2], slot[3]
		part(wm, Vector3.new(1.5 * s, 1.5 * s, 1.4 * s), CFrame.new(x, 5.7 * s, 0), hex)
		part(wm, Vector3.new(2.7 * s, 2.8 * s, 1.3 * s), CFrame.new(x, 3.6 * s, 0), hex)
		part(wm, Vector3.new(0.85 * s, 2.6 * s, 0.85 * s), CFrame.new(x - 1.85 * s, 3.55 * s, 0) * CFrame.Angles(0, 0, math.rad(7)), hex)
		part(wm, Vector3.new(0.85 * s, 2.6 * s, 0.85 * s), CFrame.new(x + 1.85 * s, 3.55 * s, 0) * CFrame.Angles(0, 0, math.rad(-7)), hex)
		part(wm, Vector3.new(1.05 * s, 2.5 * s, 1.05 * s), CFrame.new(x - 0.65 * s, 1.25 * s, 0), hex)
		part(wm, Vector3.new(1.05 * s, 2.5 * s, 1.05 * s), CFrame.new(x + 0.65 * s, 1.25 * s, 0), hex)
	end
	local cam = mk("Camera", vp, { Name = "ViewportCamera", FieldOfView = 38, CFrame = CFrame.lookAt(Vector3.new(0, 4.1, 12.2), Vector3.new(0, 3.8, 0)) })
	vp.CurrentCamera = cam
end

-- 3. STORE: Studio-Lit Tailored GRIDIRON / GD Jersey Close-Up
local storeCard = grid:FindFirstChild("StoreCard")
if storeCard then
	clearArt(storeCard)
	local art = mk("Frame", storeCard, { Name = "CardArt", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 2 })
	local jersey = mk("Frame", art, { Size = UDim2.new(0.86, 0, 1.06, 0), Position = UDim2.fromScale(0.5, 0.56), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.fromHex("#E2D5D0"), BorderSizePixel = 0 })
	corner(jersey, 28)
	mk("UIGradient", jersey, { Rotation = 105, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromHex("#F1E7E4")), ColorSequenceKeypoint.new(0.5, Color3.fromHex("#C9B3AE")), ColorSequenceKeypoint.new(1, Color3.fromHex("#7C5E5A")) }) })
	local collar = mk("Frame", jersey, { Size = UDim2.fromOffset(72, 34), Position = UDim2.new(0.5, 0, 0, -10), AnchorPoint = Vector2.new(0.5, 0), BackgroundColor3 = Color3.fromHex("#1F1216"), BorderSizePixel = 0 })
	corner(collar, 24); stroke(collar, "#FFFFFF", 3, 0.35)
	mk("TextLabel", jersey, { Size = UDim2.new(0.9, 0, 0, 38), Position = UDim2.fromScale(0.5, 0.36), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 28, Text = "GRIDIRON", TextColor3 = Color3.fromHex("#4C1D24") })
	mk("TextLabel", jersey, { Size = UDim2.new(0.9, 0, 0, 62), Position = UDim2.fromScale(0.5, 0.68), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 54, Text = "24", TextColor3 = Color3.fromHex("#4C1D24"), TextTransparency = 0.15 })
end

-- 4. SEASON PASS: Editorial Royal-Navy "01" Season One Artwork
local spCard = grid:FindFirstChild("SeasonPassCard")
if spCard then
	clearArt(spCard)
	local art = mk("Frame", spCard, { Name = "CardArt", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 2 })
	for i = -4, 6 do
		mk("Frame", art, { Size = UDim2.new(0, 14, 1.6, 0), Position = UDim2.new(0.14 * i + 0.2, 0, 0.5, 0), AnchorPoint = Vector2.new(0.5, 0.5), Rotation = 24, BackgroundColor3 = Color3.fromHex("#3B82F6"), BackgroundTransparency = 0.9, BorderSizePixel = 0 })
	end
	local num = mk("TextLabel", art, {
		Size = UDim2.fromScale(1.05, 0.95), Position = UDim2.fromScale(0.54, 0.44), AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextScaled = true, RichText = true,
		Text = "<i>01</i>", TextColor3 = Color3.fromHex("#1E3A8A"), TextTransparency = 0.25,
	})
	stroke(num, "#FACC15", 2.2, 0.32)
	mk("TextLabel", art, {
		Size = UDim2.new(1, 20, 0, 14), Position = UDim2.new(0.5, 0, 1, -12), AnchorPoint = Vector2.new(0.5, 1),
		BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 9, TextColor3 = Color3.fromHex("#93C5FD"),
		TextTransparency = 0.65, Text = "GRIDIRON // SEASON ONE // NIGHT SERIES // GRIDIRON",
	})
end

print("[f17_hub 05] Installed 4 distinct original Hub card subjects (Stadium, 3-Build Lineup, GD Jersey, Season 01).")

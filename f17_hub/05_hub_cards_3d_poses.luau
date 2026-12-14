-- f17_hub/05_hub_cards_3d_poses.luau
-- Idempotent patch: 4 distinct Gridiron Hub card subjects (Stadium, 3-Build Lineup, GD Jersey, Season 01).

local grid = game:GetService("StarterGui"):WaitForChild("GridironUI"):WaitForChild("Root"):WaitForChild("Views"):WaitForChild("HubView"):WaitForChild("CardGrid")

local function mk(c: string, p: Instance, pr: { [string]: any }): any
	local i = Instance.new(c); for k, v in pairs(pr) do (i :: any)[k] = v end; i.Parent = p; return i
end
local function corner(p: Instance, px: number) mk("UICorner", p, { CornerRadius = UDim.new(0, px) }) end
local function stroke(p: Instance, hex: string, t: number, tr: number?) mk("UIStroke", p, { Color = Color3.fromHex(hex), Thickness = t, Transparency = tr or 0 }) end
local function pt(p: Instance, s: Vector3, cf: CFrame, hex: string, m: Enum.Material?)
	return mk("Part", p, { Size = s, CFrame = cf, Anchored = true, CanCollide = false, TopSurface = Enum.SurfaceType.Smooth, BottomSurface = Enum.SurfaceType.Smooth, Color = Color3.fromHex(hex), Material = m or Enum.Material.SmoothPlastic })
end
local function clr(card: Instance)
	for _, n in ipairs({ "CardViewport", "CardArt" }) do local o = card:FindFirstChild(n); if o then o:Destroy() end end
end

local playCard = grid:FindFirstChild("PlayNowCard")
if playCard then
	clr(playCard)
	local vp = mk("ViewportFrame", playCard, { Name = "CardViewport", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, LightColor = Color3.fromRGB(235, 248, 255), Ambient = Color3.fromRGB(140, 175, 195), LightDirection = Vector3.new(-0.3, -0.8, -0.5), ZIndex = 2 })
	local wm = mk("WorldModel", vp, { Name = "WorldModel" })
	for i = -5, 5 do
		pt(wm, Vector3.new(44, 0.4, 4), CFrame.new(0, 0, i * 4), (i % 2 == 0) and "#166534" or "#15803D", Enum.Material.Grass)
		pt(wm, Vector3.new(40, 0.44, 0.18), CFrame.new(0, 0.02, i * 4 - 2), "#E2E8F0")
	end
	pt(wm, Vector3.new(44, 0.44, 6), CFrame.new(0, 0.02, -25), "#0F172A")
	pt(wm, Vector3.new(0.45, 5, 0.45), CFrame.new(0, 2.5, -26), "#FACC15", Enum.Material.Metal)
	pt(wm, Vector3.new(8, 0.4, 0.4), CFrame.new(0, 5, -26), "#FACC15", Enum.Material.Metal)
	pt(wm, Vector3.new(0.35, 9, 0.35), CFrame.new(-4, 9.5, -26), "#FACC15", Enum.Material.Metal)
	pt(wm, Vector3.new(0.35, 9, 0.35), CFrame.new(4, 9.5, -26), "#FACC15", Enum.Material.Metal)
	for t = 0, 3 do pt(wm, Vector3.new(54, 1.4, 3), CFrame.new(0, 1.8 + t * 2.1, -32 - t * 2.8), (t % 2 == 0) and "#1E293B" or "#0F172A") end
	for _, x in ipairs({ -16, 16 }) do
		pt(wm, Vector3.new(0.9, 18, 0.9), CFrame.new(x, 9, -34), "#334155", Enum.Material.Metal)
		pt(wm, Vector3.new(5.5, 2.2, 0.8), CFrame.new(x, 18.5, -33.5), "#FEF9C3", Enum.Material.Neon)
	end
	vp.CurrentCamera = mk("Camera", vp, { Name = "ViewportCamera", FieldOfView = 46, CFrame = CFrame.lookAt(Vector3.new(-10, 6.2, 13), Vector3.new(2, 4.2, -24)) })
end

local mpCard = grid:FindFirstChild("MyPlayerCard")
if mpCard then
	clr(mpCard)
	local vp = mk("ViewportFrame", mpCard, { Name = "CardViewport", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, LightColor = Color3.fromRGB(255, 214, 138), Ambient = Color3.fromRGB(120, 88, 42), LightDirection = Vector3.new(0, -0.35, -0.9), ZIndex = 2 })
	local wm = mk("WorldModel", vp, { Name = "WorldModel" })
	pt(wm, Vector3.new(24, 0.4, 14), CFrame.new(0, 0, 0), "#291C0E")
	pt(wm, Vector3.new(22, 1.4, 2.2), CFrame.new(0, 0.9, -4.5), "#784917")
	pt(wm, Vector3.new(22, 0.14, 0.25), CFrame.new(0, 1.65, -3.4), "#FACC15", Enum.Material.Neon)
	for _, sl in ipairs({ { -4.4, 0.92, "#9A7440" }, { 0, 1.04, "#C69754" }, { 4.4, 0.95, "#9A7440" } }) do
		local x, s, h = sl[1], sl[2], sl[3]
		pt(wm, Vector3.new(1.5 * s, 1.5 * s, 1.4 * s), CFrame.new(x, 5.7 * s, 0), h)
		pt(wm, Vector3.new(2.7 * s, 2.8 * s, 1.3 * s), CFrame.new(x, 3.6 * s, 0), h)
		pt(wm, Vector3.new(0.85 * s, 2.6 * s, 0.85 * s), CFrame.new(x - 1.85 * s, 3.55 * s, 0) * CFrame.Angles(0, 0, math.rad(7)), h)
		pt(wm, Vector3.new(0.85 * s, 2.6 * s, 0.85 * s), CFrame.new(x + 1.85 * s, 3.55 * s, 0) * CFrame.Angles(0, 0, math.rad(-7)), h)
		pt(wm, Vector3.new(1.05 * s, 2.5 * s, 1.05 * s), CFrame.new(x - 0.65 * s, 1.25 * s, 0), h)
		pt(wm, Vector3.new(1.05 * s, 2.5 * s, 1.05 * s), CFrame.new(x + 0.65 * s, 1.25 * s, 0), h)
	end
	vp.CurrentCamera = mk("Camera", vp, { Name = "ViewportCamera", FieldOfView = 38, CFrame = CFrame.lookAt(Vector3.new(0, 4.1, 12.2), Vector3.new(0, 3.8, 0)) })
end

local storeCard = grid:FindFirstChild("StoreCard")
if storeCard then
	clr(storeCard)
	local art = mk("Frame", storeCard, { Name = "CardArt", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 2 })
	local j = mk("Frame", art, { Size = UDim2.new(0.86, 0, 1.06, 0), Position = UDim2.fromScale(0.5, 0.56), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.fromHex("#E2D5D0"), BorderSizePixel = 0 })
	corner(j, 28)
	mk("UIGradient", j, { Rotation = 105, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromHex("#F1E7E4")), ColorSequenceKeypoint.new(0.5, Color3.fromHex("#C9B3AE")), ColorSequenceKeypoint.new(1, Color3.fromHex("#7C5E5A")) }) })
	local col = mk("Frame", j, { Size = UDim2.fromOffset(72, 34), Position = UDim2.new(0.5, 0, 0, -10), AnchorPoint = Vector2.new(0.5, 0), BackgroundColor3 = Color3.fromHex("#1F1216"), BorderSizePixel = 0 })
	corner(col, 24); stroke(col, "#FFFFFF", 3, 0.35)
	mk("TextLabel", j, { Size = UDim2.new(0.9, 0, 0, 38), Position = UDim2.fromScale(0.5, 0.36), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 28, Text = "GRIDIRON", TextColor3 = Color3.fromHex("#4C1D24") })
	mk("TextLabel", j, { Size = UDim2.new(0.9, 0, 0, 62), Position = UDim2.fromScale(0.5, 0.68), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 54, Text = "24", TextColor3 = Color3.fromHex("#4C1D24"), TextTransparency = 0.15 })
end

local spCard = grid:FindFirstChild("SeasonPassCard")
if spCard then
	clr(spCard)
	local art = mk("Frame", spCard, { Name = "CardArt", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 2 })
	for i = -4, 6 do mk("Frame", art, { Size = UDim2.new(0, 14, 1.6, 0), Position = UDim2.new(0.14 * i + 0.2, 0, 0.5, 0), AnchorPoint = Vector2.new(0.5, 0.5), Rotation = 24, BackgroundColor3 = Color3.fromHex("#3B82F6"), BackgroundTransparency = 0.9, BorderSizePixel = 0 }) end
	local num = mk("TextLabel", art, { Size = UDim2.fromScale(1.05, 0.95), Position = UDim2.fromScale(0.54, 0.44), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextScaled = true, RichText = true, Text = "<i>01</i>", TextColor3 = Color3.fromHex("#1E3A8A"), TextTransparency = 0.25 })
	stroke(num, "#FACC15", 2.2, 0.32)
	mk("TextLabel", art, { Size = UDim2.new(1, 20, 0, 14), Position = UDim2.new(0.5, 0, 1, -12), AnchorPoint = Vector2.new(0.5, 1), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 9, TextColor3 = Color3.fromHex("#93C5FD"), TextTransparency = 0.65, Text = "GRIDIRON // SEASON ONE // NIGHT SERIES // GRIDIRON" })
end

print("[f17_hub 05] Installed 4 distinct original Hub card subjects (<8KB).")

-- f17_hub/05_hub_cards_3d_poses.luau
-- 4 crisp Home card subjects: Twilight Stadium, 3-Bay Locker Lineup (smooth rounded), GD Jersey, Season 01.

local grid = game:GetService("StarterGui"):WaitForChild("GridironUI"):WaitForChild("Root"):WaitForChild("Views"):WaitForChild("HubView"):WaitForChild("CardGrid")
local C3, U2, V2, V3, CF = Color3.fromHex, UDim2.new, Vector2.new, Vector3.new, CFrame.new
local function mk(c: string, p: Instance, pr: { [string]: any }): any
	local i = Instance.new(c); for k, v in pairs(pr) do (i :: any)[k] = v end; i.Parent = p; return i
end
local function cr(p: Instance, px: number) mk("UICorner", p, { CornerRadius = UDim.new(0, px) }) end
local function st(p: Instance, hex: string, t: number, tr: number?)
	mk("UIStroke", p, { Color = C3(hex), Thickness = t, Transparency = tr or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
end
local function pt(p: Instance, s: Vector3, cf: CFrame, hex: string, m: Enum.Material?)
	return mk("Part", p, { Size = s, CFrame = cf, Anchored = true, CanCollide = false, Color = C3(hex), Material = m or Enum.Material.SmoothPlastic })
end
local function clr(c: Instance)
	for _, n in ipairs({ "CardViewport", "CardArt" }) do local o = c:FindFirstChild(n); if o then o:Destroy() end end
end

local playCard = grid:FindFirstChild("PlayNowCard")
if playCard then
	clr(playCard)
	local art = mk("Frame", playCard, { Name = "CardArt", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 2 })
	local sky = mk("Frame", art, { Size = U2(1, 0, 0.58, 0), BackgroundColor3 = C3("#FFFFFF"), BorderSizePixel = 0 })
	mk("UIGradient", sky, { Rotation = 90, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, C3("#1D4E89")), ColorSequenceKeypoint.new(0.65, C3("#2563EB")), ColorSequenceKeypoint.new(1, C3("#14532D")) }) })
	for _, gx in ipairs({ 0.24, 0.78 }) do
		local g = mk("Frame", art, { Size = UDim2.fromOffset(92, 92), Position = UDim2.fromScale(gx, 0.22), AnchorPoint = V2(0.5, 0.5), BackgroundColor3 = C3("#FEF08A"), BackgroundTransparency = 0.62, BorderSizePixel = 0 })
		cr(g, 46)
		cr(mk("Frame", g, { Size = UDim2.fromOffset(24, 10), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = V2(0.5, 0.5), BackgroundColor3 = C3("#FFFFFF"), BackgroundTransparency = 0.15, BorderSizePixel = 0 }), 5)
	end
	local vp = mk("ViewportFrame", playCard, { Name = "CardViewport", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, LightColor = Color3.fromRGB(255, 255, 245), Ambient = Color3.fromRGB(185, 225, 205), LightDirection = V3(-0.2, -0.9, -0.4), ZIndex = 3 })
	local wm = mk("WorldModel", vp, { Name = "WorldModel" })
	for i = -5, 5 do
		pt(wm, V3(48, 0.4, 4), CF(0, 0, i * 4), (i % 2 == 0) and "#22C55E" or "#16A34A", Enum.Material.Grass)
		pt(wm, V3(42, 0.44, 0.24), CF(0, 0.03, i * 4 - 2), "#F8FAFC")
	end
	pt(wm, V3(48, 0.44, 5), CF(0, 0.03, -24.5), "#1E3A8A")
	pt(wm, V3(0.45, 4.5, 0.45), CF(0, 2.25, -26), "#FACC15", Enum.Material.Metal)
	pt(wm, V3(7.6, 0.4, 0.4), CF(0, 4.5, -26), "#FACC15", Enum.Material.Metal)
	pt(wm, V3(0.34, 8, 0.34), CF(-3.8, 8.5, -26), "#FACC15", Enum.Material.Metal)
	pt(wm, V3(0.34, 8, 0.34), CF(3.8, 8.5, -26), "#FACC15", Enum.Material.Metal)
	for t = 0, 3 do
		local c = (t % 2 == 0) and "#334155" or "#1E293B"
		pt(wm, V3(58, 1.3, 2.6), CF(0, 1.6 + t * 1.9, -30 - t * 2.5), c)
		pt(wm, V3(2.6, 1.3, 44), CF(-25 - t * 2.2, 1.6 + t * 1.8, -8), c)
		pt(wm, V3(2.6, 1.3, 44), CF(25 + t * 2.2, 1.6 + t * 1.8, -8), c)
	end
	vp.CurrentCamera = mk("Camera", vp, { Name = "ViewportCamera", FieldOfView = 48, CFrame = CFrame.lookAt(V3(-7, 8.5, 15), V3(1, 2.2, -16)) })
end

local mpCard = grid:FindFirstChild("MyPlayerCard")
if mpCard then
	clr(mpCard)
	local art = mk("Frame", mpCard, { Name = "CardArt", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 2 })
	cr(mk("Frame", art, { Size = U2(0.86, 0, 0, 3), Position = UDim2.fromScale(0.5, 0.72), AnchorPoint = V2(0.5, 0.5), BackgroundColor3 = C3("#FACC15"), BackgroundTransparency = 0.25, BorderSizePixel = 0 }), 2)
	for _, sl in ipairs({ { 0.24, 0.88, "#B47B32", "QB" }, { 0.50, 1.0, "#EAB308", "WR" }, { 0.76, 0.88, "#B47B32", "DB" } }) do
		local x, sc, hex, tag = sl[1], sl[2], sl[3], sl[4]
		local bay = mk("Frame", art, { Size = U2(0.24, 0, 0.64, 0), Position = UDim2.fromScale(x, 0.42), AnchorPoint = V2(0.5, 0.5), BackgroundColor3 = C3("#2A1B0D"), BackgroundTransparency = 0.35, BorderSizePixel = 0 })
		cr(bay, 14); st(bay, hex, 1.2, 0.55)
		local hd = mk("Frame", bay, { Size = UDim2.fromOffset(math.floor(26 * sc), math.floor(26 * sc)), Position = UDim2.fromScale(0.5, 0.28), AnchorPoint = V2(0.5, 0.5), BackgroundColor3 = C3(hex), BackgroundTransparency = 0.12, BorderSizePixel = 0 })
		cr(hd, 16)
		cr(mk("Frame", hd, { Size = U2(0.68, 0, 0.28, 0), Position = UDim2.fromScale(0.5, 0.52), AnchorPoint = V2(0.5, 0.5), BackgroundColor3 = C3("#1A120A"), BorderSizePixel = 0 }), 4)
		local trs = mk("Frame", bay, { Size = U2(0.76 * sc, 0, 0.44 * sc, 0), Position = UDim2.fromScale(0.5, 0.66), AnchorPoint = V2(0.5, 0.5), BackgroundColor3 = C3(hex), BackgroundTransparency = 0.16, BorderSizePixel = 0 })
		cr(trs, 18)
		mk("TextLabel", trs, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 11, Text = tag, TextColor3 = C3("#1A120A") })
	end
end

local storeCard = grid:FindFirstChild("StoreCard")
if storeCard then
	clr(storeCard)
	local art = mk("Frame", storeCard, { Name = "CardArt", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 2 })
	local j = mk("Frame", art, { Size = U2(0.84, 0, 1.04, 0), Position = UDim2.fromScale(0.5, 0.56), AnchorPoint = V2(0.5, 0.5), BackgroundColor3 = C3("#E2D5D0"), BorderSizePixel = 0 })
	cr(j, 28)
	mk("UIGradient", j, { Rotation = 105, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, C3("#F5ECE9")), ColorSequenceKeypoint.new(0.5, C3("#C9B3AE")), ColorSequenceKeypoint.new(1, C3("#7C5E5A")) }) })
	local col = mk("Frame", j, { Size = UDim2.fromOffset(72, 34), Position = U2(0.5, 0, 0, -10), AnchorPoint = V2(0.5, 0), BackgroundColor3 = C3("#1F1216"), BorderSizePixel = 0 })
	cr(col, 24); st(col, "#FFFFFF", 3, 0.35)
	mk("TextLabel", j, { Size = U2(0.9, 0, 0, 34), Position = UDim2.fromScale(0.5, 0.34), AnchorPoint = V2(0.5, 0.5), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 26, Text = "GRIDIRON", TextColor3 = C3("#4C1D24") })
	mk("TextLabel", j, { Size = U2(0.9, 0, 0, 58), Position = UDim2.fromScale(0.5, 0.64), AnchorPoint = V2(0.5, 0.5), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 50, Text = "24", TextColor3 = C3("#4C1D24"), TextTransparency = 0.12 })
end

local spCard = grid:FindFirstChild("SeasonPassCard")
if spCard then
	clr(spCard)
	local art = mk("Frame", spCard, { Name = "CardArt", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 2 })
	for i = -4, 6 do mk("Frame", art, { Size = U2(0, 14, 1.6, 0), Position = U2(0.14 * i + 0.2, 0, 0.5, 0), AnchorPoint = V2(0.5, 0.5), Rotation = 24, BackgroundColor3 = C3("#3B82F6"), BackgroundTransparency = 0.9, BorderSizePixel = 0 }) end
	local num = mk("TextLabel", art, { Size = UDim2.fromScale(1.05, 0.95), Position = UDim2.fromScale(0.54, 0.44), AnchorPoint = V2(0.5, 0.5), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextScaled = true, RichText = true, Text = "<i>01</i>", TextColor3 = C3("#1E3A8A"), TextTransparency = 0.25 })
	mk("UIStroke", num, { Color = C3("#FACC15"), Thickness = 2.2, Transparency = 0.32 })
	mk("TextLabel", art, { Size = U2(1, 20, 0, 14), Position = U2(0.5, 0, 1, -12), AnchorPoint = V2(0.5, 1), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 9, TextColor3 = C3("#93C5FD"), TextTransparency = 0.65, Text = "GRIDIRON // SEASON ONE // NIGHT SERIES // GRIDIRON" })
end

print("[f17_hub 05] Installed crisp Home card art (<8KB).")

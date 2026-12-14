-- f17_hub/05_hub_cards_3d_poses.luau
local grid = game:GetService("StarterGui"):WaitForChild("GridironUI"):WaitForChild("Root"):WaitForChild("Views"):WaitForChild("HubView"):WaitForChild("CardGrid")
local C3, U2, US, UO, V2, V3, CF = Color3.fromHex, UDim2.new, UDim2.fromScale, UDim2.fromOffset, Vector2.new, Vector3.new, CFrame.new
local CS, CK, NS, NK, GB = ColorSequence.new, ColorSequenceKeypoint.new, NumberSequence.new, NumberSequenceKeypoint.new, Enum.Font.GothamBlack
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
local function clr(c: Instance) for _, n in ipairs({ "CardViewport", "CardArt" }) do local o = c:FindFirstChild(n); if o then o:Destroy() end end end
local function artF(c: Instance) return mk("Frame", c, { Name = "CardArt", Size = US(1, 1), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 2 }) end

local pc = grid:FindFirstChild("PlayNowCard")
if pc then
	clr(pc); local art = artF(pc)
	local sky = mk("Frame", art, { Size = U2(1, 0, 0.56, 0), BackgroundColor3 = C3("#FFFFFF"), BorderSizePixel = 0 })
	mk("UIGradient", sky, { Rotation = 90, Color = CS({ CK(0, C3("#0F2952")), CK(0.55, C3("#1D4ED8")), CK(1, C3("#0F5132")) }) })
	for _, b in ipairs({ { 0.22, 18 }, { 0.78, -18 } }) do
		local bm = mk("Frame", art, { Size = U2(0, 42, 0.92, 0), Position = US(b[1], 0.36), AnchorPoint = V2(0.5, 0.5), Rotation = b[2], BackgroundColor3 = C3("#FEF9C3"), BackgroundTransparency = 0.84, BorderSizePixel = 0 })
		mk("UIGradient", bm, { Rotation = 90, Transparency = NS({ NK(0, 0.18), NK(1, 1) }) })
		cr(mk("Frame", art, { Size = UO(22, 5), Position = US(b[1], 0.13), AnchorPoint = V2(0.5, 0.5), BackgroundColor3 = C3("#FFFFFF"), BackgroundTransparency = 0.06, BorderSizePixel = 0 }), 3)
	end
	local vp = mk("ViewportFrame", pc, { Name = "CardViewport", Size = US(1, 1), BackgroundTransparency = 1, LightColor = Color3.fromRGB(255, 255, 245), Ambient = Color3.fromRGB(190, 232, 212), LightDirection = V3(-0.2, -0.9, -0.4), ZIndex = 3 })
	local wm = mk("WorldModel", vp, { Name = "WorldModel" })
	for i = -5, 5 do
		pt(wm, V3(48, 0.4, 4), CF(0, 0, i * 4), (i % 2 == 0) and "#22C55E" or "#15803D", Enum.Material.Grass)
		pt(wm, V3(42, 0.44, 0.24), CF(0, 0.03, i * 4 - 2), "#F8FAFC")
	end
	pt(wm, V3(48, 0.44, 5), CF(0, 0.03, -24.5), "#1E3A8A")
	pt(wm, V3(0.45, 4.5, 0.45), CF(0, 2.25, -26), "#FACC15", Enum.Material.Metal)
	pt(wm, V3(7.6, 0.4, 0.4), CF(0, 4.5, -26), "#FACC15", Enum.Material.Metal)
	pt(wm, V3(0.34, 8, 0.34), CF(-3.8, 8.5, -26), "#FACC15", Enum.Material.Metal)
	pt(wm, V3(0.34, 8, 0.34), CF(3.8, 8.5, -26), "#FACC15", Enum.Material.Metal)
	pt(wm, V3(54, 0.7, 0.4), CF(0, 5.1, -28.8), "#38BDF8", Enum.Material.Neon)
	for t = 0, 3 do
		local c = (t % 2 == 0) and "#334155" or "#1E293B"
		pt(wm, V3(58, 1.3, 2.6), CF(0, 1.6 + t * 1.9, -30 - t * 2.5), c)
		pt(wm, V3(2.6, 1.3, 44), CF(-25 - t * 2.2, 1.6 + t * 1.8, -8), c)
		pt(wm, V3(2.6, 1.3, 44), CF(25 + t * 2.2, 1.6 + t * 1.8, -8), c)
	end
	vp.CurrentCamera = mk("Camera", vp, { Name = "ViewportCamera", FieldOfView = 48, CFrame = CFrame.lookAt(V3(-7, 8.5, 15), V3(1, 2.2, -16)) })
end

local mp = grid:FindFirstChild("MyPlayerCard")
if mp then
	clr(mp); local art = artF(mp)
	cr(mk("Frame", art, { Size = US(0.55, 0.75), Position = US(0.5, 0.36), AnchorPoint = V2(0.5, 0.5), BackgroundColor3 = C3("#FACC15"), BackgroundTransparency = 0.88, BorderSizePixel = 0 }), 60)
	cr(mk("Frame", art, { Size = U2(0.86, 0, 0, 3), Position = US(0.5, 0.72), AnchorPoint = V2(0.5, 0.5), BackgroundColor3 = C3("#FACC15"), BackgroundTransparency = 0.2, BorderSizePixel = 0 }), 2)
	for _, sl in ipairs({ { 0.23, 0.86, "#B47B32", "QB", false }, { 0.50, 1.0, "#FACC15", "WR", true }, { 0.77, 0.86, "#B47B32", "DB", false } }) do
		local x, sc, hex, tag, hero = sl[1], sl[2], sl[3], sl[4], sl[5]
		local bay = mk("Frame", art, { Size = US(0.24, hero and 0.66 or 0.60), Position = US(x, hero and 0.40 or 0.43), AnchorPoint = V2(0.5, 0.5), BackgroundColor3 = C3("#2A1B0D"), BackgroundTransparency = hero and 0.22 or 0.42, BorderSizePixel = 0 })
		cr(bay, 14); st(bay, hex, hero and 1.5 or 1.1, hero and 0.28 or 0.6)
		local hd = mk("Frame", bay, { Size = UO(math.floor(26 * sc), math.floor(26 * sc)), Position = US(0.5, 0.27), AnchorPoint = V2(0.5, 0.5), BackgroundColor3 = C3(hex), BackgroundTransparency = 0.08, BorderSizePixel = 0 })
		cr(hd, 16)
		cr(mk("Frame", hd, { Size = US(0.68, 0.26), Position = US(0.5, 0.52), AnchorPoint = V2(0.5, 0.5), BackgroundColor3 = C3("#140D07"), BorderSizePixel = 0 }), 4)
		local trs = mk("Frame", bay, { Size = US(0.78 * sc, 0.44 * sc), Position = US(0.5, 0.66), AnchorPoint = V2(0.5, 0.5), BackgroundColor3 = C3(hex), BackgroundTransparency = 0.12, BorderSizePixel = 0 })
		cr(trs, 18)
		mk("TextLabel", trs, { Size = US(1, 1), BackgroundTransparency = 1, Font = GB, TextSize = 11, Text = tag, TextColor3 = C3("#140D07") })
	end
end

local scard = grid:FindFirstChild("StoreCard")
if scard then
	clr(scard); local art = artF(scard)
	local j = mk("Frame", art, { Size = US(0.82, 0.84), Position = US(0.5, 0.68), AnchorPoint = V2(0.5, 0.5), BackgroundColor3 = C3("#E2D5D0"), BorderSizePixel = 0 })
	cr(j, 24); st(j, "#FFF1F2", 1.1, 0.65)
	mk("UIGradient", j, { Rotation = 108, Color = CS({ CK(0, C3("#F8F1EE")), CK(0.48, C3("#D4BEB8")), CK(1, C3("#7A5954")) }) })
	for _, sx in ipairs({ 0.06, 0.94 }) do
		cr(mk("Frame", j, { Size = US(0.05, 0.34), Position = US(sx, 0.44), AnchorPoint = V2(0.5, 0.5), BackgroundColor3 = C3("#881337"), BackgroundTransparency = 0.18, BorderSizePixel = 0 }), 4)
	end
	mk("TextLabel", j, { Size = U2(0.86, 0, 0, 28), Position = US(0.5, 0.25), AnchorPoint = V2(0.5, 0.5), BackgroundTransparency = 1, Font = GB, TextSize = 22, Text = "GRIDIRON", TextColor3 = C3("#4C1D24") })
	local n24 = mk("TextLabel", j, { Size = U2(0.86, 0, 0, 56), Position = US(0.5, 0.57), AnchorPoint = V2(0.5, 0.5), BackgroundTransparency = 1, Font = GB, TextSize = 48, Text = "24", TextColor3 = C3("#4C1D24"), TextTransparency = 0.08 })
	mk("UIStroke", n24, { Color = C3("#F8F1EE"), Thickness = 1.4, Transparency = 0.5 })
end

local sp = grid:FindFirstChild("SeasonPassCard")
if sp then
	clr(sp); local art = artF(sp)
	for i = -4, 6 do mk("Frame", art, { Size = U2(0, 14, 1.6, 0), Position = U2(0.14 * i + 0.2, 0, 0.5, 0), AnchorPoint = V2(0.5, 0.5), Rotation = 24, BackgroundColor3 = C3("#60A5FA"), BackgroundTransparency = 0.88, BorderSizePixel = 0 }) end
	local num = mk("TextLabel", art, { Size = US(1.02, 0.92), Position = US(0.55, 0.43), AnchorPoint = V2(0.5, 0.5), BackgroundTransparency = 1, Font = GB, TextScaled = true, RichText = true, Text = "<i>01</i>", TextColor3 = C3("#1E40AF"), TextTransparency = 0.18 })
	mk("UIStroke", num, { Color = C3("#FACC15"), Thickness = 2.4, Transparency = 0.22 })
	mk("UIGradient", num, { Rotation = 90, Color = CS(C3("#3B82F6"), C3("#0F172A")) })
	mk("TextLabel", art, { Size = U2(1, 20, 0, 14), Position = U2(0.5, 0, 1, -10), AnchorPoint = V2(0.5, 1), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 9, TextColor3 = C3("#93C5FD"), TextTransparency = 0.58, Text = "GRIDIRON // SEASON ONE // NIGHT SERIES" })
end

print("[f17_hub 05] OK")

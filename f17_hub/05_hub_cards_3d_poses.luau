-- f17_hub/05_hub_cards_3d_poses.luau
local grid = game:GetService("StarterGui"):WaitForChild("GridironUI"):WaitForChild("Root"):WaitForChild("Views"):WaitForChild("HubView"):WaitForChild("CardGrid")
local C3, RGB, U2, US, UO, V2, V3, CF, CA, RD = Color3.fromHex, Color3.fromRGB, UDim2.new, UDim2.fromScale, UDim2.fromOffset, Vector2.new, Vector3.new, CFrame.new, CFrame.Angles, math.rad
local CS, CK, NS, NK, GB, M, SH = ColorSequence.new, ColorSequenceKeypoint.new, NumberSequence.new, NumberSequenceKeypoint.new, Enum.Font.GothamBlack, Enum.Material, Enum.PartType
local function mk(c: string, p: Instance, pr: { [string]: any }): any
	local i = Instance.new(c); for k, v in pairs(pr) do (i :: any)[k] = v end; i.Parent = p; return i
end
local function cr(p: Instance, px: number) mk("UICorner", p, { CornerRadius = UDim.new(0, px) }); return p end
local function fr(p: Instance, sz: UDim2, pos: UDim2, hex: string, tr: number?, rot: number?)
	return mk("Frame", p, { Size = sz, Position = pos, AnchorPoint = V2(0.5, 0.5), Rotation = rot or 0, BackgroundColor3 = C3(hex), BackgroundTransparency = tr or 0, BorderSizePixel = 0 })
end
local function pt(p: Instance, s: Vector3, cf: CFrame, hex: string, m: Enum.Material?, sh: Enum.PartType?)
	return mk("Part", p, { Size = s, CFrame = cf, Anchored = true, CanCollide = false, Color = C3(hex), Material = m or M.SmoothPlastic, Shape = sh or SH.Block })
end
local function setup(c: Instance, amb: Color3?, lc: Color3?, ld: Vector3?)
	for _, n in ipairs({ "CardViewport", "CardArt" }) do local o = c:FindFirstChild(n); if o then o:Destroy() end end
	local art = mk("Frame", c, { Name = "CardArt", Size = US(1, 1), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 2 })
	if not amb then return art, nil, nil end
	local vp = mk("ViewportFrame", c, { Name = "CardViewport", Size = US(1, 1), BackgroundTransparency = 1, Ambient = amb, LightColor = lc, LightDirection = ld, ZIndex = 3 })
	return art, vp, mk("WorldModel", vp, { Name = "WorldModel" })
end
local function setCam(vp: ViewportFrame, fov: number, eye: Vector3, lk: Vector3)
	vp.CurrentCamera = mk("Camera", vp, { Name = "ViewportCamera", FieldOfView = fov, CFrame = CFrame.lookAt(eye, lk) })
end

-- 1. PLAY NOW: Stadium + Foreground Football
local pc = grid:FindFirstChild("PlayNowCard")
if pc then
	local art, vp, wm = setup(pc, RGB(185, 230, 208), RGB(255, 255, 245), V3(-0.2, -0.9, -0.4))
	mk("UIGradient", mk("Frame", art, { Size = U2(1, 0, 0.56, 0), BackgroundColor3 = C3("#FFFFFF"), BorderSizePixel = 0 }), { Rotation = 90, Color = CS({ CK(0, C3("#071525")), CK(0.55, C3("#143D2C")), CK(1, C3("#0B2A1E")) }) })
	for _, b in ipairs({ { 0.22, 18 }, { 0.78, -18 } }) do
		mk("UIGradient", fr(art, U2(0, 40, 0.9, 0), US(b[1], 0.36), "#FEF9C3", 0.84, b[2]), { Rotation = 90, Transparency = NS({ NK(0, 0.18), NK(1, 1) }) })
		cr(fr(art, UO(22, 5), US(b[1], 0.13), "#FFFFFF", 0.06), 3)
	end
	for i = -5, 5 do
		pt(wm, V3(48, 0.4, 4), CF(0, 0, i * 4), (i % 2 == 0) and "#22C55E" or "#15803D", M.Grass)
		pt(wm, V3(42, 0.44, 0.24), CF(0, 0.03, i * 4 - 2), "#F8FAFC")
	end
	pt(wm, V3(48, 0.44, 5), CF(0, 0.03, -24.5), "#14532D")
	for _, g in ipairs({ { V3(0.45, 4.5, 0.45), CF(0, 2.25, -26) }, { V3(7.6, 0.4, 0.4), CF(0, 4.5, -26) }, { V3(0.34, 8, 0.34), CF(-3.8, 8.5, -26) }, { V3(0.34, 8, 0.34), CF(3.8, 8.5, -26) } }) do pt(wm, g[1], g[2], "#FACC15", M.Metal) end
	pt(wm, V3(54, 0.7, 0.4), CF(0, 5.1, -28.8), "#22C55E", M.Neon)
	for t = 0, 3 do
		local c = (t % 2 == 0) and "#334155" or "#1E293B"
		pt(wm, V3(58, 1.3, 2.6), CF(0, 1.6 + t * 1.9, -30 - t * 2.5), c)
		for _, sx in ipairs({ -1, 1 }) do pt(wm, V3(2.6, 1.3, 44), CF(sx * (25 + t * 2.2), 1.6 + t * 1.8, -8), c) end
	end
	local bc = CF(2.4, 1.15, 7.6) * CA(0, RD(-26), RD(12))
	mk("SpecialMesh", pt(wm, V3(3.1, 1.85, 1.85), bc, "#8B4513", M.Leather, SH.Ball), { MeshType = Enum.MeshType.Sphere, Scale = V3(1, 0.62, 0.62) })
	for _, ox in ipairs({ -0.85, 0.85 }) do pt(wm, V3(0.16, 1.12, 1.12), bc * CF(ox, 0, 0), "#FFFFFF", M.SmoothPlastic, SH.Cylinder) end
	pt(wm, V3(0.95, 0.08, 0.1), bc * CF(0, 0.6, 0), "#FFFFFF")
	for l = -2, 2 do pt(wm, V3(0.08, 0.09, 0.34), bc * CF(l * 0.2, 0.61, 0), "#FFFFFF") end
	setCam(vp, 46, V3(-6.2, 7.2, 15.6), V3(1.2, 1.8, -8))
end

-- 2. MYPLAYER: Locker Bench + Shoulder Pads + Helmet
local mp = grid:FindFirstChild("MyPlayerCard")
if mp then
	local art, vp, wm = setup(mp, RGB(220, 195, 155), RGB(255, 244, 214), V3(-0.3, -0.9, -0.5))
	cr(fr(art, US(0.7, 0.6), US(0.5, 0.37), "#FACC15", 0.88), 80)
	pt(wm, V3(16, 10, 0.5), CF(0, 4.5, -4.5), "#1E1B18", M.Metal)
	for _, lx in ipairs({ -5.5, 0, 5.5 }) do pt(wm, V3(0.35, 10, 3.2), CF(lx, 4.5, -3), "#2D241C", M.Wood) end
	pt(wm, V3(15.5, 0.22, 0.3), CF(0, 8.2, -3.5), "#FACC15", M.Neon)
	pt(wm, V3(12.5, 0.55, 3.2), CF(0, 1.4, 0), "#78492A", M.WoodPlanks)
	for _, bx in ipairs({ -4.8, 4.8 }) do pt(wm, V3(0.45, 1.4, 2.4), CF(bx, 0.7, 0), "#334155", M.Metal) end
	local spc = CF(-1.6, 2.5, -0.1) * CA(0, RD(14), 0)
	pt(wm, V3(4.6, 0.9, 2.2), spc, "#E2E8F0")
	for _, s in ipairs({ -1, 1 }) do pt(wm, V3(1.5, 0.75, 2.1), spc * CF(s * 2.1, -0.25, 0) * CA(0, 0, RD(-s * 28)), "#F8FAFC") end
	pt(wm, V3(1.9, 0.95, 1.4), spc * CF(0, 0.15, 0), "#0F172A")
	pt(wm, V3(4.2, 0.22, 0.35), spc * CF(0, 0.45, 0.75), "#FACC15")
	local hc = CF(2.8, 2.65, 0.2) * CA(0, RD(-24), 0)
	pt(wm, V3(2.1, 2.1, 2.1), hc, "#182030", M.Metal, SH.Ball)
	pt(wm, V3(0.32, 2.12, 2.12), hc, "#FACC15", M.SmoothPlastic, SH.Ball)
	for _, fy in ipairs({ -0.2, -0.55 }) do pt(wm, V3(1.35, 0.16, 0.68), hc * CF(0, fy, 1.08), "#E2E8F0", M.Metal) end
	setCam(vp, 42, V3(0.8, 4.4, 9.8), V3(0.2, 2.4, -0.5))
end

-- 3. STORE: Pro Football Cleats
local scard = grid:FindFirstChild("StoreCard")
if scard then
	local art, vp, wm = setup(scard, RGB(210, 215, 228), RGB(255, 250, 235), V3(-0.35, -0.85, -0.4))
	cr(fr(art, US(0.75, 0.55), US(0.5, 0.37), "#FACC15", 0.9), 80)
	pt(wm, V3(8.5, 0.45, 5.2), CF(0, 0.2, 0), "#121824", M.Metal)
	pt(wm, V3(8.6, 0.1, 5.3), CF(0, 0.45, 0), "#FACC15", M.Neon)
	for _, cl in ipairs({ { CF(-1.1, 0.55, 0.7) * CA(0, RD(18), 0), "#F8FAFC" }, { CF(1.3, 0.55, -0.8) * CA(0, RD(-155), 0), "#1E293B" } }) do
		local cf, bh = cl[1], cl[2]
		pt(wm, V3(3.6, 0.35, 1.35), cf * CF(0, 0.45, 0), "#0F172A")
		for _, sx in ipairs({ -1.3, -0.5, 0.5, 1.3 }) do for _, sz in ipairs({ -0.42, 0.42 }) do pt(wm, V3(0.2, 0.3, 0.2), cf * CF(sx, 0.18, sz), "#FACC15", M.Metal) end end
		pt(wm, V3(3.1, 1.05, 1.25), cf * CF(-0.15, 1.1, 0), bh)
		pt(wm, V3(1.25, 0.72, 1.2), cf * CF(1.2, 0.92, 0) * CA(0, 0, RD(-14)), bh)
		pt(wm, V3(1.25, 1.55, 1.15), cf * CF(-1.05, 1.7, 0), "#182030")
		pt(wm, V3(1.5, 0.22, 1.3), cf * CF(0.1, 1.15, 0) * CA(0, 0, RD(16)), "#FACC15")
	end
	setCam(vp, 38, V3(0.5, 3.6, 8.6), V3(0, 1.15, 0))
end

-- 4. SEASON PASS: Gold Progression Artwork + Tier Track
local sp = grid:FindFirstChild("SeasonPassCard")
if sp then
	local art = setup(sp)
	for i = -4, 6 do fr(art, U2(0, 12, 1.6, 0), U2(0.14 * i + 0.2, 0, 0.5, 0), "#FACC15", 0.9, 24) end
	local num = mk("TextLabel", art, { Size = US(0.95, 0.76), Position = US(0.56, 0.36), AnchorPoint = V2(0.5, 0.5), BackgroundTransparency = 1, Font = GB, TextScaled = true, RichText = true, Text = "<i>01</i>", TextColor3 = C3("#FACC15"), TextTransparency = 0.1 })
	mk("UIStroke", num, { Color = C3("#FEF08A"), Thickness = 2.2, Transparency = 0.25 })
	mk("UIGradient", num, { Rotation = 90, Color = CS(C3("#FEF08A"), C3("#D97706")) })
	local tr = cr(fr(art, U2(0.82, 0, 0, 8), U2(0.5, 0, 0.62, 0), "#182030"), 4)
	mk("UIGradient", cr(mk("Frame", tr, { Size = US(0.42, 1), BackgroundColor3 = C3("#22C55E"), BorderSizePixel = 0 }), 4), { Color = CS(C3("#22C55E"), C3("#FACC15")) })
	for _, nx in ipairs({ 0.05, 0.42, 0.95 }) do cr(fr(tr, UO(12, 12), US(nx, 0.5), nx <= 0.42 and "#FACC15" or "#334155"), 6) end
end
print("[f17_hub 05] OK")

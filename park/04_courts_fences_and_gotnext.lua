-- Chunk 04: Pickup Courts Fencing, Flush Got-Next Pads & Grounded Monument Scoreboards
-- Self-contained edit-mode run_code. Zero floating signs, zero "GOT NEXT" text clutter.

local CS = game:GetService("CollectionService")
local TAG = "GridironPark"
local park = workspace:WaitForChild("Map"):WaitForChild("Park")

local function tag(i) CS:AddTag(i, TAG) return i end
local function folder(n, p) local f = tag(Instance.new("Folder")) f.Name = n f.Parent = p return f end
local function model(n, p) local m = tag(Instance.new("Model")) m.Name = n m.Parent = p return m end

local function part(p, n, sz, cf, col, mat, opt)
	local pt = tag(Instance.new("Part"))
	pt.Name = n pt.Size = sz pt.CFrame = cf pt.Anchored = true pt.CanCollide = true
	pt.Color = col pt.Material = mat
	pt.TopSurface = Enum.SurfaceType.Smooth pt.BottomSurface = Enum.SurfaceType.Smooth
	if opt then
		if opt.Shape then pt.Shape = opt.Shape end
		if opt.CanCollide ~= nil then pt.CanCollide = opt.CanCollide end
		if opt.Transparency ~= nil then pt.Transparency = opt.Transparency end
		if opt.CastShadow ~= nil then pt.CastShadow = opt.CastShadow end
		if opt.Attributes then for k, v in pairs(opt.Attributes) do pt:SetAttribute(k, v) end end
	end
	pt.Parent = p
	return pt
end

local function box(p, n, x0, x1, y0, y1, z0, z1, col, mat, opt)
	return part(p, n, Vector3.new(x1 - x0, y1 - y0, z1 - z0), CFrame.new((x0 + x1) * 0.5, (y0 + y1) * 0.5, (z0 + z1) * 0.5), col, mat, opt)
end

local function cyl(p, n, cx, cz, y0, y1, r, col, mat)
	return part(p, n, Vector3.new(y1 - y0, r * 2, r * 2), CFrame.new(cx, (y0 + y1) * 0.5, cz) * CFrame.Angles(0, 0, math.rad(90)), col, mat, { Shape = Enum.PartType.Cylinder })
end

local function addSign(pt, face, title, sub, accent)
	local gui = tag(Instance.new("SurfaceGui"))
	gui.Name = "Sign_" .. face.Name gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud gui.PixelsPerStud = 24 gui.LightInfluence = 0.35
	gui.Parent = pt
	local fr = Instance.new("Frame")
	fr.Size = UDim2.new(1, 0, 1, 0) fr.BackgroundColor3 = Color3.fromRGB(20, 24, 30) fr.BorderSizePixel = 0 fr.Parent = gui
	local t1 = Instance.new("TextLabel")
	t1.Size = UDim2.new(0.92, 0, 0.55, 0) t1.Position = UDim2.new(0.04, 0, 0.08, 0)
	t1.BackgroundTransparency = 1 t1.Text = title t1.TextColor3 = accent t1.Font = Enum.Font.GothamBold t1.TextScaled = true t1.Parent = fr
	local t2 = Instance.new("TextLabel")
	t2.Size = UDim2.new(0.92, 0, 0.28, 0) t2.Position = UDim2.new(0.04, 0, 0.66, 0)
	t2.BackgroundTransparency = 1 t2.Text = sub t2.TextColor3 = Color3.fromRGB(220, 224, 232) t2.Font = Enum.Font.GothamMedium t2.TextScaled = true t2.Parent = fr
end

local sDark, sGalv = Color3.fromRGB(46, 50, 56), Color3.fromRGB(144, 150, 158)
local function buildFence(p, n, x1, x2, z1, z2, h)
	local seg = model(n, p)
	local mOpt = { Transparency = 0.72, CastShadow = false }
	if math.abs(x2 - x1) >= math.abs(z2 - z1) then
		local cz = (z1 + z2) * 0.5
		box(seg, "Bot", x1, x2, 0.4, 1.2, cz - 0.35, cz + 0.35, sDark, Enum.Material.Metal)
		box(seg, "Mid", x1, x2, h * 0.5 - 0.35, h * 0.5 + 0.35, cz - 0.35, cz + 0.35, sDark, Enum.Material.Metal)
		box(seg, "Top", x1, x2, h - 0.9, h, cz - 0.45, cz + 0.45, sDark, Enum.Material.Metal)
		box(seg, "ML", x1, x2, 1.2, h * 0.5 - 0.35, cz - 0.12, cz + 0.12, sGalv, Enum.Material.DiamondPlate, mOpt)
		box(seg, "MU", x1, x2, h * 0.5 + 0.35, h - 0.9, cz - 0.12, cz + 0.12, sGalv, Enum.Material.DiamondPlate, mOpt)
	else
		local cx = (x1 + x2) * 0.5
		box(seg, "Bot", cx - 0.35, cx + 0.35, 0.4, 1.2, z1, z2, sDark, Enum.Material.Metal)
		box(seg, "Mid", cx - 0.35, cx + 0.35, h * 0.5 - 0.35, h * 0.5 + 0.35, z1, z2, sDark, Enum.Material.Metal)
		box(seg, "Top", cx - 0.45, cx + 0.45, h - 0.9, h, z1, z2, sDark, Enum.Material.Metal)
		box(seg, "ML", cx - 0.12, cx + 0.12, 1.2, h * 0.5 - 0.35, z1, z2, sGalv, Enum.Material.DiamondPlate, mOpt)
		box(seg, "MU", cx - 0.12, cx + 0.12, h * 0.5 + 0.35, h - 0.9, z1, z2, sGalv, Enum.Material.DiamondPlate, mOpt)
	end
end

local rimOpt = { CanCollide = false, CastShadow = false }
for _, c in ipairs({
	{ 1, -270, "COURT 1  |  WEST", Color3.fromRGB(36, 132, 224) },
	{ 2, 270, "COURT 2  |  EAST", Color3.fromRGB(228, 182, 54) },
}) do
	local ci, cx, label, acc = c[1], c[2], c[3], c[4]
	local cm = park:WaitForChild("PickupCourt_" .. tostring(ci))
	for _, oldName in ipairs({ "Fencing", "GotNextPads", "CourtScoreboard_" .. tostring(ci) }) do
		local old = cm:FindFirstChild(oldName)
		if old then old:Destroy() end
	end

	local ff = folder("Fencing", cm)
	local fx0, fx1, fz0, fz1, pr, fh = cx - 114, cx + 114, 456, 914, 0.85, 22
	for _, k in ipairs({ { "NW", fx0, fz0 }, { "NE", fx1, fz0 }, { "SW", fx0, fz1 }, { "SE", fx1, fz1 } }) do
		cyl(ff, "Post_" .. k[1], k[2], k[3], 0, fh + 1, pr, sDark, Enum.Material.Metal)
	end
	buildFence(ff, "FenceN", fx0 + pr, fx1 - pr, fz0 - 0.5, fz0 + 0.5, fh)
	buildFence(ff, "FenceS", fx0 + pr, fx1 - pr, fz1 - 0.5, fz1 + 0.5, fh)
	local ox, ix = (ci == 1) and fx0 or fx1, (ci == 1) and fx1 or fx0
	buildFence(ff, "FenceOuter", ox - 0.5, ox + 0.5, fz0 + pr, fz1 - pr, fh)
	cyl(ff, "GatePostN", ix, 645, 0, fh + 4, 1.1, sDark, Enum.Material.Metal)
	cyl(ff, "GatePostS", ix, 725, 0, fh + 4, 1.1, sDark, Enum.Material.Metal)
	buildFence(ff, "FenceInN", ix - 0.5, ix + 0.5, fz0 + pr, 643.9, fh)
	buildFence(ff, "FenceInS", ix - 0.5, ix + 0.5, 726.1, fz1 - pr, fh)

	local gnf = folder("GotNextPads", cm)
	local px = (ci == 1) and -138 or 138
	for _, tm in ipairs({ { "Home", Color3.fromRGB(36, 132, 224), { 602, 617, 632 } }, { "Away", Color3.fromRGB(224, 126, 36), { 738, 753, 768 } } }) do
		for slot, pz in ipairs(tm[3]) do
			local pn = string.format("GotNextPad_C%d_%s_%d", ci, tm[1], slot)
			local pad = box(gnf, pn, px - 6.5, px + 6.5, 0, 0.35, pz - 5.2, pz + 5.2, Color3.fromRGB(58, 62, 68), Enum.Material.DiamondPlate, {
				Attributes = { GotNextCourt = ci, GotNextTeam = tm[1], GotNextSlot = slot },
			})
			box(gnf, pn .. "_RN", px - 6, px + 6, 0.35, 0.48, pz - 4.8, pz - 4.1, tm[2], Enum.Material.Neon, rimOpt)
			box(gnf, pn .. "_RS", px - 6, px + 6, 0.35, 0.48, pz + 4.1, pz + 4.8, tm[2], Enum.Material.Neon, rimOpt)
			box(gnf, pn .. "_RW", px - 6, px - 5.3, 0.35, 0.48, pz - 4.1, pz + 4.1, tm[2], Enum.Material.Neon, rimOpt)
			box(gnf, pn .. "_RE", px + 5.3, px + 6, 0.35, 0.48, pz - 4.1, pz + 4.1, tm[2], Enum.Material.Neon, rimOpt)
			local l = tag(Instance.new("PointLight"))
			l.Color = tm[2] l.Brightness = 0.65 l.Range = 14 l.Shadows = false l.Parent = pad
		end
	end

	local sb = model("CourtScoreboard_" .. tostring(ci), cm)
	box(sb, "Plinth", px - 3.5, px + 3.5, 0, 3.5, 573, 591, Color3.fromRGB(184, 178, 166), Enum.Material.Concrete)
	cyl(sb, "PostN", px, 575.5, 3.5, 13, 0.85, sDark, Enum.Material.Metal)
	cyl(sb, "PostS", px, 588.5, 3.5, 13, 0.85, sDark, Enum.Material.Metal)
	local cab = box(sb, "Cabinet", px - 2, px + 2, 13, 25, 571, 593, Color3.fromRGB(58, 62, 68), Enum.Material.Metal)
	addSign(cab, Enum.NormalId.Left, label, "HOME  0  -  0  AWAY", acc)
	addSign(cab, Enum.NormalId.Right, label, "HOME  0  -  0  AWAY", acc)
end

print("[GridironPark] Chunk 04 OK: Built perimeter fencing, 12 grounded Got-Next pads, and 2 monument scoreboards.")

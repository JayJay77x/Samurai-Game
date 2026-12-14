-- f17_gameplay/05a_fitted_garment_builder.luau (<8KB)
local RS = game:GetService("ReplicatedStorage")
local root = RS:FindFirstChild("GridironCosmetics")
if not (root and root:IsA("Folder")) then if root then root:Destroy() end; root = Instance.new("Folder"); root.Name, root.Parent = "GridironCosmetics", RS end
local old = root:FindFirstChild("FittedGarmentBuilder"); if old then old:Destroy() end
local bMod = Instance.new("ModuleScript"); bMod.Name = "FittedGarmentBuilder"
bMod.Source = [=[
local M = {}
local V3, CF, U2O, U2N = Vector3.new, CFrame.new, UDim2.fromOffset, UDim2.new
local FAB, SMP, CYL, SPH = Enum.Material.Fabric, Enum.Material.SmoothPlastic, Enum.MeshType.Cylinder, Enum.MeshType.Sphere

local function prep(p: BasePart, h: BasePart, par: Instance, cf: CFrame, col: Color3, mat: Enum.Material)
	p.Color, p.Material, p.CanCollide, p.CanTouch, p.CanQuery = col, mat, false, false, false
	p.Massless, p.Anchored, p.CastShadow, p.CFrame, p.Parent = true, false, true, cf, par
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	local w = Instance.new("WeldConstraint"); w.Part0, w.Part1, w.Parent = h, p, p; return p
end

function M.CloneShell(par: Instance, h: BasePart, n: string, sc: Vector3, off: CFrame, col: Color3, mat: Enum.Material): BasePart
	local cl = h:Clone(); cl.Name = n
	for _, c in ipairs(cl:GetChildren()) do c:Destroy() end
	if cl:IsA("MeshPart") then cl.TextureID = "" end
	cl.Size = V3(h.Size.X * sc.X, h.Size.Y * sc.Y, h.Size.Z * sc.Z)
	return prep(cl, h, par, h.CFrame * off, col, mat)
end

function M.AddPart(par: Instance, h: BasePart, n: string, sz: Vector3, off: CFrame, col: Color3, mat: Enum.Material, mt: Enum.MeshType?): Part
	local p = Instance.new("Part"); p.Name, p.Size = n, sz
	if mt then local m = Instance.new("SpecialMesh"); m.MeshType, m.Parent = mt, p end
	return prep(p, h, par, h.CFrame * off, col, mat) :: Part
end

local function mkSG(par: BasePart, n: string, face: Enum.NormalId): SurfaceGui
	local sg = Instance.new("SurfaceGui"); sg.Name, sg.Face, sg.SizingMode, sg.CanvasSize, sg.LightInfluence, sg.Parent = n, face, Enum.SurfaceGuiSizingMode.FixedSize, Vector2.new(256, 256), 0.25, par; return sg
end
local function mkTxt(p: Instance, sz: UDim2, pos: UDim2, txt: string, ts: number, col: Color3)
	local l = Instance.new("TextLabel"); l.Size, l.Position, l.BackgroundTransparency, l.Font, l.TextSize, l.TextColor3, l.Text, l.Parent = sz, pos, 1, Enum.Font.GothamBlack, ts, col, txt, p
end
local function mkPlate(f: Instance, ut: BasePart, n: string, y: number, z: number, face: Enum.NormalId): SurfaceGui
	local p = M.AddPart(f, ut, n, V3(ut.Size.X * 0.84, ut.Size.Y * 0.64, 0.02), CF(0, ut.Size.Y * y, z), Color3.new(1, 1, 1), SMP)
	p.Transparency, p.CastShadow = 1, false; return mkSG(p, n .. "SG", face)
end
local function addBrand(f: Instance, ut: BasePart, lc: Color3, ac: Color3, st: string, num: string)
	local dz = ut.Size.Z * 0.57 + 0.025
	local sg = mkPlate(f, ut, "GDFront", 0.1, -dz, Enum.NormalId.Front)
	if st == "Jersey" then
		local jn = num ~= "" and num or "1"
		mkTxt(sg, U2O(72, 26), U2N(0.5, -36, 0.04, 0), "GD", 24, ac)
		mkTxt(sg, U2O(180, 150), U2N(0.5, -90, 0.22, 0), jn, 120, lc)
		local bg = mkPlate(f, ut, "GDBack", 0.08, dz, Enum.NormalId.Back)
		mkTxt(bg, U2O(190, 34), U2N(0.5, -95, 0.06, 0), "GRIDIRON", 26, lc)
		mkTxt(bg, U2O(180, 150), U2N(0.5, -90, 0.26, 0), jn, 120, lc)
	else
		mkTxt(sg, U2O(110, 56), U2N(0.5, -55, 0.16, 0), "GD", 48, lc)
		local b = Instance.new("Frame"); b.Size, b.Position, b.BackgroundColor3, b.BorderSizePixel, b.Parent = U2O(76, 6), U2N(0.5, -38, 0.44, 0), ac, 0, sg
	end
end

function M.BuildSocks(f: Instance, rig: Instance, sc: Color3, st: Color3)
	for _, n in ipairs({ "LeftLowerLeg", "RightLowerLeg" }) do
		local lg = rig:FindFirstChild(n)
		if lg and lg:IsA("BasePart") then
			M.CloneShell(f, lg, "Sock_" .. n, V3(1.08, 0.56, 1.08), CF(0, -lg.Size.Y * 0.22, 0), sc, FAB)
			M.AddPart(f, lg, "Band_" .. n, V3(lg.Size.X * 1.1, 0.04, lg.Size.Z * 1.1), CF(0, lg.Size.Y * 0.03, 0), st, FAB, CYL)
		end
	end
end

function M.BuildCleats(f: Instance, rig: Instance, pri: Color3, acc: Color3)
	local sl = Color3.fromRGB(242, 244, 248)
	for _, n in ipairs({ "LeftFoot", "RightFoot" }) do
		local ft = rig:FindFirstChild(n)
		if ft and ft:IsA("BasePart") then
			local sx, sy, sz = ft.Size.X, ft.Size.Y, ft.Size.Z
			M.CloneShell(f, ft, "Cleat_" .. n, V3(1.1, 1.05, 1.14), CF(0, 0.02, -0.04), pri, SMP)
			M.AddPart(f, ft, "Toe_" .. n, V3(sx * 1.04, sy * 0.72, sz * 0.58), CF(0, -sy * 0.1, -sz * 0.42), pri, SMP, SPH)
			M.AddPart(f, ft, "Sole_" .. n, V3(sx * 1.12, sy * 0.26, sz * 1.28), CF(0, -sy * 0.42, -sz * 0.08), sl, SMP)
			M.AddPart(f, ft, "Trim_" .. n, V3(sx * 1.14, sy * 0.18, sz * 0.64), CF(0, -sy * 0.08, -sz * 0.04), acc, SMP)
			for k = 0, 2 do M.AddPart(f, ft, "L" .. k, V3(sx * 0.52, 0.03, 0.06), CF(0, sy * 0.34 - k * 0.05, -sz * 0.14 - k * 0.14), sl, FAB) end
			for _, o in ipairs({ { -0.28, -0.35 }, { 0.28, -0.35 }, { -0.26, 0.22 }, { 0.26, 0.22 } }) do M.AddPart(f, ft, "S", V3(0.11, 0.09, 0.11), CF(sx * o[1], -sy * 0.55, sz * o[2]), acc, SMP, CYL) end
		end
	end
end

function M.BuildOutfit(rig: Instance, sp: any)
	for _, k in ipairs({ "GDLayeredOutfit", "GDOutfitBranding", "GridironOutfitDetails" }) do local p = rig:FindFirstChild(k); if p then p:Destroy() end end
	local f = Instance.new("Folder"); f.Name, f.Parent = "GDLayeredOutfit", rig
	local tc, bc, lc, ac = sp.topColor, sp.bottomColor, sp.logoColor, sp.accentColor
	local ts, bs = sp.topStyle or "Tee", sp.bottomStyle or "Shorts"

	local ut = rig:FindFirstChild("UpperTorso")
	if ut and ut:IsA("BasePart") then
		M.CloneShell(f, ut, "Shirt_UT", V3(1.1, 1.03, 1.12), CF(), tc, SMP)
		addBrand(f, ut, lc, ac, ts, tostring(sp.jerseyNumber or "1"))
		M.AddPart(f, ut, "Collar", V3(ut.Size.X * 0.44, 0.1, ut.Size.Z * 0.62), CF(0, ut.Size.Y * 0.49, 0), tc, SMP, CYL)
	end
	local lt = rig:FindFirstChild("LowerTorso")
	if lt and lt:IsA("BasePart") then
		M.CloneShell(f, lt, "Shorts_Waist", V3(1.09, 0.96, 1.1), CF(), bc, SMP)
		M.CloneShell(f, lt, "Shirt_Hem", V3(1.13, 0.56, 1.15), CF(0, lt.Size.Y * 0.24, 0), tc, SMP)
		if bs == "Shorts" then
			M.AddPart(f, lt, "DrawL", V3(0.03, 0.22, 0.03), CF(-0.07, -lt.Size.Y * 0.12, -lt.Size.Z * 0.57), lc, SMP)
			M.AddPart(f, lt, "DrawR", V3(0.03, 0.22, 0.03), CF(0.07, -lt.Size.Y * 0.12, -lt.Size.Z * 0.57), lc, SMP)
		end
	end
	if ts ~= "Tank" then
		local lng = (ts == "Hoodie" or ts == "LongSleeve")
		for _, n in ipairs({ "LeftUpperArm", "RightUpperArm" }) do
			local a = rig:FindFirstChild(n)
			if a and a:IsA("BasePart") then M.CloneShell(f, a, "Slv_" .. n, V3(1.15, lng and 1.03 or 0.68, 1.15), CF(0, lng and 0 or a.Size.Y * 0.17, 0), tc, SMP) end
		end
		if lng then
			for _, n in ipairs({ "LeftLowerArm", "RightLowerArm" }) do
				local a = rig:FindFirstChild(n)
				if a and a:IsA("BasePart") then M.CloneShell(f, a, "LSlv_" .. n, V3(1.12, 0.96, 1.12), CF(), tc, SMP) end
			end
		end
	end
	for _, n in ipairs({ "LeftUpperLeg", "RightUpperLeg" }) do
		local lg = rig:FindFirstChild(n)
		if lg and lg:IsA("BasePart") then
			local ys, yo = (bs == "Shorts") and 0.86 or 1.02, (bs == "Shorts") and (lg.Size.Y * 0.08) or 0
			M.CloneShell(f, lg, "Bot_" .. n, V3(1.15, ys, 1.15), CF(0, yo, 0), bc, SMP)
			M.AddPart(f, lg, "Str_" .. n, V3(0.03, lg.Size.Y * ys * 0.84, 0.1), CF(((n == "LeftUpperLeg") and -1 or 1) * lg.Size.X * 0.58, yo, 0), ac, SMP)
		end
	end
	if bs == "Pants" or bs == "Compression" then
		for _, n in ipairs({ "LeftLowerLeg", "RightLowerLeg" }) do
			local lg = rig:FindFirstChild(n)
			if lg and lg:IsA("BasePart") then M.CloneShell(f, lg, "Pnt_" .. n, V3(1.1, 0.96, 1.1), CF(), bc, SMP) end
		end
	end
	M.BuildSocks(f, rig, sp.sockColor or Color3.fromRGB(244, 246, 249), ac)
	M.BuildCleats(f, rig, sp.shoeColor or Color3.fromRGB(244, 246, 249), ac)
end

return M
]=]
bMod.Parent = root
print("[f17_gameplay 05a] Installed FittedGarmentBuilder.")

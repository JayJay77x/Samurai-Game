-- f17_gameplay/05a_fitted_garment_builder.luau
-- Edit-mode idempotent chunk (<8KB): installs GridironCosmetics.FittedGarmentBuilder.

local RS = game:GetService("ReplicatedStorage")
local root = RS:FindFirstChild("GridironCosmetics")
if not (root and root:IsA("Folder")) then
	if root then root:Destroy() end
	root = Instance.new("Folder"); root.Name = "GridironCosmetics"; root.Parent = RS
end
local old = root:FindFirstChild("FittedGarmentBuilder")
if old then old:Destroy() end

local bMod = Instance.new("ModuleScript")
bMod.Name = "FittedGarmentBuilder"
bMod.Source = [=[
local M = {}
local FAB, SMP, CYL, SPH = Enum.Material.Fabric, Enum.Material.SmoothPlastic, Enum.MeshType.Cylinder, Enum.MeshType.Sphere

local function prep(p: BasePart, h: BasePart, par: Instance, cf: CFrame, col: Color3, mat: Enum.Material)
	p.Color = col; p.Material = mat; p.CanCollide = false; p.CanTouch = false; p.CanQuery = false
	p.Massless = true; p.Anchored = false; p.CastShadow = true
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	p.CFrame = cf; p.Parent = par
	local w = Instance.new("WeldConstraint"); w.Part0 = h; w.Part1 = p; w.Parent = p; return p
end

function M.CloneShell(par: Instance, h: BasePart, n: string, sc: Vector3, off: CFrame, col: Color3, mat: Enum.Material): BasePart
	local cl = h:Clone(); cl.Name = n
	for _, c in ipairs(cl:GetChildren()) do c:Destroy() end
	if cl:IsA("MeshPart") then cl.TextureID = "" end
	cl.Size = Vector3.new(h.Size.X * sc.X, h.Size.Y * sc.Y, h.Size.Z * sc.Z)
	return prep(cl, h, par, h.CFrame * off, col, mat)
end

function M.AddPart(par: Instance, h: BasePart, n: string, sz: Vector3, off: CFrame, col: Color3, mat: Enum.Material, mt: Enum.MeshType?): Part
	local p = Instance.new("Part"); p.Name = n; p.Size = sz
	if mt then local m = Instance.new("SpecialMesh"); m.MeshType = mt; m.Parent = p end
	return prep(p, h, par, h.CFrame * off, col, mat) :: Part
end

local function mkSG(par: BasePart, n: string, face: Enum.NormalId): SurfaceGui
	local sg = Instance.new("SurfaceGui"); sg.Name = n; sg.Face = face
	sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize; sg.CanvasSize = Vector2.new(256, 256)
	sg.LightInfluence = 0.35; sg.Parent = par; return sg
end

local function mkTxt(p: Instance, sz: UDim2, pos: UDim2, txt: string, ts: number, col: Color3)
	local l = Instance.new("TextLabel"); l.Size = sz; l.Position = pos; l.BackgroundTransparency = 1
	l.Font = Enum.Font.GothamBlack; l.TextSize = ts; l.TextColor3 = col; l.Text = txt; l.Parent = p
end

local function addBrand(sh: BasePart, lc: Color3, ac: Color3, st: string, num: string)
	local sg = mkSG(sh, "GDBrandFront", Enum.NormalId.Front)
	if st == "Jersey" then
		local jn = num ~= "" and num or "1"
		mkTxt(sg, UDim2.fromOffset(72, 26), UDim2.new(0.5, -36, 0.06, 0), "GD", 22, ac)
		mkTxt(sg, UDim2.fromOffset(180, 140), UDim2.new(0.5, -90, 0.24, 0), jn, 116, lc)
		local bg = mkSG(sh, "GDBrandBack", Enum.NormalId.Back)
		mkTxt(bg, UDim2.fromOffset(180, 34), UDim2.new(0.5, -90, 0.08, 0), "GRIDIRON", 24, lc)
		mkTxt(bg, UDim2.fromOffset(180, 140), UDim2.new(0.5, -90, 0.28, 0), jn, 116, lc)
	else
		mkTxt(sg, UDim2.fromOffset(82, 42), UDim2.fromScale(0.58, 0.16), "GD", 36, lc)
		local b = Instance.new("Frame"); b.Size = UDim2.fromOffset(52, 5); b.Position = UDim2.fromScale(0.64, 0.33)
		b.BackgroundColor3 = ac; b.BorderSizePixel = 0; b.Parent = sg
	end
end

function M.BuildSocks(f: Instance, rig: Instance, sc: Color3, st: Color3)
	for _, n in ipairs({ "LeftLowerLeg", "RightLowerLeg" }) do
		local lg = rig:FindFirstChild(n)
		if lg and lg:IsA("BasePart") then
			M.CloneShell(f, lg, "Sock_" .. n, Vector3.new(1.08, 0.56, 1.08), CFrame.new(0, -lg.Size.Y * 0.22, 0), sc, FAB)
			M.AddPart(f, lg, "Band_" .. n, Vector3.new(lg.Size.X * 1.1, 0.04, lg.Size.Z * 1.1), CFrame.new(0, lg.Size.Y * 0.03, 0), st, FAB, CYL)
		end
	end
end

function M.BuildCleats(f: Instance, rig: Instance, pri: Color3, acc: Color3)
	local sl = Color3.fromRGB(242, 244, 248)
	for _, n in ipairs({ "LeftFoot", "RightFoot" }) do
		local ft = rig:FindFirstChild(n)
		if ft and ft:IsA("BasePart") then
			local sx, sy, sz = ft.Size.X, ft.Size.Y, ft.Size.Z
			M.CloneShell(f, ft, "Cleat_" .. n, Vector3.new(1.1, 1.05, 1.14), CFrame.new(0, 0.02, -0.04), pri, SMP)
			M.AddPart(f, ft, "Toe_" .. n, Vector3.new(sx * 1.04, sy * 0.72, sz * 0.58), CFrame.new(0, -sy * 0.1, -sz * 0.42), pri, SMP, SPH)
			M.AddPart(f, ft, "Sole_" .. n, Vector3.new(sx * 1.12, sy * 0.26, sz * 1.28), CFrame.new(0, -sy * 0.42, -sz * 0.08), sl, SMP)
			M.AddPart(f, ft, "Trim_" .. n, Vector3.new(sx * 1.14, sy * 0.18, sz * 0.64), CFrame.new(0, -sy * 0.08, -sz * 0.04), acc, SMP)
			for k = 0, 2 do M.AddPart(f, ft, "Lace_" .. k, Vector3.new(sx * 0.52, 0.03, 0.06), CFrame.new(0, sy * 0.34 - k * 0.05, -sz * 0.14 - k * 0.14), sl, FAB) end
			for _, o in ipairs({ { -0.28, -0.35 }, { 0.28, -0.35 }, { -0.26, 0.22 }, { 0.26, 0.22 } }) do
				M.AddPart(f, ft, "Stud", Vector3.new(0.11, 0.09, 0.11), CFrame.new(sx * o[1], -sy * 0.55, sz * o[2]), acc, SMP, CYL)
			end
		end
	end
end

function M.BuildOutfit(rig: Instance, sp: any)
	for _, k in ipairs({ "GDLayeredOutfit", "GDOutfitBranding", "GridironOutfitDetails" }) do
		local p = rig:FindFirstChild(k); if p then p:Destroy() end
	end
	local f = Instance.new("Folder"); f.Name = "GDLayeredOutfit"; f.Parent = rig
	local tc, bc, lc, ac = sp.topColor, sp.bottomColor, sp.logoColor, sp.accentColor
	local ts, bs = sp.topStyle or "Tee", sp.bottomStyle or "Shorts"

	local ut = rig:FindFirstChild("UpperTorso")
	if ut and ut:IsA("BasePart") then
		addBrand(M.CloneShell(f, ut, "Shirt_UT", Vector3.new(1.1, 1.03, 1.12), CFrame.new(), tc, FAB), lc, ac, ts, tostring(sp.jerseyNumber or "1"))
		M.AddPart(f, ut, "Collar", Vector3.new(ut.Size.X * 0.44, 0.1, ut.Size.Z * 0.62), CFrame.new(0, ut.Size.Y * 0.49, 0), tc, FAB, CYL)
	end
	local lt = rig:FindFirstChild("LowerTorso")
	if lt and lt:IsA("BasePart") then
		M.CloneShell(f, lt, "Shorts_Waist", Vector3.new(1.09, 0.96, 1.1), CFrame.new(), bc, FAB)
		M.CloneShell(f, lt, "Shirt_Hem", Vector3.new(1.13, 0.56, 1.15), CFrame.new(0, lt.Size.Y * 0.24, 0), tc, FAB)
		if bs == "Shorts" then
			M.AddPart(f, lt, "DrawL", Vector3.new(0.03, 0.22, 0.03), CFrame.new(-0.07, -lt.Size.Y * 0.12, -lt.Size.Z * 0.57), lc, FAB)
			M.AddPart(f, lt, "DrawR", Vector3.new(0.03, 0.22, 0.03), CFrame.new(0.07, -lt.Size.Y * 0.12, -lt.Size.Z * 0.57), lc, FAB)
		end
	end
	if ts ~= "Tank" then
		local lng = (ts == "Hoodie" or ts == "LongSleeve")
		for _, n in ipairs({ "LeftUpperArm", "RightUpperArm" }) do
			local a = rig:FindFirstChild(n)
			if a and a:IsA("BasePart") then M.CloneShell(f, a, "Slv_" .. n, Vector3.new(1.15, lng and 1.03 or 0.68, 1.15), CFrame.new(0, lng and 0 or a.Size.Y * 0.17, 0), tc, FAB) end
		end
		if lng then
			for _, n in ipairs({ "LeftLowerArm", "RightLowerArm" }) do
				local a = rig:FindFirstChild(n)
				if a and a:IsA("BasePart") then M.CloneShell(f, a, "LSlv_" .. n, Vector3.new(1.12, 0.96, 1.12), CFrame.new(), tc, FAB) end
			end
		end
	end
	for _, n in ipairs({ "LeftUpperLeg", "RightUpperLeg" }) do
		local lg = rig:FindFirstChild(n)
		if lg and lg:IsA("BasePart") then
			local ys, yo = (bs == "Shorts") and 0.86 or 1.02, (bs == "Shorts") and (lg.Size.Y * 0.08) or 0
			M.CloneShell(f, lg, "Bot_" .. n, Vector3.new(1.15, ys, 1.15), CFrame.new(0, yo, 0), bc, FAB)
			M.AddPart(f, lg, "Str_" .. n, Vector3.new(0.03, lg.Size.Y * ys * 0.84, 0.1), CFrame.new(((n == "LeftUpperLeg") and -1 or 1) * lg.Size.X * 0.58, yo, 0), ac, FAB)
		end
	end
	if bs == "Pants" or bs == "Compression" then
		for _, n in ipairs({ "LeftLowerLeg", "RightLowerLeg" }) do
			local lg = rig:FindFirstChild(n)
			if lg and lg:IsA("BasePart") then M.CloneShell(f, lg, "Pnt_" .. n, Vector3.new(1.1, 0.96, 1.1), CFrame.new(), bc, FAB) end
		end
	end
	M.BuildSocks(f, rig, sp.sockColor or Color3.fromRGB(244, 246, 249), ac)
	M.BuildCleats(f, rig, sp.shoeColor or Color3.fromRGB(244, 246, 249), ac)
end

return M
]=]
bMod.Parent = root

print("[f17_gameplay 05a] Installed FittedGarmentBuilder.")

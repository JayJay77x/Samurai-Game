-- Chunk 08: Three Architectural Lit Storefronts (GRIDIRON PRO SHOP, LOCKER ROOM, TRAINING COMBINE)
-- Self-contained edit-mode run_code. Grounded wall-mounted signage, sconces, HVAC, ProximityPrompts.

local CS = game:GetService("CollectionService")
local TAG = "GridironPark"

local park = workspace:WaitForChild("Map"):WaitForChild("Park")
local old = park:FindFirstChild("Storefronts")
if old then old:Destroy() end

local function tag(i) CS:AddTag(i, TAG) return i end
local function folder(n, p) local f = tag(Instance.new("Folder")) f.Name = n f.Parent = p return f end
local function model(n, p) local m = tag(Instance.new("Model")) m.Name = n m.Parent = p return m end

local function box(p, n, x0, x1, y0, y1, z0, z1, col, mat, opt)
	local pt = tag(Instance.new("Part"))
	pt.Name = n
	pt.Size = Vector3.new(x1 - x0, y1 - y0, z1 - z0)
	pt.CFrame = CFrame.new((x0 + x1) * 0.5, (y0 + y1) * 0.5, (z0 + z1) * 0.5)
	pt.Anchored = true pt.CanCollide = true
	pt.Color = col pt.Material = mat
	pt.TopSurface = Enum.SurfaceType.Smooth pt.BottomSurface = Enum.SurfaceType.Smooth
	if opt then
		if opt.CanCollide ~= nil then pt.CanCollide = opt.CanCollide end
		if opt.Transparency ~= nil then pt.Transparency = opt.Transparency end
		if opt.CastShadow ~= nil then pt.CastShadow = opt.CastShadow end
		if opt.Attributes then for k, v in pairs(opt.Attributes) do pt:SetAttribute(k, v) end end
	end
	pt.Parent = p
	return pt
end

local function addWallSign(pt, face, title, sub, accent)
	local gui = tag(Instance.new("SurfaceGui"))
	gui.Name = "WallSign" gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud gui.PixelsPerStud = 24 gui.LightInfluence = 0.35
	gui.Parent = pt
	local fr = Instance.new("Frame")
	fr.Size = UDim2.new(1, 0, 1, 0) fr.BackgroundColor3 = Color3.fromRGB(22, 26, 32) fr.BorderSizePixel = 0 fr.Parent = gui
	local t1 = Instance.new("TextLabel")
	t1.Size = UDim2.new(0.92, 0, 0.56, 0) t1.Position = UDim2.new(0.04, 0, 0.08, 0)
	t1.BackgroundTransparency = 1 t1.Text = title t1.TextColor3 = accent t1.Font = Enum.Font.GothamBold t1.TextScaled = true t1.Parent = fr
	local t2 = Instance.new("TextLabel")
	t2.Size = UDim2.new(0.92, 0, 0.28, 0) t2.Position = UDim2.new(0.04, 0, 0.66, 0)
	t2.BackgroundTransparency = 1 t2.Text = sub t2.TextColor3 = Color3.fromRGB(205, 210, 218) t2.Font = Enum.Font.GothamMedium t2.TextScaled = true t2.Parent = fr
end

local C_LIME = Color3.fromRGB(184, 178, 166)
local C_DARK = Color3.fromRGB(88, 92, 96)
local C_TRIM = Color3.fromRGB(58, 62, 68)
local C_STEEL = Color3.fromRGB(46, 50, 56)
local C_GALV = Color3.fromRGB(144, 150, 158)
local C_GLASS = Color3.fromRGB(88, 118, 138)
local C_WARM = Color3.fromRGB(255, 240, 212)

local shopsFolder = folder("Storefronts", park)
local shops = {
	{
		Model = "Storefront_ProShop", Id = "ProShop", Title = "GRIDIRON PRO SHOP",
		Sub = "CLEATS  |  VISORS  |  JERSEYS", Action = "Browse Pro Shop",
		X0 = -106, X1 = -42, H = 46, DW = 20, DH = 28,
		WCol = Color3.fromRGB(136, 68, 56), WMat = Enum.Material.Brick, Acc = Color3.fromRGB(228, 182, 54),
	},
	{
		Model = "Storefront_LockerRoom", Id = "LockerRoom", Title = "LOCKER ROOM",
		Sub = "LOADOUTS  |  ANIMATIONS  |  BUILD", Action = "Enter Locker Room",
		X0 = -32, X1 = 32, H = 50, DW = 24, DH = 30,
		WCol = Color3.fromRGB(168, 168, 166), WMat = Enum.Material.Concrete, Acc = Color3.fromRGB(36, 132, 224),
	},
	{
		Model = "Storefront_TrainingCombine", Id = "TrainingCombine", Title = "TRAINING COMBINE",
		Sub = "40-YD DASH  |  QB TARGET DRILLS", Action = "Enter Training Combine",
		X0 = 42, X1 = 106, H = 46, DW = 20, DH = 28,
		WCol = Color3.fromRGB(64, 66, 72), WMat = Enum.Material.Brick, Acc = Color3.fromRGB(224, 126, 36),
	},
}

for _, s in ipairs(shops) do
	local m = model(s.Model, shopsFolder)
	local x0, x1, z0, z1, h, wt = s.X0, s.X1, 832, 890, s.H, 3
	local cx, dhw, dh = (x0 + x1) * 0.5, s.DW * 0.5, s.DH

	box(m, "Floor", x0, x1, 0, 1.2, z0, z1, C_LIME, Enum.Material.Concrete)
	box(m, "BackWall", x0, x1, 1.2, h, z1 - wt, z1, s.WCol, s.WMat)
	box(m, "LeftWall", x0, x0 + wt, 1.2, h, z0, z1 - wt, s.WCol, s.WMat)
	box(m, "RightWall", x1 - wt, x1, 1.2, h, z0, z1 - wt, s.WCol, s.WMat)

	local lf0, lf1 = x0 + wt, cx - dhw
	box(m, "FrontBaseL", lf0, lf1, 1.2, 7.5, z0, z0 + wt, C_LIME, Enum.Material.Concrete)
	box(m, "WindowL", lf0, lf1, 7.5, 24.5, z0 + 1, z0 + wt - 1, C_GLASS, Enum.Material.SmoothPlastic, { Transparency = 0.45 })
	box(m, "FrontUpL", lf0, lf1, 24.5, h, z0, z0 + wt, s.WCol, s.WMat)

	local rf0, rf1 = cx + dhw, x1 - wt
	box(m, "FrontBaseR", rf0, rf1, 1.2, 7.5, z0, z0 + wt, C_LIME, Enum.Material.Concrete)
	box(m, "WindowR", rf0, rf1, 7.5, 24.5, z0 + 1, z0 + wt - 1, C_GLASS, Enum.Material.SmoothPlastic, { Transparency = 0.45 })
	box(m, "FrontUpR", rf0, rf1, 24.5, h, z0, z0 + wt, s.WCol, s.WMat)

	box(m, "DoorHeader", cx - dhw, cx + dhw, 1.2 + dh, h, z0, z0 + wt, s.WCol, s.WMat)

	local sign = box(m, "FacadeSign", x0 + 5, x1 - 5, 1.2 + dh + 4.5, h - 1.5, z0 - 0.8, z0, C_TRIM, Enum.Material.Metal)
	addWallSign(sign, Enum.NormalId.Front, s.Title, s.Sub, s.Acc)

	box(m, "RoofDeck", x0 - 1.2, x1 + 1.2, h, h + 2.4, z0 - 1.2, z1 + 1.2, C_DARK, Enum.Material.Concrete)
	box(m, "RoofCornice", x0 - 1.8, x1 + 1.8, h + 2.4, h + 3.8, z0 - 1.8, z1 + 1.8, C_LIME, Enum.Material.Concrete)
	box(m, "RoofHVAC", cx - 7, cx + 7, h + 3.8, h + 9.2, z1 - 22, z1 - 10, C_GALV, Enum.Material.Metal)

	local awning = box(m, "Awning", x0 + 2, x1 - 2, 1.2 + dh + 0.8, 1.2 + dh + 2.6, z0 - 7, z0, C_STEEL, Enum.Material.Metal)
	local sl = tag(Instance.new("SpotLight"))
	sl.Face = Enum.NormalId.Bottom sl.Color = C_WARM sl.Brightness = 2.0 sl.Range = 40 sl.Angle = 115 sl.Shadows = true sl.Parent = awning

	for _, side in ipairs({ -1, 1 }) do
		local sx = cx + side * (dhw + 2.2)
		box(m, "Sconce_" .. (side < 0 and "L" or "R"), sx - 0.9, sx + 0.9, 17, 20.5, z0 - 1.2, z0, C_STEEL, Enum.Material.Metal)
		local bulb = box(m, "SconceBulb_" .. (side < 0 and "L" or "R"), sx - 0.6, sx + 0.6, 17.4, 20.1, z0 - 1.45, z0 - 1.2, C_WARM, Enum.Material.Neon, { CastShadow = false })
		local pl = tag(Instance.new("PointLight"))
		pl.Color = C_WARM pl.Brightness = 1.1 pl.Range = 24 pl.Shadows = false pl.Parent = bulb
	end

	local intL = box(m, "InteriorLight", cx - 5, cx + 5, h - 1.2, h, (z0 + z1) * 0.5 - 2.5, (z0 + z1) * 0.5 + 2.5, C_WARM, Enum.Material.Neon, { CastShadow = false })
	local ipl = tag(Instance.new("PointLight"))
	ipl.Color = C_WARM ipl.Brightness = 2.0 ipl.Range = 50 ipl.Shadows = false ipl.Parent = intL

	local mat = box(m, "EntranceMat", cx - dhw + 1, cx + dhw - 1, 0, 0.25, z0 - 6.5, z0, C_TRIM, Enum.Material.DiamondPlate, {
		CanCollide = false, Attributes = { StorefrontId = s.Id },
	})
	local pp = tag(Instance.new("ProximityPrompt"))
	pp.Name = "Prompt" pp.ActionText = s.Action pp.ObjectText = s.Title
	pp.HoldDuration = 0 pp.MaxActivationDistance = 30 pp.RequiresLineOfSight = false pp.KeyboardKeyCode = Enum.KeyCode.E
	pp.Parent = mat
end

print("[GridironPark] Chunk 08 OK: Built 3 architectural storefronts with ProximityPrompts.")

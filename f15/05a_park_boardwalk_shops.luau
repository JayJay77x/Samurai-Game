-- Gridiron Park Upgrade — Chunk 05a: Human-Scale Boardwalk Shops & Coastal Surf Deck
-- Builds concrete plazas, 3 proportioned West boardwalk shops (12.5 studs tall:
-- GD SNACK SHACK, GD PRO SHOP, GRIDIRON GRILL with 3D snack/burger roof props),
-- wooden surf deck & leaning surfboards, plus East promenade shops.

local CollectionService = game:GetService("CollectionService")
local PARK_TAG = "GridironPark"
local PY = 0.32

local function tag(inst)
	CollectionService:AddTag(inst, PARK_TAG)
	return inst
end

local mapFolder = workspace:FindFirstChild("Map")
local parkRoot = mapFolder and mapFolder:FindFirstChild("Park")
assert(parkRoot, "Run Chunk 01 first")

local plaza = parkRoot:FindFirstChild("BoardwalkPlaza") or tag(Instance.new("Folder"))
plaza.Name = "BoardwalkPlaza"
plaza.Parent = parkRoot

local function part(parent, name, size, cf, col, mat, opts)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Anchored = name, size, cf, true
	p.Color, p.Material = col, mat
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	if opts then for k, v in pairs(opts) do p[k] = v end end
	p.Parent = parent
	return tag(p)
end

local function box(parent, name, x0, x1, y0, y1, z0, z1, col, mat, opts)
	return part(parent, name, Vector3.new(x1 - x0, y1 - y0, z1 - z0),
		CFrame.new((x0 + x1) * 0.5, (y0 + y1) * 0.5, (z0 + z1) * 0.5), col, mat, opts)
end

local function addSign(p, face, txt, col)
	local sg = tag(Instance.new("SurfaceGui"))
	sg.Face, sg.LightInfluence, sg.Parent = face, 0, p
	local lbl = tag(Instance.new("TextLabel"))
	lbl.Size, lbl.BackgroundTransparency = UDim2.fromScale(1, 1), 1
	lbl.Font, lbl.TextScaled, lbl.TextColor3 = Enum.Font.GothamBlack, true, col
	lbl.TextStrokeTransparency, lbl.Text = 0.2, txt
	lbl.Parent = sg
end

local function buildShop(name, title, x0, x1, wallCol, wallMat, roofCol, accentCol)
	local m = tag(Instance.new("Model"))
	m.Name, m.Parent = name, plaza
	box(m, "Body", x0, x1, PY, 12.2, 427, 450, wallCol, wallMat)
	box(m, "Roof", x0 - 1.2, x1 + 1.2, 12.2, 14.0, 425.8, 451.8, roofCol, Enum.Material.SmoothPlastic)
	local fascia = box(m, "SignBoard", x0 + 3, x1 - 3, 9.6, 12.0, 450, 450.5, Color3.fromRGB(18, 20, 26), Enum.Material.SmoothPlastic)
	addSign(fascia, Enum.NormalId.Back, title, accentCol)
	local counter = box(m, "Counter", x0 + 5, x1 - 5, PY, 3.6, 450, 452.4, Color3.fromRGB(168, 134, 92), Enum.Material.WoodPlanks)
	local pp = tag(Instance.new("ProximityPrompt"))
	pp.ActionText, pp.ObjectText, pp.MaxActivationDistance, pp.RequiresLineOfSight = "Open " .. title, title, 18, false
	pp.Parent = counter
	local win = box(m, "WindowGlow", x0 + 6, x1 - 6, 3.8, 9.2, 449.8, 450.2, Color3.fromRGB(255, 226, 178), Enum.Material.Neon, { Transparency = 0.25, CastShadow = false })
	local pl = tag(Instance.new("PointLight"))
	pl.Color, pl.Brightness, pl.Range, pl.Shadows = Color3.fromRGB(255, 214, 156), 1.5, 26, false
	pl.Parent = win
	return m
end

-- Concrete Plaza Slabs
box(plaza, "WestPlazaSlab", -386, -44, 0, PY, 456, 514, Color3.fromRGB(114, 110, 114), Enum.Material.Concrete)
box(plaza, "WestShopPad", -386, -96, 0, PY, 423, 456, Color3.fromRGB(102, 98, 102), Enum.Material.Concrete)
box(plaza, "EastPlazaSlab", 66, 386, 0, PY, 423, 514, Color3.fromRGB(114, 110, 114), Enum.Material.Concrete)

-- West Boardwalk Shops (human-scale booths matching Image 4)
local s1 = buildShop("Shop_SnackShack", "GD SNACK SHACK", -298, -246, Color3.fromRGB(142, 112, 68), Enum.Material.WoodPlanks, Color3.fromRGB(144, 30, 30), Color3.fromRGB(255, 212, 72))
box(s1, "SnackBase", -276, -268, 14.0, 15.8, 435, 442, Color3.fromRGB(42, 136, 176), Enum.Material.SmoothPlastic)
part(s1, "SnackProp", Vector3.new(6.2, 3.4, 3.4), CFrame.new(-272, 16.8, 438.5), Color3.fromRGB(232, 178, 52), Enum.Material.SmoothPlastic, { Shape = Enum.PartType.Ball })

buildShop("Shop_ProShop", "GD PRO SHOP", -236, -180, Color3.fromRGB(36, 40, 50), Enum.Material.SmoothPlastic, Color3.fromRGB(68, 76, 94), Color3.fromRGB(56, 224, 255))

local s3 = buildShop("Shop_Grill", "GRIDIRON GRILL", -168, -112, Color3.fromRGB(218, 216, 214), Enum.Material.WoodPlanks, Color3.fromRGB(162, 32, 32), Color3.fromRGB(255, 238, 200))
part(s3, "BurgerBot", Vector3.new(1.1, 6.2, 6.2), CFrame.new(-140, 14.55, 438.5) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(214, 152, 66), Enum.Material.SmoothPlastic, { Shape = Enum.PartType.Cylinder })
part(s3, "BurgerPatty", Vector3.new(0.9, 6.5, 6.5), CFrame.new(-140, 15.5, 438.5) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(92, 46, 28), Enum.Material.SmoothPlastic, { Shape = Enum.PartType.Cylinder })
part(s3, "BurgerCheese", Vector3.new(0.35, 6.6, 6.6), CFrame.new(-140, 16.1, 438.5) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(244, 198, 42), Enum.Material.SmoothPlastic, { Shape = Enum.PartType.Cylinder })
part(s3, "BurgerTop", Vector3.new(6.2, 3.6, 6.2), CFrame.new(-140, 17.2, 438.5), Color3.fromRGB(218, 156, 68), Enum.Material.SmoothPlastic, { Shape = Enum.PartType.Ball })

-- Boardwalk wooden surf deck & leaning surfboards (7.5 studs tall)
box(plaza, "SurfDeck", -98, -50, 0, 0.9, 452, 462, Color3.fromRGB(122, 82, 48), Enum.Material.WoodPlanks)
part(plaza, "SurfboardGold", Vector3.new(1.5, 7.6, 0.3), CFrame.new(-74, 4.3, 455) * CFrame.Angles(math.rad(-14), math.rad(12), math.rad(8)), Color3.fromRGB(238, 186, 48), Enum.Material.SmoothPlastic)
part(plaza, "SurfboardTeal", Vector3.new(1.5, 7.2, 0.3), CFrame.new(-66, 4.1, 455) * CFrame.Angles(math.rad(-16), math.rad(-10), math.rad(-6)), Color3.fromRGB(36, 168, 196), Enum.Material.SmoothPlastic)

-- East Promenade Shops
buildShop("Shop_Apparel", "GD APPAREL", 92, 148, Color3.fromRGB(40, 44, 54), Enum.Material.SmoothPlastic, Color3.fromRGB(32, 92, 138), Color3.fromRGB(82, 232, 255))
buildShop("Shop_Customize", "CUSTOMIZE LOUNGE", 162, 218, Color3.fromRGB(52, 42, 48), Enum.Material.Brick, Color3.fromRGB(168, 92, 34), Color3.fromRGB(255, 206, 68))

print("[GridironPark 05a] Built human-scale West & East Boardwalk shops, roof props & surf deck.")

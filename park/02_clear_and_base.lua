-- Chunk 02: Clear GridironPark + Build Foundation & Stadium Boulevard (edit-mode run_code)
-- Destroys ONLY CollectionService "GridironPark"-tagged items, creates Workspace.Map.Park,
-- and builds the grounded concrete base (x in [-400,400], z in [420,1050]) + boulevard (z in [240,420]).

local CS = game:GetService("CollectionService")
local TAG = "GridironPark"

local removed = 0
for _, inst in ipairs(CS:GetTagged(TAG)) do
	if inst and inst.Parent then
		inst:Destroy()
		removed += 1
	end
end

local mapFolder = workspace:FindFirstChild("Map")
if not mapFolder then
	mapFolder = Instance.new("Folder")
	mapFolder.Name = "Map"
	mapFolder.Parent = workspace
end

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
		if opt.CastShadow ~= nil then pt.CastShadow = opt.CastShadow end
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

local function ptLight(p, col, br, rng)
	local l = tag(Instance.new("PointLight"))
	l.Color = col l.Brightness = br l.Range = rng l.Shadows = false l.Parent = p
end

local C_BASE = Color3.fromRGB(132, 134, 136)
local C_LIGHT = Color3.fromRGB(168, 168, 166)
local C_DARK = Color3.fromRGB(88, 92, 96)
local C_ASPH = Color3.fromRGB(48, 50, 54)
local C_STEEL = Color3.fromRGB(46, 50, 56)
local C_BRICK = Color3.fromRGB(136, 68, 56)
local C_LIME = Color3.fromRGB(184, 178, 166)
local C_WARM = Color3.fromRGB(255, 240, 212)

local park = folder("Park", mapFolder)
local root = folder("FoundationAndBoulevard", park)

-- Foundations & Boulevard roadway
box(root, "ParkFoundation", -400, 400, -4, 0, 420, 1050, C_BASE, Enum.Material.Concrete)
box(root, "BoulevardFoundation", -46, 46, -4, 0, 240, 420, C_BASE, Enum.Material.Concrete)
box(root, "BoulevardRoad", -34, 34, 0, 0.2, 240, 420, C_ASPH, Enum.Material.Asphalt)
box(root, "BoulevardWalkWest", -44, -34, 0, 0.8, 240, 420, C_LIGHT, Enum.Material.Concrete)
box(root, "BoulevardWalkEast", 34, 44, 0, 0.8, 240, 420, C_LIGHT, Enum.Material.Concrete)

-- Grounded boulevard streetlamps (zero floating overhead signs)
for i, lz in ipairs({ 260, 305, 350, 395 }) do
	for _, side in ipairs({ -1, 1 }) do
		local lx = side * 39
		local m = model("BoulevardLamp_" .. (side < 0 and "W" or "E") .. "_" .. tostring(i), root)
		cyl(m, "Plinth", lx, lz, 0.8, 4.2, 1.4, C_DARK, Enum.Material.Concrete)
		cyl(m, "Pole", lx, lz, 4.2, 30, 0.65, C_STEEL, Enum.Material.Metal)
		local ax0 = side < 0 and (lx + 0.65) or (lx - 6.5)
		local ax1 = side < 0 and (lx + 6.5) or (lx - 0.65)
		box(m, "Arm", ax0, ax1, 29.0, 30.0, lz - 0.45, lz + 0.45, C_STEEL, Enum.Material.Metal)
		local hx = side < 0 and (lx + 5.3) or (lx - 5.3)
		box(m, "Hood", hx - 1.6, hx + 1.6, 28.4, 29.0, lz - 1.2, lz + 1.2, C_STEEL, Enum.Material.Metal)
		local bulb = box(m, "Lens", hx - 1.2, hx + 1.2, 27.9, 28.4, lz - 0.9, lz + 0.9, C_WARM, Enum.Material.Neon, { CastShadow = false })
		ptLight(bulb, C_WARM, 1.8, 55)
	end
end

-- Grounded brick & limestone park entrance monuments at z = 416
for _, side in ipairs({ -1, 1 }) do
	local mx = side * 40
	local m = model("EntranceMonument_" .. (side < 0 and "W" or "E"), root)
	box(m, "Plinth", mx - 4, mx + 4, 0.8, 4.5, 412, 420, C_LIME, Enum.Material.Concrete)
	box(m, "BrickPier", mx - 3.2, mx + 3.2, 4.5, 22, 412.8, 419.2, C_BRICK, Enum.Material.Brick)
	box(m, "CapStone", mx - 3.8, mx + 3.8, 22, 23.6, 412.2, 419.8, C_LIME, Enum.Material.Concrete)
	local lantern = box(m, "Lantern", mx - 1.8, mx + 1.8, 23.6, 27.2, 414.2, 417.8, C_WARM, Enum.Material.Neon, { CastShadow = false })
	ptLight(lantern, C_WARM, 1.6, 45)
end

print("[GridironPark] Chunk 02 OK: Cleared " .. tostring(removed) .. " old tagged items; built Park base & Boulevard.")

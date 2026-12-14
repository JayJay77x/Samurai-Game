-- Gridiron Park Upgrade — Chunk 02a: Sunset Boulevard Wet Asphalt & Sidewalks
-- Wet glossy asphalt, rain-sheen reflections, double yellow center line,
-- white dashed lane lines, edge lines, 4 crosswalks & raised tiled sidewalks.

local CollectionService = game:GetService("CollectionService")
local PARK_TAG = "GridironPark"

local function tag(inst)
	CollectionService:AddTag(inst, PARK_TAG)
	return inst
end

local mapFolder = workspace:FindFirstChild("Map")
local parkRoot = mapFolder and mapFolder:FindFirstChild("Park")
assert(parkRoot, "Run Chunk 01 first to create Workspace.Map.Park")

local blvd = parkRoot:FindFirstChild("SunsetBoulevard") or tag(Instance.new("Folder"))
blvd.Name = "SunsetBoulevard"
blvd.Parent = parkRoot

local function makeBox(name, x0, x1, y0, y1, z0, z1, color, mat, opts)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = Vector3.new(x1 - x0, y1 - y0, z1 - z0)
	p.CFrame = CFrame.new((x0 + x1) * 0.5, (y0 + y1) * 0.5, (z0 + z1) * 0.5)
	p.Anchored = true
	p.Color = color
	p.Material = mat
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if opts then
		for k, v in pairs(opts) do
			p[k] = v
		end
	end
	p.Parent = blvd
	return tag(p)
end

-- 1. Wet Glossy Asphalt Roadway (x in [-24, 24], z in [240, 1028])
local ROAD_Y = 0.22
makeBox("WetAsphaltRoad", -24, 24, 0, ROAD_Y, 240, 1028, Color3.fromRGB(17, 19, 24), Enum.Material.SmoothPlastic, {
	Reflectance = 0.24,
})

for z = 275, 995, 90 do
	makeBox("WetSheen_" .. z, -18, 18, ROAD_Y, ROAD_Y + 0.015, z - 22, z + 22, Color3.fromRGB(28, 32, 40), Enum.Material.Glass, {
		Reflectance = 0.52,
		Transparency = 0.72,
		CanCollide = false,
		CastShadow = false,
	})
end

-- 2. Double Yellow Center Lines, White Edge Lines & Dashed Lane Dividers
local LINE_Y0, LINE_Y1 = ROAD_Y, ROAD_Y + 0.04
local yellowCol = Color3.fromRGB(240, 186, 36)
local whiteCol = Color3.fromRGB(235, 238, 244)
local lineOpts = { CanCollide = false, CastShadow = false }

local segments = { { 242, 412 }, { 428, 506 }, { 524, 756 }, { 774, 1010 } }
for i, seg in ipairs(segments) do
	makeBox("DoubleYellowL_" .. i, -1.0, -0.52, LINE_Y0, LINE_Y1, seg[1], seg[2], yellowCol, Enum.Material.SmoothPlastic, lineOpts)
	makeBox("DoubleYellowR_" .. i, 0.52, 1.0, LINE_Y0, LINE_Y1, seg[1], seg[2], yellowCol, Enum.Material.SmoothPlastic, lineOpts)
	makeBox("EdgeWhiteW_" .. i, -22.9, -22.3, LINE_Y0, LINE_Y1, seg[1], seg[2], whiteCol, Enum.Material.SmoothPlastic, lineOpts)
	makeBox("EdgeWhiteE_" .. i, 22.3, 22.9, LINE_Y0, LINE_Y1, seg[1], seg[2], whiteCol, Enum.Material.SmoothPlastic, lineOpts)
	for dz = seg[1] + 8, seg[2] - 18, 30 do
		makeBox("DashW_" .. dz, -12.25, -11.75, LINE_Y0, LINE_Y1, dz, dz + 13, whiteCol, Enum.Material.SmoothPlastic, lineOpts)
		makeBox("DashE_" .. dz, 11.75, 12.25, LINE_Y0, LINE_Y1, dz, dz + 13, whiteCol, Enum.Material.SmoothPlastic, lineOpts)
	end
end

-- 3. Four White Zebra Crosswalks
for _, cz in ipairs({ 420, 515, 765, 1018 }) do
	for cx = -19, 19, 4.2 do
		makeBox("Crosswalk_" .. cz .. "_" .. cx, cx - 1.1, cx + 1.1, LINE_Y0, LINE_Y1, cz - 5.5, cz + 5.5, whiteCol, Enum.Material.SmoothPlastic, lineOpts)
	end
end

-- 4. Raised Tiled Sidewalks & Curbs
local SW_Y = 0.68
makeBox("WestSidewalk", -42, -24, 0, SW_Y, 240, 1028, Color3.fromRGB(118, 116, 120), Enum.Material.Concrete)
makeBox("EastSidewalk", 24, 42, 0, SW_Y, 240, 1028, Color3.fromRGB(118, 116, 120), Enum.Material.Concrete)
makeBox("WestCurbTrim", -24.7, -24, 0, SW_Y + 0.08, 240, 1028, Color3.fromRGB(144, 142, 146), Enum.Material.Concrete)
makeBox("EastCurbTrim", 24, 24.7, 0, SW_Y + 0.08, 240, 1028, Color3.fromRGB(144, 142, 146), Enum.Material.Concrete)

for sz = 260, 1020, 24 do
	makeBox("SeamW_" .. sz, -41.8, -24.8, SW_Y, SW_Y + 0.02, sz - 0.12, sz + 0.12, Color3.fromRGB(78, 78, 84), Enum.Material.SmoothPlastic, lineOpts)
	makeBox("SeamE_" .. sz, 24.8, 41.8, SW_Y, SW_Y + 0.02, sz - 0.12, sz + 0.12, Color3.fromRGB(78, 78, 84), Enum.Material.SmoothPlastic, lineOpts)
end

print("[GridironPark 02a] Built wet-asphalt Sunset Boulevard, double yellow lines, crosswalks & raised sidewalks.")

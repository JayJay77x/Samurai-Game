-- Chunk 09: Training Combine Strip (40-Yard Dash + 5 Circular QB Target Rings)
-- Self-contained edit-mode run_code. Grounded laser bollards, zero floating billboards.

local CS = game:GetService("CollectionService")
local TAG = "GridironPark"

local park = workspace:WaitForChild("Map"):WaitForChild("Park")
local old = park:FindFirstChild("TrainingCombine")
if old then old:Destroy() end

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

local function cyl(p, n, cx, cz, y0, y1, r, col, mat, opt)
	local o = opt or {}
	o.Shape = Enum.PartType.Cylinder
	return part(p, n, Vector3.new(y1 - y0, r * 2, r * 2), CFrame.new(cx, (y0 + y1) * 0.5, cz) * CFrame.Angles(0, 0, math.rad(90)), col, mat, o)
end

local function addPrompt(parent, actionText, objText)
	local pp = tag(Instance.new("ProximityPrompt"))
	pp.Name = "Prompt" pp.ActionText = actionText pp.ObjectText = objText
	pp.HoldDuration = 0 pp.MaxActivationDistance = 26 pp.RequiresLineOfSight = false pp.KeyboardKeyCode = Enum.KeyCode.E
	pp.Parent = parent
end

local C_STEEL, C_SMID = Color3.fromRGB(46, 50, 56), Color3.fromRGB(98, 104, 112)
local C_GALV, C_TRIM = Color3.fromRGB(144, 150, 158), Color3.fromRGB(58, 62, 68)
local C_WHITE, C_GREEN, C_GOLD = Color3.fromRGB(238, 240, 242), Color3.fromRGB(58, 196, 104), Color3.fromRGB(228, 182, 54)
local C_BLUE, C_ORG, C_RED = Color3.fromRGB(36, 132, 224), Color3.fromRGB(224, 126, 36), Color3.fromRGB(218, 68, 64)

local combine = folder("TrainingCombine", park)

-- A. 40-Yard Dash Lane (x in [-375, 25], z in [938, 1030]; 9 studs/yd = 360 studs exact)
local dash = folder("Dash40", combine)
box(dash, "TrackSurface", -375, 25, 0, 0.2, 938, 1030, Color3.fromRGB(148, 64, 52), Enum.Material.Asphalt)
local lineOpt = { CanCollide = false, CastShadow = false }
for i, lz in ipairs({ 968.5, 999.5 }) do
	box(dash, "LaneDiv_" .. i, -371, 21, 0.2, 0.26, lz - 0.45, lz + 0.45, C_WHITE, Enum.Material.SmoothPlastic, lineOpt)
end
local bands = { { 940, 968.0 }, { 969.0, 999.0 }, { 1000.0, 1028 } }
for yd = 0, 40, 10 do
	local mx = -355 + yd * 9
	local col = (yd == 0) and C_GREEN or ((yd == 40) and C_GOLD or C_WHITE)
	for bi, b in ipairs(bands) do
		box(dash, string.format("DashLine_%dyd_L%d", yd, bi), mx - 0.6, mx + 0.6, 0.2, 0.26, b[1], b[2], col, Enum.Material.SmoothPlastic, lineOpt)
	end
	cyl(dash, "YardBollard_" .. yd, mx, 1035, 0, 6, 0.85, C_STEEL, Enum.Material.Metal)
end

for _, g in ipairs({ { "Start", -355, C_GREEN }, { "Finish", 5, C_GOLD } }) do
	for _, gz in ipairs({ 934, 1034 }) do
		cyl(dash, g[1] .. "Bollard_" .. gz, g[2], gz, 0, 12, 1.1, C_STEEL, Enum.Material.Metal)
		cyl(dash, g[1] .. "Beacon_" .. gz, g[2], gz, 12, 13.5, 1.15, g[3], Enum.Material.Neon, { CastShadow = false })
	end
end

local startPad = box(dash, "DashStartPad", -372, -357, 0.2, 0.55, 972, 996, C_TRIM, Enum.Material.DiamondPlate, {
	CanCollide = false, Attributes = { CombineStation = "Dash40", CombineRole = "Start" },
})
addPrompt(startPad, "Start 40-Yard Dash", "40-Yard Dash")

box(dash, "DashFinishSensor", 4.6, 5.4, 0.26, 22, 939, 1029, C_GOLD, Enum.Material.SmoothPlastic, {
	CanCollide = false, Transparency = 0.92, CastShadow = false,
	Attributes = { CombineStation = "Dash40", CombineRole = "Finish" },
})

-- B. QB Target Rings Range (x in [45, 375], z in [938, 1030])
local qb = folder("QBTargetRange", combine)
box(qb, "RangeTurf", 45, 375, 0, 0.2, 938, 1030, Color3.fromRGB(46, 110, 48), Enum.Material.Grass)

local throwPad = box(qb, "QBThrowPad", 67, 83, 0.2, 0.55, 976, 992, C_TRIM, Enum.Material.DiamondPlate, {
	Attributes = { CombineStation = "QBTargets", CombineRole = "ThrowPad" },
})
addPrompt(throwPad, "Start QB Target Drill", "QB Target Range")

local targets = {
	{ 155, 958, 18, 100, C_GREEN }, { 200, 1010, 22, 200, C_BLUE },
	{ 245, 984, 26, 300, C_GOLD }, { 290, 956, 30, 400, C_ORG }, { 340, 1008, 34, 500, C_RED },
}
for idx, t in ipairs(targets) do
	local rx, rz, cy, pts, col = t[1], t[2], t[3], t[4], t[5]
	local rm = model("QBTargetRing_" .. idx, qb)
	local outerR = 8.2
	cyl(rm, "StandBase", rx, rz, 0.2, 1.2, 3.2, C_STEEL, Enum.Material.Metal)
	cyl(rm, "StandPost", rx, rz, 1.2, cy - outerR, 0.75, C_SMID, Enum.Material.Metal)
	local segs = 12
	local segLen = (2 * math.pi * outerR) / segs
	for s = 0, segs - 1 do
		local ang = (2 * math.pi * s) / segs
		local cf = CFrame.new(rx, cy + math.cos(ang) * outerR, rz + math.sin(ang) * outerR) * CFrame.Angles(-ang, 0, 0)
		part(rm, "RingSeg_" .. (s + 1), Vector3.new(1.1, 1.1, segLen + 0.15), cf, col, Enum.Material.Neon, { CastShadow = false })
	end
	local sensor = part(rm, "TargetSensor", Vector3.new(0.4, (outerR - 0.8) * 2, (outerR - 0.8) * 2), CFrame.new(rx, cy, rz), col, Enum.Material.SmoothPlastic, {
		Shape = Enum.PartType.Cylinder, CanCollide = false, Transparency = 0.88, CastShadow = false,
		Attributes = { CombineStation = "QBTargets", CombineRole = "TargetRing", TargetIndex = idx, TargetPoints = pts },
	})
	local pl = tag(Instance.new("PointLight"))
	pl.Color = col pl.Brightness = 0.9 pl.Range = 20 pl.Shadows = false pl.Parent = sensor
end

cyl(qb, "BackstopN", 379, 939, 0, 36, 1.0, C_STEEL, Enum.Material.Metal)
cyl(qb, "BackstopS", 379, 1029, 0, 36, 1.0, C_STEEL, Enum.Material.Metal)
box(qb, "BackstopBot", 378.65, 379.35, 0.4, 1.2, 940, 1028, C_STEEL, Enum.Material.Metal)
box(qb, "BackstopTop", 378.55, 379.45, 33.1, 34, 940, 1028, C_STEEL, Enum.Material.Metal)
box(qb, "BackstopNet", 378.88, 379.12, 1.2, 33.1, 940, 1028, C_GALV, Enum.Material.DiamondPlate, { Transparency = 0.72, CastShadow = false })

print("[GridironPark] Chunk 09 OK: Built 40-Yard Dash + 5 circular QB Target Rings. Total GridironPark tagged: " .. tostring(#CS:GetTagged(TAG)))

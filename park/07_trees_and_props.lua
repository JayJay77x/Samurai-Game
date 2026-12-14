-- Chunk 07: Brick Planters with Organic/Creator Store Trees & Urban Park Props (edit-mode run_code)
-- Self-contained. Optional TREE_ASSET_ID via InsertService; organic non-blocky sphere canopy fallback.

local CS = game:GetService("CollectionService")
local InsertService = game:GetService("InsertService")
local TAG = "GridironPark"
local TREE_ASSET_ID = nil -- Optional Creator Store Model ID

local plaza = workspace:WaitForChild("Map"):WaitForChild("Park"):WaitForChild("CentralPlaza")
for _, n in ipairs({ "PlantersAndTrees", "UrbanProps" }) do
	local old = plaza:FindFirstChild(n)
	if old then old:Destroy() end
end

local function tag(i) CS:AddTag(i, TAG) return i end
local function tagTree(r) tag(r) for _, d in ipairs(r:GetDescendants()) do tag(d) end return r end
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

local trTpl = nil
if TREE_ASSET_ID then
	local ok, obj = pcall(function()
		local res = game:GetObjects("rbxassetid://" .. tostring(TREE_ASSET_ID))
		return (res and res[1]) or InsertService:LoadAsset(TREE_ASSET_ID)
	end)
	if ok and obj then
		for _, d in ipairs(obj:GetDescendants()) do
			if d:IsA("LuaSourceContainer") then d:Destroy() elseif d:IsA("BasePart") then d.Anchored = true end
		end
		trTpl = obj
	end
end

local C_STEEL, C_CEDAR, C_BARK = Color3.fromRGB(46, 50, 56), Color3.fromRGB(138, 92, 56), Color3.fromRGB(84, 58, 38)
local C_BRICK, C_SOIL = Color3.fromRGB(136, 68, 56), Color3.fromRGB(68, 52, 38)
local C_LIME, C_DARK, C_TRIM = Color3.fromRGB(184, 178, 166), Color3.fromRGB(88, 92, 96), Color3.fromRGB(58, 62, 68)
local leafCols = { Color3.fromRGB(38, 88, 40), Color3.fromRGB(52, 112, 48), Color3.fromRGB(72, 132, 58) }

local trF = folder("PlantersAndTrees", plaza)
for _, tc in ipairs({
	{ "Tree_NW_Entry", -92, 456 }, { "Tree_NE_Entry", 92, 456 }, { "Tree_NW_Mid", -92, 560 }, { "Tree_NE_Mid", 92, 560 },
	{ "Tree_Mid_W", -92, 685 }, { "Tree_Mid_E", 92, 685 }, { "Tree_SW_Prom", -92, 800 }, { "Tree_SE_Prom", 92, 800 },
}) do
	local tm, cx, cz, r, wt = model(tc[1], trF), tc[2], tc[3], 8, 1.5
	box(tm, "WN", cx - r, cx + r, 0.2, 4.4, cz - r, cz - r + wt, C_BRICK, Enum.Material.Brick)
	box(tm, "WS", cx - r, cx + r, 0.2, 4.4, cz + r - wt, cz + r, C_BRICK, Enum.Material.Brick)
	box(tm, "WW", cx - r, cx - r + wt, 0.2, 4.4, cz - r + wt, cz + r - wt, C_BRICK, Enum.Material.Brick)
	box(tm, "WE", cx + r - wt, cx + r, 0.2, 4.4, cz - r + wt, cz + r - wt, C_BRICK, Enum.Material.Brick)
	box(tm, "Soil", cx - r + wt, cx + r - wt, 0.2, 3.8, cz - r + wt, cz + r - wt, C_SOIL, Enum.Material.Grass)
	if trTpl then
		local c = trTpl:Clone() c.Name = "TreeMesh"
		local w = c:IsA("Model") and c or Instance.new("Model")
		if w ~= c then w.Name = "TreeMesh" c.Parent = w end
		w.Parent = tm
		local cf, sz = w:GetBoundingBox()
		if sz.Y > 0.05 and w.ScaleTo then w:ScaleTo(48 / sz.Y) cf, sz = w:GetBoundingBox() end
		local off = w:GetPivot().Position - Vector3.new(cf.Position.X, cf.Position.Y - sz.Y * 0.5, cf.Position.Z)
		w:PivotTo(CFrame.new(cx, 3.8, cz) * CFrame.Angles(0, math.rad((cx * 7 + cz * 13) % 360), 0) * CFrame.new(off))
		tagTree(w)
	else
		cyl(tm, "TrunkL", cx, cz, 3.8, 17.8, 2.0, C_BARK, Enum.Material.WoodPlanks)
		cyl(tm, "TrunkU", cx, cz, 17.8, 28.8, 1.35, C_BARK, Enum.Material.WoodPlanks)
		for idx, cl in ipairs({ { 0, 32.8, 0, 11.5, 1 }, { -6.5, 30.8, -4.5, 8.2, 2 }, { 6.5, 31.3, -4, 8.4, 1 }, { -5, 31.8, 6, 8, 2 }, { 5.8, 30.8, 5.5, 8.2, 2 }, { 0, 39.3, 0, 8.6, 3 } }) do
			part(tm, "Canopy_" .. idx, Vector3.new(cl[4] * 2, cl[4] * 1.65, cl[4] * 2), CFrame.new(cx + cl[1], cl[2], cz + cl[3]), leafCols[cl[5]], Enum.Material.Grass, { Shape = Enum.PartType.Ball, CanCollide = false })
		end
	end
end

local prF = folder("UrbanProps", plaza)
for _, hs in ipairs({ { "Hydration_C1", -120, 685 }, { "Hydration_C2", 120, 685 } }) do
	local m = model(hs[1], prF)
	box(m, "Base", hs[2] - 2.6, hs[2] + 2.6, 0, 1, hs[3] - 2.2, hs[3] + 2.2, C_DARK, Enum.Material.Concrete)
	box(m, "Body", hs[2] - 1.9, hs[2] + 1.9, 1, 10.2, hs[3] - 1.5, hs[3] + 1.5, C_TRIM, Enum.Material.Metal)
end
for _, tb in ipairs({ { "Bin_NW", -72, 470 }, { "Bin_NE", 72, 470 }, { "Bin_SW", -72, 812 }, { "Bin_SE", 72, 812 } }) do
	local m = model(tb[1], prF)
	cyl(m, "Liner", tb[2], tb[3], 0.2, 6.4, 2.0, C_CEDAR, Enum.Material.WoodPlanks)
	cyl(m, "Lid", tb[2], tb[3], 6.4, 7.6, 2.25, C_STEEL, Enum.Material.Metal)
end
for _, cy in ipairs({ { "Cypress_W", -37, 814 }, { "Cypress_E", 37, 814 } }) do
	local m = model(cy[1], prF)
	cyl(m, "Pot", cy[2], cy[3], 0.2, 4.4, 3.2, C_LIME, Enum.Material.Concrete)
	cyl(m, "Stem", cy[2], cy[3], 4.0, 9.2, 0.8, C_BARK, Enum.Material.WoodPlanks)
	for i, tr in ipairs({ { 11.2, 3.8 }, { 16.7, 3.3 }, { 21.7, 2.6 }, { 26.2, 1.8 } }) do
		part(m, "Leaf_" .. i, Vector3.new(tr[2] * 2, tr[2] * 2.5, tr[2] * 2), CFrame.new(cy[2], tr[1], cy[3]), leafCols[(i % 2) + 1], Enum.Material.Grass, { Shape = Enum.PartType.Ball, CanCollide = false })
	end
end

print("[GridironPark] Chunk 07 OK: Built 8 brick planters with organic trees + urban park props.")

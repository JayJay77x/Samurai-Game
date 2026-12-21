-- Chunk 06: 4 Tiered Stadium Bleachers & 8 Plaza Benches (edit-mode run_code)
-- Self-contained. Supports optional Creator Store IDs via InsertService.

local CS = game:GetService("CollectionService")
local InsertService = game:GetService("InsertService")
local TAG = "GridironPark"
local TOOLBOX_IDS = { Bleachers = nil, Bench = nil }

local plaza = workspace:WaitForChild("Map"):WaitForChild("Park"):WaitForChild("CentralPlaza")
for _, n in ipairs({ "Bleachers", "Benches" }) do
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
	if opt and opt.Shape then pt.Shape = opt.Shape end
	pt.Parent = p
	return pt
end

local function box(p, n, x0, x1, y0, y1, z0, z1, col, mat)
	return part(p, n, Vector3.new(x1 - x0, y1 - y0, z1 - z0), CFrame.new((x0 + x1) * 0.5, (y0 + y1) * 0.5, (z0 + z1) * 0.5), col, mat)
end

local function cyl(p, n, cx, cz, y0, y1, r, col, mat)
	return part(p, n, Vector3.new(y1 - y0, r * 2, r * 2), CFrame.new(cx, (y0 + y1) * 0.5, cz) * CFrame.Angles(0, 0, math.rad(90)), col, mat, { Shape = Enum.PartType.Cylinder })
end

local function loadTB(key)
	local id = TOOLBOX_IDS[key]
	if not id then return nil end
	local ok, obj = pcall(function()
		local res = game:GetObjects("rbxassetid://" .. tostring(id))
		return (res and res[1]) or InsertService:LoadAsset(id)
	end)
	if ok and obj then
		for _, d in ipairs(obj:GetDescendants()) do
			if d:IsA("LuaSourceContainer") then d:Destroy() elseif d:IsA("BasePart") then d.Anchored = true end
		end
		return obj
	end
	return nil
end

local function placeTB(tpl, parent, name, x, groundY, z, targetH, yawDeg)
	local c = tpl:Clone() c.Name = name
	local w = c:IsA("Model") and c or Instance.new("Model")
	if w ~= c then w.Name = name c.Parent = w end
	w.Parent = parent
	local cf, sz = w:GetBoundingBox()
	if targetH and sz.Y > 0.05 and w.ScaleTo then w:ScaleTo(targetH / sz.Y) cf, sz = w:GetBoundingBox() end
	local offset = w:GetPivot().Position - Vector3.new(cf.Position.X, cf.Position.Y - sz.Y * 0.5, cf.Position.Z)
	w:PivotTo(CFrame.new(x, groundY, z) * CFrame.Angles(0, math.rad(yawDeg or 0), 0) * CFrame.new(offset))
	return tagTree(w)
end

local C_STEEL, C_SMID, C_CEDAR = Color3.fromRGB(46, 50, 56), Color3.fromRGB(98, 104, 112), Color3.fromRGB(138, 92, 56)

local blF, blTpl = folder("Bleachers", plaza), loadTB("Bleachers")
for _, bs in ipairs({
	{ "Bleachers_C1_N", -150, -124, 480, 560, -1, 90 }, { "Bleachers_C1_S", -150, -124, 785, 865, -1, 90 },
	{ "Bleachers_C2_N", 124, 150, 480, 560, 1, -90 }, { "Bleachers_C2_S", 124, 150, 785, 865, 1, -90 },
}) do
	if blTpl then placeTB(blTpl, blF, bs[1], (bs[2] + bs[3]) * 0.5, 0, (bs[4] + bs[5]) * 0.5, 22, bs[7]) else
		local bm = model(bs[1], blF)
		local td = (bs[3] - bs[2]) / 3
		for t = 0, 2 do
			local x0 = bs[6] < 0 and (bs[2] + t * td) or (bs[3] - (t + 1) * td)
			local x1, sy = x0 + td, 5.5 + t * 5.0
			for _, sz in ipairs({ bs[4] + 4, (bs[4] + bs[5]) * 0.5, bs[5] - 4 }) do
				cyl(bm, "P_" .. t .. "_" .. math.floor(sz), (x0 + x1) * 0.5, sz, 0, sy - 1.2, 0.75, C_SMID, Enum.Material.Metal)
			end
			box(bm, "Seat_" .. (t + 1), x0 + 0.25, x1 - 0.25, sy - 1.2, sy, bs[4], bs[5], C_CEDAR, Enum.Material.WoodPlanks)
		end
		local bx = bs[6] < 0 and (bs[3] - 0.8) or (bs[2] + 0.8)
		cyl(bm, "RPN", bx, bs[4] + 2, 15.5, 24, 0.55, C_STEEL, Enum.Material.Metal)
		cyl(bm, "RPS", bx, bs[5] - 2, 15.5, 24, 0.55, C_STEEL, Enum.Material.Metal)
		box(bm, "RTop", bx - 0.45, bx + 0.45, 24, 24.9, bs[4] + 1.5, bs[5] - 1.5, C_STEEL, Enum.Material.Metal)
	end
end

local bnF, bnTpl = folder("Benches", plaza), loadTB("Bench")
for _, b in ipairs({
	{ "Bench_NW1", -88, 510, false, 90 }, { "Bench_NW2", -88, 610, false, 90 }, { "Bench_SW1", -88, 755, false, 90 },
	{ "Bench_NE1", 88, 510, false, -90 }, { "Bench_NE2", 88, 610, false, -90 }, { "Bench_SE1", 88, 755, false, -90 },
	{ "Bench_EW", -58, 444, true, 0 }, { "Bench_EE", 58, 444, true, 0 },
}) do
	if bnTpl then placeTB(bnTpl, bnF, b[1], b[2], 0.2, b[3], 12, b[5]) else
		local bm, cx, cz = model(b[1], bnF), b[2], b[3]
		if b[4] then
			cyl(bm, "LL", cx - 8, cz, 0.2, 5.2, 0.7, C_STEEL, Enum.Material.Metal)
			cyl(bm, "LR", cx + 8, cz, 0.2, 5.2, 0.7, C_STEEL, Enum.Material.Metal)
			box(bm, "Seat", cx - 11, cx + 11, 5.2, 6.4, cz - 3.4, cz + 3.4, C_CEDAR, Enum.Material.WoodPlanks)
			box(bm, "Back", cx - 11, cx + 11, 6.4, 12.4, cz + 2.3, cz + 3.4, C_CEDAR, Enum.Material.WoodPlanks)
		else
			cyl(bm, "LN", cx, cz - 8, 0.2, 5.2, 0.7, C_STEEL, Enum.Material.Metal)
			cyl(bm, "LS", cx, cz + 8, 0.2, 5.2, 0.7, C_STEEL, Enum.Material.Metal)
			box(bm, "Seat", cx - 3.4, cx + 3.4, 5.2, 6.4, cz - 11, cz + 11, C_CEDAR, Enum.Material.WoodPlanks)
			local bx0 = cx < 0 and (cx - 3.4) or (cx + 2.3)
			box(bm, "Back", bx0, bx0 + 1.1, 6.4, 12.4, cz - 11, cz + 11, C_CEDAR, Enum.Material.WoodPlanks)
		end
	end
end

print("[GridironPark] Chunk 06 OK: Built 4 tiered bleachers and 8 plaza benches.")

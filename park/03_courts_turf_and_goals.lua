-- Chunk 03: Pickup Courts Turf, Yard Lines, Hash Marks & Goalposts (edit-mode run_code)
-- Self-contained. Supports optional Creator Store GOALPOST_ASSET_ID via InsertService.

local CS = game:GetService("CollectionService")
local InsertService = game:GetService("InsertService")
local TAG = "GridironPark"
local GOALPOST_ASSET_ID = nil -- Optional Creator Store Model ID

local park = workspace:WaitForChild("Map"):WaitForChild("Park")
for _, n in ipairs({ "PickupCourt_1", "PickupCourt_2" }) do
	local old = park:FindFirstChild(n)
	if old then old:Destroy() end
end

local function tag(i) CS:AddTag(i, TAG) return i end
local function tagTree(r) tag(r) for _, d in ipairs(r:GetDescendants()) do tag(d) end return r end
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

local function buildGoalpost(p, n, cx, gz)
	if GOALPOST_ASSET_ID then
		local ok, m = pcall(function() return InsertService:LoadAsset(GOALPOST_ASSET_ID) end)
		if ok and m then
			for _, d in ipairs(m:GetDescendants()) do
				if d:IsA("LuaSourceContainer") then d:Destroy() elseif d:IsA("BasePart") then d.Anchored = true end
			end
			m.Name = n m.Parent = p
			local cf, sz = m:GetBoundingBox()
			if sz.Y > 0.1 and m.ScaleTo then m:ScaleTo(72 / sz.Y) cf, sz = m:GetBoundingBox() end
			m:PivotTo(CFrame.new(cx, 0.2 + sz.Y * 0.5, gz))
			return tagTree(m)
		end
	end
	local gp = model(n, p)
	local gold = Color3.fromRGB(232, 188, 38)
	cyl(gp, "BasePad", cx, gz, 0.2, 14, 1.7, Color3.fromRGB(30, 56, 104), Enum.Material.SmoothPlastic)
	cyl(gp, "Post", cx, gz, 14, 30, 0.9, gold, Enum.Material.Metal)
	part(gp, "Crossbar", Vector3.new(24, 1.5, 1.5), CFrame.new(cx, 30.75, gz), gold, Enum.Material.Metal, { Shape = Enum.PartType.Cylinder })
	cyl(gp, "UpL", cx - 11.4, gz, 31.5, 72, 0.65, gold, Enum.Material.Metal)
	cyl(gp, "UpR", cx + 11.4, gz, 31.5, 72, 0.65, gold, Enum.Material.Metal)
	box(gp, "FlagL", cx - 14.2, cx - 12.05, 70.6, 71.8, gz - 0.12, gz + 0.12, Color3.fromRGB(224, 126, 36), Enum.Material.SmoothPlastic, { CastShadow = false })
	box(gp, "FlagR", cx + 12.05, cx + 14.2, 70.6, 71.8, gz - 0.12, gz + 0.12, Color3.fromRGB(224, 126, 36), Enum.Material.SmoothPlastic, { CastShadow = false })
end

local courts = {
	{ 1, -270, Color3.fromRGB(30, 56, 104), Color3.fromRGB(168, 122, 32) },
	{ 2, 270, Color3.fromRGB(132, 38, 42), Color3.fromRGB(36, 78, 146) },
}
local white = Color3.fromRGB(238, 240, 242)
local opt = { CanCollide = false, CastShadow = false }

for _, c in ipairs(courts) do
	local ci, cx, hCol, aCol = c[1], c[2], c[3], c[4]
	local cm = model("PickupCourt_" .. tostring(ci), park)
	local x0, x1, z0, z1 = cx - 110, cx + 110, 460, 910

	box(cm, "EndZone_Home", x0, x1, 0, 0.2, z0, z0 + 45, hCol, Enum.Material.Grass)
	for i = 0, 7 do
		local tCol = (i % 2 == 0) and Color3.fromRGB(56, 126, 58) or Color3.fromRGB(46, 110, 48)
		box(cm, "Stripe_" .. tostring(i + 1), x0, x1, 0, 0.2, z0 + 45 + i * 45, z0 + 90 + i * 45, tCol, Enum.Material.Grass)
	end
	box(cm, "EndZone_Away", x0, x1, 0, 0.2, z1 - 45, z1, aCol, Enum.Material.Grass)

	box(cm, "SideW", x0 + 1, x0 + 2.6, 0.2, 0.26, z0 + 1, z1 - 1, white, Enum.Material.SmoothPlastic, opt)
	box(cm, "SideE", x1 - 2.6, x1 - 1, 0.2, 0.26, z0 + 1, z1 - 1, white, Enum.Material.SmoothPlastic, opt)
	box(cm, "EndN", x0 + 2.6, x1 - 2.6, 0.2, 0.26, z0 + 1, z0 + 2.6, white, Enum.Material.SmoothPlastic, opt)
	box(cm, "EndS", x0 + 2.6, x1 - 2.6, 0.2, 0.26, z1 - 2.6, z1 - 1, white, Enum.Material.SmoothPlastic, opt)
	for i = 0, 8 do
		local lz = z0 + 45 + i * 45
		local lw = (i == 0 or i == 4 or i == 8) and 1.8 or 1.0
		box(cm, "YL_" .. tostring(i * 5), x0 + 2.6, x1 - 2.6, 0.2, 0.26, lz - lw * 0.5, lz + lw * 0.5, white, Enum.Material.SmoothPlastic, opt)
	end
	for seg = 0, 7 do
		for yOff = 1, 4 do
			local hz = z0 + 45 + seg * 45 + yOff * 9
			box(cm, "HL_" .. seg .. "_" .. yOff, cx - 34, cx - 30, 0.2, 0.26, hz - 0.35, hz + 0.35, white, Enum.Material.SmoothPlastic, opt)
			box(cm, "HR_" .. seg .. "_" .. yOff, cx + 30, cx + 34, 0.2, 0.26, hz - 0.35, hz + 0.35, white, Enum.Material.SmoothPlastic, opt)
		end
	end

	buildGoalpost(cm, "GoalpostNorth", cx, z0 + 8)
	buildGoalpost(cm, "GoalpostSouth", cx, z1 - 8)
end

print("[GridironPark] Chunk 03 OK: Built both 450x220 turf fields, lines, hashes, and goalposts.")

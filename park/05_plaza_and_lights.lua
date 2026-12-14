-- Chunk 05: Central Slate Plaza, ParkSpawn1..4 & 8 Grounded Floodlight Towers (edit-mode run_code)
-- Self-contained. Optional FLOODLIGHT_ASSET_ID Creator Store hook via InsertService.

local CS = game:GetService("CollectionService")
local InsertService = game:GetService("InsertService")
local TAG = "GridironPark"
local FLOODLIGHT_ASSET_ID = nil -- Optional Creator Store Model ID

local park = workspace:WaitForChild("Map"):WaitForChild("Park")
local plaza = park:FindFirstChild("CentralPlaza")
if plaza then plaza:Destroy() end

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
		if opt.Transparency ~= nil then pt.Transparency = opt.Transparency end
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

local flTpl = nil
if FLOODLIGHT_ASSET_ID then
	local ok, obj = pcall(function()
		local res = game:GetObjects("rbxassetid://" .. tostring(FLOODLIGHT_ASSET_ID))
		return (res and res[1]) or InsertService:LoadAsset(FLOODLIGHT_ASSET_ID)
	end)
	if ok and obj then
		for _, d in ipairs(obj:GetDescendants()) do
			if d:IsA("LuaSourceContainer") then d:Destroy() elseif d:IsA("BasePart") then d.Anchored = true end
		end
		flTpl = obj
	end
end

local C_SLATE = Color3.fromRGB(76, 80, 86)
local C_TRIM = Color3.fromRGB(58, 62, 68)
local C_LIME = Color3.fromRGB(184, 178, 166)
local C_DARK = Color3.fromRGB(88, 92, 96)
local C_STEEL = Color3.fromRGB(46, 50, 56)
local C_SGALV = Color3.fromRGB(144, 150, 158)
local C_WARM = Color3.fromRGB(255, 240, 212)

plaza = folder("CentralPlaza", park)
box(plaza, "PlazaN", -112, 112, 0, 0.2, 424, 661, C_SLATE, Enum.Material.Concrete)
box(plaza, "PlazaS", -112, 112, 0, 0.2, 709, 822, C_SLATE, Enum.Material.Concrete)
box(plaza, "PlazaMW", -112, -24, 0, 0.2, 661, 709, C_SLATE, Enum.Material.Concrete)
box(plaza, "PlazaME", 24, 112, 0, 0.2, 661, 709, C_SLATE, Enum.Material.Concrete)
box(plaza, "HubN", -24, 24, 0, 0.2, 661, 664, C_LIME, Enum.Material.Concrete)
box(plaza, "HubS", -24, 24, 0, 0.2, 706, 709, C_LIME, Enum.Material.Concrete)
box(plaza, "HubW", -24, -21, 0, 0.2, 664, 706, C_LIME, Enum.Material.Concrete)
box(plaza, "HubE", 21, 24, 0, 0.2, 664, 706, C_LIME, Enum.Material.Concrete)
box(plaza, "HubC", -21, 21, 0, 0.2, 664, 706, C_TRIM, Enum.Material.SmoothPlastic)

local spF = folder("Spawns", plaza)
for _, sc in ipairs({ { "ParkSpawn1", -42, 646 }, { "ParkSpawn2", 42, 646 }, { "ParkSpawn3", -42, 724 }, { "ParkSpawn4", 42, 724 } }) do
	local sp = tag(Instance.new("SpawnLocation"))
	sp.Name = sc[1] sp.Size = Vector3.new(16, 0.4, 16) sp.CFrame = CFrame.new(sc[2], 0.4, sc[3])
	sp.Anchored = true sp.CanCollide = true sp.Neutral = true sp.Duration = 0
	sp.Material = Enum.Material.Concrete sp.Color = C_DARK
	sp.TopSurface = Enum.SurfaceType.Smooth sp.BottomSurface = Enum.SurfaceType.Smooth
	sp.Parent = spF
end

local flF = folder("FloodlightTowers", plaza)
for _, ls in ipairs({
	{ "FL_NW_Out", -392, 535, Enum.NormalId.Right, 90 }, { "FL_SW_Out", -392, 835, Enum.NormalId.Right, 90 },
	{ "FL_NE_Out", 392, 535, Enum.NormalId.Left, -90 }, { "FL_SE_Out", 392, 835, Enum.NormalId.Left, -90 },
	{ "FL_NW_Plz", -118, 456, Enum.NormalId.Left, -90 }, { "FL_NE_Plz", 118, 456, Enum.NormalId.Right, 90 },
	{ "FL_SW_Plz", -118, 904, Enum.NormalId.Left, -90 }, { "FL_SE_Plz", 118, 904, Enum.NormalId.Right, 90 },
}) do
	local tx, tz, aim = ls[2], ls[3], ls[4]
	if flTpl then
		local m = flTpl:Clone() m.Name = ls[1] m.Parent = flF
		local cf, sz = m:GetBoundingBox()
		if sz.Y > 0.1 and m.ScaleTo then m:ScaleTo(96 / sz.Y) cf, sz = m:GetBoundingBox() end
		m:PivotTo(CFrame.new(tx, sz.Y * 0.5, tz) * CFrame.Angles(0, math.rad(ls[5]), 0))
		tagTree(m)
		local em = part(m, "Emitter", Vector3.new(2, 2, 2), CFrame.new(tx, 92, tz), C_WARM, Enum.Material.Neon, { CanCollide = false, Transparency = 1 })
		local pl = tag(Instance.new("PointLight")) pl.Color = C_WARM pl.Brightness = 2.2 pl.Range = 60 pl.Parent = em
		local sl = tag(Instance.new("SpotLight")) sl.Face = aim sl.Color = C_WARM sl.Brightness = 2.8 sl.Range = 60 sl.Angle = 120 sl.Shadows = true sl.Parent = em
	else
		local t = model(ls[1], flF)
		cyl(t, "Plinth", tx, tz, 0, 6, 3.4, C_DARK, Enum.Material.Concrete)
		cyl(t, "LowMast", tx, tz, 6, 52, 1.6, C_STEEL, Enum.Material.Metal)
		cyl(t, "UpMast", tx, tz, 52, 92, 1.05, C_SGALV, Enum.Material.Metal)
		box(t, "CrossArm", tx - 1.5, tx + 1.5, 92, 94.2, tz - 10, tz + 10, C_STEEL, Enum.Material.Metal)
		for i = -1, 1 do
			local fz = tz + i * 6.5
			box(t, "H_" .. (i + 2), tx - 1.8, tx + 1.8, 94.2, 98.2, fz - 2.2, fz + 2.2, C_STEEL, Enum.Material.Metal)
			local l0 = (aim == Enum.NormalId.Right) and (tx + 1.8) or (tx - 2.2)
			local lens = box(t, "L_" .. (i + 2), l0, l0 + 0.4, 94.6, 97.8, fz - 1.8, fz + 1.8, C_WARM, Enum.Material.Neon, { CanCollide = false, CastShadow = false })
			if i == 0 then
				local pl = tag(Instance.new("PointLight")) pl.Color = C_WARM pl.Brightness = 2.2 pl.Range = 60 pl.Parent = lens
				local sl = tag(Instance.new("SpotLight")) sl.Face = aim sl.Color = C_WARM sl.Brightness = 2.8 sl.Range = 60 sl.Angle = 120 sl.Shadows = true sl.Parent = lens
			end
		end
	end
end

print("[GridironPark] Chunk 05 OK: Built Central Plaza, ParkSpawn1..4, and 8 floodlight towers.")

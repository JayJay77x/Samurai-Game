-- Studio command bar, edit mode. Build three walk-in shops with open doorways.
local map = assert(workspace:FindFirstChild("Map"), "Run Main Place Center chunk 01")
local plaza = assert(map:FindFirstChild("MainPlaceCenter"), "Run chunk 01")
local builder = assert(game:GetService("ServerStorage"):FindFirstChild("GridironPlazaBuilder"), "Run chunk 01")
local B = require(builder)
local rgb, mat = Color3.fromRGB, Enum.Material
local shops = B.section(plaza, "Storefronts")
local line = rgb(54, 50, 44)

for _, spec in ipairs({
	{"GDProShop", "GD PRO SHOP", "01  /  TEAM OUTFITTERS", -56, rgb(82, 96, 106), rgb(195, 151, 81), mat.Metal},
	{"BarberAndLookStudio", "BARBER & LOOK STUDIO", "02  /  THE CHAIR", 0, rgb(108, 66, 52), rgb(199, 123, 87), mat.Brick},
	{"GearAndBallVault", "GEAR & BALL VAULT", "03  /  EQUIPMENT ARCHIVE", 56, rgb(61, 76, 69), rgb(156, 175, 129), mat.Slate},
}) do
	local id, title, subtitle, cx, wall, accent, cladding = table.unpack(spec)
	local m = B.new(shops, "Model", id)
	local function box(name, x0, x1, y0, y1, z0, z1, color, material, solid)
		return B.box(m, name, x0+cx, x1+cx, y0+B.floor, y1+B.floor, z0, z1, color, material, solid)
	end
	box("RearWall", -20, 20, 0, 15, 142, 143, wall, cladding, true)
	for _, side in ipairs({-1, 1}) do
		local left, right = if side == -1 then -20 else 19, if side == -1 then -19 else 20
		box("SideWall", left, right, 0, 15, 143, 185, wall, cladding, true)
		local xa, xb = if side == -1 then -19 else 6, if side == -1 then -6 else 19
		box("SillWall", xa, xb, 0, 3.1, 184, 185, wall, cladding, true)
		box("WindowHead", xa, xb, 10.2, 11, 184, 185, wall, cladding, true)
		local glass = box("ShowWindow", xa, xb, 3.1, 10.2, 184.42, 184.62, rgb(192, 193, 172), mat.Glass, true)
		glass.Transparency, glass.Reflectance = 0.55, 0.08
		for _, x in ipairs({xa+0.2, (xa+xb)/2, xb-0.2}) do
			box("Mullion", x-0.12, x+0.12, 3.1, 10.2, 184.6, 185, B.ink, mat.Metal, false)
		end
		local jamb = side*6
		box("DoorJamb", jamb-0.23, jamb+0.23, 0, 11, 183.8, 185.3, accent, mat.Metal, false)
		for _, z in ipairs({151, 168, 180}) do
			local x = side*10
			local lens = box("CeilingLens", x-1.6, x+1.6, 14.4, 14.6, z-0.45, z+0.45, B.warm, mat.Neon, false)
			B.light(lens, "WarmDownlight", Enum.NormalId.Bottom, 24, 2.1, 110)
		end
	end
	box("Roof", -20.6, 20.6, 14.6, 15.6, 141.5, 185.7, B.ink, mat.Metal, true)
	box("Header", -19, 19, 11, 14.6, 184, 185.15, B.ink, mat.Metal, true)
	local fascia = box("Fascia", -18.5, 18.5, 11.3, 14.45, 185.15, 185.37, B.ink, mat.Metal, false)
	B.sign(fascia, Enum.NormalId.Back, title, B.warm)
	box("Canopy", -19.4, 19.4, 10.5, 11, 185, 189, B.ink, mat.Metal, true)
	box("CanopyTrim", -19.4, 19.4, 10.58, 10.92, 188.94, 189.08, accent, mat.Metal, false)
	local awningLight = box("CanopyLens", -17, 17, 10.42, 10.5, 188, 188.25, B.warm, mat.Neon, false)
	B.light(awningLight, "CanopyWash", Enum.NormalId.Bottom, 17, 1.4, 112)
	local marker = box("ShopNumber", -5.6, 5.6, 0.02, 0.045, 179, 183, line, mat.Slate, false)
	B.sign(marker, Enum.NormalId.Top, subtitle, B.warm)
end
print("[Main Place Center] Three walk-in storefronts installed")

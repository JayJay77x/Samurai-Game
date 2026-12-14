-- Studio command bar, edit mode. Install the plaza foundation and build helpers.
local storage = game:GetService("ServerStorage")
local map = assert(workspace:FindFirstChild("Map"), "Install the f15 Park first")
local park = assert(map:FindFirstChild("Park"), "Install the f15 Park first")
local boulevard = park:FindFirstChild("SunsetBoulevard")
assert(boulevard and boulevard:FindFirstChild("EastSidewalk"), "Install f15 Sunset Boulevard first")

local source = [=[
local M = {}
local rgb, mat = Color3.fromRGB, Enum.Material
M.gold, M.warm, M.ink = rgb(194, 150, 87), rgb(255, 223, 177), rgb(29, 35, 40)
M.floor = 0.68

function M.new(parent, class, name)
	local item = Instance.new(class)
	item.Name, item.Parent = name, parent
	return item
end

function M.part(parent, name, size, cf, color, material, solid)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame = name, size, cf
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, solid, false, solid
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Color, p.Material = color, material
	p.CastShadow = material ~= mat.Neon
	p.Parent = parent
	return p
end

function M.box(parent, name, x0, x1, y0, y1, z0, z1, color, material, solid)
	return M.part(parent, name, Vector3.new(x1-x0, y1-y0, z1-z0),
		CFrame.new((x1+x0)/2, (y1+y0)/2, (z1+z0)/2), color, material, solid)
end

function M.sign(p, face, title, color)
	local faceGui = M.new(p, "SurfaceGui", "Sign")
	faceGui.Face, faceGui.LightInfluence = face, 0.25
	local text = M.new(faceGui, "TextLabel", "Title")
	text.Size, text.Position = UDim2.fromScale(0.92, 0.78), UDim2.fromScale(0.04, 0.11)
	text.Text, text.TextColor3, text.TextScaled = title, color, true
	text.BackgroundTransparency, text.Font = 1, Enum.Font.GothamBold
end

function M.light(p, name, face, range, brightness, angle)
	local light = M.new(p, "SpotLight", name)
	light.Color, light.Face, light.Range = M.warm, face, range
	light.Brightness, light.Angle, light.Shadows = brightness, angle, false
end

function M.section(root, name)
	local old = root:FindFirstChild(name)
	if old then old:Destroy() end
	return M.new(root, "Folder", name)
end
return M
]=]

local old = map:FindFirstChild("MainPlaceCenter")
assert(not old or old:GetAttribute("GridironPlaza") == true, "MainPlaceCenter name already in use")
local helper = storage:FindFirstChild("GridironPlazaBuilder")
assert(not helper or helper:GetAttribute("GridironPlaza") == true, "GridironPlazaBuilder name already in use")
if helper then helper:Destroy() end
helper = Instance.new("ModuleScript")
helper.Name, helper.Source = "GridironPlazaBuilder", source
helper:SetAttribute("GridironPlaza", true)
helper.Parent = storage
local plaza = old or Instance.new("Model")
plaza.Name = "MainPlaceCenter"
plaza:SetAttribute("GridironPlaza", true)
plaza.Parent = map

local B = require(helper)
local out = B.section(plaza, "Concourse")
local box, rgb, mat = B.box, Color3.fromRGB, Enum.Material
local y = B.floor
box(out, "ConcourseSlab", -86, 86, -1, y, 136, 208, rgb(121, 116, 105), mat.Concrete, true)
for _, side in ipairs({-1, 1}) do
	local x0, x1 = if side < 0 then -42 else 11, if side < 0 then -11 else 42
	box(out, "BoulevardLanding", x0, x1, -1, y, 208, 240, rgb(121, 116, 105), mat.Concrete, true)
	box(out, "BorderInlay", side*81-0.18, side*81+0.18, y, y+0.02, 137, 207,
		B.gold, mat.Metal, false)
	for _, z in ipairs({194, 203}) do
		local x = 76*side
		box(out, "Bollard", x-0.38, x+0.38, y, 4, z-0.38, z+0.38, B.ink, mat.Metal, true)
		local lens = box(out, "BollardLens", x-0.32, x+0.32, 3.53, 3.76, z-0.39, z+0.39, B.warm, mat.Neon, false)
		local glow = B.new(lens, "PointLight", "BollardGlow")
		glow.Color, glow.Brightness, glow.Range = B.warm, 0.8, 12
	end
end
for z = 187, 207, 5 do
	box(out, "ExpansionJoint", -81, 81, y, y+0.014, z-0.05, z+0.05, rgb(63, 61, 57), mat.Concrete, false)
end
local seal = box(out, "ConcourseSeal", -9, 9, y, y+0.027, 192, 201, B.ink, mat.Slate, false)
B.sign(seal, Enum.NormalId.Top, "GD  /  MAIN PLACE", B.warm)
print("[Main Place Center] Concourse and Sunset Boulevard landing installed")

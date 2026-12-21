-- Studio command bar, edit mode. Open the park storefronts and ground Main Place Center interiors.
local cs = game:GetService("CollectionService")
local map = assert(workspace:FindFirstChild("Map"), "Missing Workspace.Map")
local park = map:FindFirstChild("Park")
local plaza = park and park:FindFirstChild("BoardwalkPlaza")
local city = map:FindFirstChild("CityCenter")
local shops = city and city:FindFirstChild("Shops")
assert(plaza or shops, "Missing f15 BoardwalkPlaza and CityCenter.Shops")

local function part(parent, name, size, cf, material, color, tag)
	local p = parent:FindFirstChild(name) or Instance.new("Part")
	assert(p:IsA("BasePart"), name .. " must be a part")
	p.Name, p.Size, p.CFrame, p.Anchored = name, size, cf, true
	p.Material, p.Color = material, color
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Parent = parent
	cs:AddTag(p, tag)
	return p
end
local V3, rgb, mat = Vector3.new, Color3.fromRGB, Enum.Material

local function openBoardwalk(shop, body)
	local cf, size = body.CFrame, body.Size
	local w, h, d = size.X, size.Y, size.Z
	local function shell(name, sx, sy, sz, x, y, z, material, color)
		return part(shop, name, V3(sx, sy, sz), cf * CFrame.new(x, y - h / 2, z),
			material or body.Material, color or body.Color, "GridironPark")
	end
	local door = 8
	local wing = (w - door) / 2
	local walkHeight = 0.18
	shell("WalkableFloor", w, walkHeight, d, 0, walkHeight / 2, 0, mat.WoodPlanks, rgb(143, 108, 72))
	shell("RearWall", w, h, 0.6, 0, h / 2, 0.3 - d / 2)
	for _, side in ipairs({ -1, 1 }) do
		shell(if side < 0 then "WestWall" else "EastWall", 0.6, h, d - 1.2, side * (w / 2 - 0.3), h / 2, 0)
		shell(if side < 0 then "FrontWest" else "FrontEast", wing, h, 0.6, side * (door / 2 + wing / 2), h / 2, d / 2 - 0.3)
	end
	shell("DoorLintel", door, h - 8.5, 0.6, 0, (h + 8.5) / 2, d / 2 - 0.3)
	shell("Threshold", door, walkHeight, 1.3, 0, walkHeight / 2, d / 2 + 0.65, mat.Concrete, rgb(130, 125, 117))
	body.Transparency, body.CanCollide, body.CanTouch, body.CanQuery, body.CastShadow = 1, false, false, false, false
	local counter = shop:FindFirstChild("Counter")
	if counter and counter:IsA("BasePart") then
		counter.Size = V3(math.min(15, w * 0.32), counter.Size.Y, 2.4)
		counter.CFrame = cf * CFrame.new(w * 0.25, -h / 2 + walkHeight + counter.Size.Y / 2, -d / 2 + 4.5)
	end
	local window = shop:FindFirstChild("WindowGlow")
	if window and window:IsA("BasePart") then
		window.Transparency, window.CanCollide, window.CanTouch, window.CanQuery = 1, false, false, false
		local fixture = shell("CeilingFixture", 6, 0.25, 2, 0, h - 0.125, 0, mat.SmoothPlastic, rgb(252, 222, 170))
		local light = window:FindFirstChildOfClass("PointLight")
		if light then light.Parent = fixture end
	end
	local cheese = shop:FindFirstChild("BurgerCheese")
	local burger = shop:FindFirstChild("BurgerTop")
	if cheese and burger then
		local y = cheese.CFrame.Position.Y + cheese.Size.X / 2
		burger.CFrame += V3(0, y + burger.Size.Y / 2 - burger.CFrame.Position.Y, 0)
	end
	local snack = shop:FindFirstChild("SnackProp")
	if snack then snack.CanCollide = false end
end

local function halfHeight(p)
	local cf, size = p.CFrame, p.Size
	return (math.abs(cf.RightVector.Y) * size.X + math.abs(cf.UpVector.Y) * size.Y
		+ math.abs(cf.LookVector.Y) * size.Z) / 2
end
local function bottom(p)
	return p.CFrame.Position.Y - halfHeight(p)
end
local function groundCity(shop, floor)
	local frame, size = floor.CFrame, floor.Size
	local floorTop = frame.Position.Y + size.Y / 2
	floor.Anchored, floor.CanCollide = true, true
	local width = shop:GetAttribute("DoorWidth") or 12
	local depth = 8
	part(shop, "EntryLanding", V3(width, size.Y, depth), frame * CFrame.new(0, 0, (size.Z + depth) / 2),
		mat.Concrete, rgb(136, 131, 121), "GridironCity")
	for _, interior in ipairs(shop:GetChildren()) do
		if interior.Name ~= "Interior" then continue end
		for _, item in ipairs(interior:GetChildren()) do
			local geometry = if item:IsA("BasePart") then { item } else item:GetDescendants()
			local yMin = math.huge
			for _, p in ipairs(geometry) do
				if p:IsA("BasePart") then yMin = math.min(yMin, bottom(p)) end
			end
			if yMin == math.huge then continue end
			local lift = V3(0, floorTop - yMin, 0)
			for _, p in ipairs(geometry) do
				if p:IsA("BasePart") then
					p.CFrame += lift
					p.Anchored = true
				end
			end

		end
	end
end

local opened, grounded = 0, 0
if plaza then
	for _, shop in ipairs(plaza:GetChildren()) do
		local body = shop:FindFirstChild("Body")
		if shop:IsA("Model") and shop.Name:match("^Shop_") and body and body:IsA("BasePart") then
			openBoardwalk(shop, body)
			opened += 1
		end
	end
end
if shops then
	for _, shop in ipairs(shops:GetChildren()) do
		local floor = shop:FindFirstChild("Floor")
		if shop:IsA("Model") and shop:GetAttribute("ShopId") and floor and floor:IsA("BasePart") then
			groundCity(shop, floor)
			grounded += 1
		end
	end
end
assert(opened + grounded > 0, "No supported storefronts found")
print(("[Gridiron f17] Opened %d park storefronts and grounded %d Main Place Center shops"):format(opened, grounded))

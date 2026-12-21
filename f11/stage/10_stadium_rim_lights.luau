local run = game:GetService("RunService")
if run:IsRunning() or (game.PlaceId ~= 113912396823399 and game.PlaceId ~= 0) then
	warn("[GridironBackdrop][10] Run in Studio Edit mode on Gridiron only.")
	return
end

local stage = assert(workspace:FindFirstChild("GridironShowcaseStage"), "Run stage chunk 01 first.")
local stands = stage:FindFirstChild("StadiumStands")
local roof = stands and stands:FindFirstChild("StadiumRoofCanopy", true)
assert(roof and roof:IsA("BasePart"), "Run stage chunk 03 first.")

local owner = "GridironRimLights10"
local name = "StadiumLightsUpgrade"
local function owned(parent, class, itemName)
	local item = parent:FindFirstChild(itemName)
	assert(not item or (item:IsA(class) and item:GetAttribute("ChunkOwner") == owner), itemName .. " is not owned by chunk 10")
	if not item then
		item = Instance.new(class)
		item.Name = itemName
		item:SetAttribute("ChunkOwner", owner)
		item.Parent = parent
	end
	return item
end

local lights = owned(stage, "Folder", name)
local steel = Color3.fromRGB(36, 42, 53)
local lens = Color3.fromRGB(255, 245, 223)
local wash = Color3.fromRGB(255, 242, 220)
local function part(parent, partName, cf, size, material, color)
	local p = owned(parent, "Part", partName)
	p.Anchored = true
	p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = false, false, false, false
	p.CFrame, p.Size, p.Material, p.Color = cf, size, material, color
	return p
end

for index, t in ipairs({ -0.38, -0.23, -0.075, 0.075, 0.23, 0.38 }) do
	local bank = owned(lights, "Model", string.format("RimBank_%02d", index))
	local lip = roof.CFrame * CFrame.new(t * roof.Size.X, -roof.Size.Y / 2, roof.Size.Z / 2 - 1.1)
	local center = lip.Position - Vector3.new(0, 2.6, 0)
	local facing = CFrame.lookAt(center, center + Vector3.new(-t * 13, -23, 40))

	for side = -1, 1, 2 do
		part(bank, "Hanger_" .. (side < 0 and "L" or "R"), lip * CFrame.new(3.3 * side, -1.25, 0),
			Vector3.new(0.42, 2.8, 0.55), Enum.Material.Metal, steel)
	end
	local housing = part(bank, "Housing", facing, Vector3.new(9.4, 4.5, 0.72), Enum.Material.Metal, steel)
	for row = 1, 2 do
		for column = 1, 3 do
			local socket = facing * CFrame.new((column - 2) * 2.95, (row - 1.5) * 2.02, -0.47)
			local id = ("%d_%d"):format(row, column)
			part(bank, "Bezel_" .. id, socket, Vector3.new(2.72, 1.84, 0.38), Enum.Material.Metal, steel)
			part(bank, "Lens_" .. id, socket * CFrame.new(0, 0, -0.23),
				Vector3.new(2.39, 1.51, 0.13), Enum.Material.Neon, lens)
		end
	end
	local aim = owned(housing, "Attachment", "WashAim")
	aim.Position = Vector3.new(0, 0, -0.78)
	local spot = owned(aim, "SpotLight", "StandWash")
	spot.Face = Enum.NormalId.Front
	spot.Color, spot.Brightness, spot.Range, spot.Angle = wash, 1.35, 60, 54
	spot.Shadows = index == 2 or index == 5
end

print("[GridironBackdrop][10] Installed six rim light banks without changing the existing floodlights.")

local run = game:GetService("RunService")
if run:IsRunning() or (game.PlaceId ~= 113912396823399 and game.PlaceId ~= 0) then
	warn("[GridironBackdrop][11] Run in Studio Edit mode on Gridiron only.")
	return
end

local stage = assert(workspace:FindFirstChild("GridironShowcaseStage"), "Run stage chunk 01 first.")
local goal = assert(stage:FindFirstChild("Goalpost"), "Run stage chunk 02 first.")
local base = goal:FindFirstChild("BasePad")
assert(base and base:IsA("Part") and base.Shape == Enum.PartType.Cylinder, "Missing cylindrical Goalpost.BasePad")

local owner = "GridironGoalpostPads11"
local function owned(parent, class, name)
	local node = parent:FindFirstChild(name)
	assert(not node or (node:IsA(class) and node:GetAttribute("ChunkOwner") == owner), name .. " is not owned by chunk 11")
	if not node then
		node = Instance.new(class)
		node.Name = name
		node:SetAttribute("ChunkOwner", owner)
		node.Parent = parent
	end
	return node
end

local pads = owned(goal, "Folder", "GoalpostPads")
local function part(name, shape, cf, size, color)
	local p = owned(pads, "Part", name)
	p.Anchored = true
	p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = false, false, false, false
	p.Shape, p.CFrame, p.Size = shape, cf, size
	p.Material, p.Color = Enum.Material.Fabric, color
end

local size = base.Size
local diameter = math.max(size.Y, size.Z) + 0.24
part("OchreSleeve", Enum.PartType.Cylinder, base.CFrame,
	Vector3.new(size.X, diameter, diameter), Color3.fromRGB(211, 143, 38))
for _, side in ipairs({ -1, 1 }) do
	part(if side < 0 then "BottomBinding" else "TopBinding", Enum.PartType.Cylinder,
		base.CFrame * CFrame.new(side * (size.X / 2 - 0.11), 0, 0),
		Vector3.new(0.18, diameter + 0.08, diameter + 0.08), Color3.fromRGB(235, 166, 53))
end
part("CoverSeam", Enum.PartType.Block, base.CFrame * CFrame.new(0, diameter / 2, 0),
	Vector3.new(size.X - 0.40, 0.032, 0.08), Color3.fromRGB(185, 115, 28))

print("[GridironBackdrop][11] Fitted an ochre pad sleeve to the existing yellow goalpost.")

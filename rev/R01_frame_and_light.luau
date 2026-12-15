local run = game:GetService("RunService")
assert(run:IsStudio() and not run:IsRunning(), "Run in Studio edit mode.")
assert(game.PlaceId == 113912396823399, "Open Gridiron (113912396823399).")
local ui = game:GetService("StarterGui"):FindFirstChild("GridironUI")
assert(ui and ui:GetAttribute("InstallStep") == 17, "Install GridironUI before this revision.")
local hub = assert(ui:FindFirstChild("MainHub"), "Missing MainHub.")

local module = hub:FindFirstChild("ShowcaseStage") or Instance.new("ModuleScript")
module.Name = "ShowcaseStage"
module.Source = [==[
local M = {}
local assetName = "football player rig 2"
local function isRig(node)
	return node:IsA("Model") and node:FindFirstChildWhichIsA("Humanoid")
end

function M.findRig(world)
	local direct = world:FindFirstChild("Football Player Rig 2")
	if direct and isRig(direct) then return direct end
	for _, node in ipairs(world:GetDescendants()) do
		if string.lower(node.Name) == assetName and isRig(node) then return node end
	end
end

local function part(parent, name, size, position, hex, material)
	local p = parent:FindFirstChild(name) or Instance.new("Part")
	p.Name, p.Anchored = name, true
	p.CanCollide, p.CanTouch, p.CanQuery = false, false, false
	p.Size, p.CFrame = size, CFrame.new(position)
	p.Color, p.Material = Color3.fromHex(hex), material
	p.Parent = parent
end

local function field(stage, h)
	local marks = stage:FindFirstChild("ShowcaseField") or Instance.new("Folder")
	marks.Name, marks.Parent = "ShowcaseField", stage
	for _, p in ipairs(stage:GetChildren()) do
		local name = string.lower(p.Name)
		if p:IsA("BasePart") and (name:find("turf", 1, true) or name:find("grass", 1, true)) then p.Transparency = 1 end
	end
	part(marks, "Turf", Vector3.new(h * 2.3, .5, h * 2.3), Vector3.new(0, -.26, 0), "334F3C", Enum.Material.Grass)
	for i = -2, 2 do
		part(marks, "Mow" .. i, Vector3.new(h * .23, .025, h * 2.28), Vector3.new(i * h * .46, -.013, 0),
			"3D5A42", Enum.Material.Grass)
	end
	part(marks, "Yard", Vector3.new(h * 2.26, .015, h * .018), Vector3.new(0, .006, h * .36), "C7D1B8", Enum.Material.SmoothPlastic)
	for i, x in ipairs({-.42, .28}) do
		part(marks, "Hash" .. i, Vector3.new(h * .095, .018, h * .023), Vector3.new(h * x, .009, -h * .20),
			"E5E7D6", Enum.Material.SmoothPlastic)
	end
end

local function uniform(p)
	local n = string.lower(p.Name)
	local group = n .. " " .. string.lower(p.Parent.Name)
	local hex, mat = "164540", Enum.Material.Fabric
	if string.find(group, "helmet") or string.find(group, "faceguard") or string.find(group, "facemask") then
		hex, mat = "15292B", Enum.Material.SmoothPlastic
	elseif string.find(group, "visor") then
		hex, mat = "263641", Enum.Material.SmoothPlastic
	elseif n == "head" or string.find(n, "lowerarm") or string.find(group, "skin") then
		hex, mat = "9D674C", Enum.Material.SmoothPlastic
	elseif string.find(n, "foot") or string.find(group, "cleat") or string.find(group, "glove") or string.find(n, "hand") then
		hex, mat = "D3D9CC", Enum.Material.SmoothPlastic
	elseif string.find(n, "leg") or string.find(group, "pant") or n == "lowertorso" then
		hex = "1F2835"
	elseif string.find(n, "upperarm") or string.find(group, "shoulder") then
		hex = "397D69"
	end
	p.Color, p.Material = Color3.fromHex(hex), mat
end

local function extents(rig)
	local cf, size = rig:GetBoundingBox()
	local x, y, z = cf.XVector, cf.YVector, cf.ZVector
	return cf.Position, Vector3.new(
		math.abs(x.X)*size.X + math.abs(y.X)*size.Y + math.abs(z.X)*size.Z,
		math.abs(x.Y)*size.X + math.abs(y.Y)*size.Y + math.abs(z.Y)*size.Z,
		math.abs(x.Z)*size.X + math.abs(y.Z)*size.Y + math.abs(z.Z)*size.Z)
end

function M.frame(view, data, yaw, close)
	local camera = data.camera
	local center, box = data.center, data.size
	local h = box.Y
	local angle = (data.fallback and math.pi or 0) + yaw
	local direction = Vector3.new(math.sin(angle), .15, -math.cos(angle)).Unit
	local aim = center + Vector3.new(0, h * .05, 0)
	local room = box * .54
	camera.FieldOfView = 38
	camera.FieldOfViewMode = Enum.FieldOfViewMode.Vertical
	if close then
		aim = center + Vector3.new(0, h * .35, 0)
		room = Vector3.new(box.X * .43, h * .18, box.Z * .4)
	end
	local width, height = view.AbsoluteSize.X, view.AbsoluteSize.Y
	local aspect = width > 0 and height > 0 and width / height or .87
	local basis = CFrame.lookAt(aim, aim - direction)
	local tanY = math.tan(math.rad(camera.FieldOfView / 2))
	local distance = 0
	local offset = close and Vector3.zero or center - aim
	for _, x in ipairs({-room.X, room.X}) do
		for _, y in ipairs({-room.Y, room.Y}) do
			for _, z in ipairs({-room.Z, room.Z}) do
				local q = basis:VectorToObjectSpace(Vector3.new(x, y, z) + offset)
				distance = math.max(distance, q.Z + math.max(math.abs(q.X) / (tanY * aspect), math.abs(q.Y) / tanY))
			end
		end
	end
	camera.CFrame = CFrame.lookAt(aim + direction * (distance + h * .08), aim)
end

function M.prepare(view, world)
	local stage = view:FindFirstChild("Stage")
	local rig
	if stage and stage:IsA("WorldModel") then
		rig = M.findRig(stage)
		if not rig then
			for _, node in ipairs(stage:GetChildren()) do if isRig(node) then rig = node; break end end
		end
	end
	local status = rig and "reused"
	if not rig then
		local source = M.findRig(world)
		if source and source.Archivable then rig = source:Clone() end
		if rig and not isRig(rig) then rig:Destroy(); rig = nil end
		if rig then
			if not stage then
				stage = Instance.new("WorldModel")
				stage.Name, stage.Parent = "Stage", view
			end
			rig.Parent, status = stage, "cloned"
		end
	end
	local old = view:FindFirstChild("PreviewWorld")
	local mannequin = old and old:FindFirstChild("GridironAthlete12")
	local fallback = not rig
	if fallback then
		rig, stage, status = mannequin, old, "fallback"
		view:SetAttribute("ShowcaseStatus", status)
		if not rig then return nil, status end
	elseif old then
		if mannequin then mannequin:Destroy() end
		local fieldPreview = old:FindFirstChild("ShowcaseField")
		if fieldPreview then fieldPreview:Destroy() end
	end
	local rootPart = rig:FindFirstChild("HumanoidRootPart") or rig.PrimaryPart
	for _, node in ipairs(rig:GetDescendants()) do
		if node:IsA("BaseScript") or node:IsA("ModuleScript") then
			node:Destroy()
		elseif node:IsA("BasePart") then
			node.Anchored = fallback or node == rootPart
			node.CanCollide, node.CanTouch, node.CanQuery = false, false, false
			if not fallback and node:IsA("MeshPart") then uniform(node) end
		end
	end
	if rootPart then rig:PivotTo(rootPart.CFrame:ToObjectSpace(rig:GetPivot())) end
	local center, size = extents(rig)
	rig:PivotTo(rig:GetPivot() + Vector3.new(-center.X, size.Y * .5 - center.Y, -center.Z))
	center, size = extents(rig)
	field(stage, size.Y)
	view.Ambient = Color3.fromHex("8C9FA9")
	view.LightColor = Color3.fromHex("FFF0D4")
	view.LightDirection = Vector3.new(-.55, -.72, -.48)
	local camera = view.CurrentCamera or Instance.new("Camera")
	camera.Name, camera.Parent = "PreviewCamera", view
	view.CurrentCamera = camera
	view:SetAttribute("ShowcaseStatus", status)
	local data = {rig = rig, rootPart = rootPart, center = center, size = size, camera = camera, fallback = fallback}
	M.frame(view, data, .42, false)
	return data, status
end

return M
]==]
module.Parent = hub

local stage = require(module)
local counts = {reused = 0, cloned = 0, fallback = 0}
for _, view in ipairs(ui:GetDescendants()) do
	if view:IsA("ViewportFrame") and view.Name == "AthleteViewport" then
		local _, status = stage.prepare(view, workspace)
		counts[status] += 1
	end
end
ui:SetAttribute("ShowcaseRevision", 1)
if counts.fallback > 0 then warn("Football Player Rig 2 missing or not cloneable; kept the preview mannequin where available.") end
print(("Gridiron R01: %d Stage rigs reused, %d cloned, %d fallback."):format(counts.reused, counts.cloned, counts.fallback))

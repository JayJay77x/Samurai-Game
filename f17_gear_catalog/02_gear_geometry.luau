assert(game:GetService("RunService"):IsEdit(), "Run in Studio Edit mode")
local root = assert(game:GetService("ReplicatedStorage"):FindFirstChild("GridironCosmetics"), "Install GridironCosmetics first")
local module = root:FindFirstChild("GearGeometry") or Instance.new("ModuleScript")
assert(module:IsA("ModuleScript"), "GearGeometry must be a ModuleScript")
module.Name = "GearGeometry"
module.Source = [=[
local Catalog = require(script.Parent:WaitForChild("OutfitsCatalog"))
local Geometry = {}
local limits = {
	Helmet = Vector3.new(1.58, 1.58, 1.78),
	Cleats = Vector3.new(0.60, 0.46, 1.18),
	Ball = Vector3.new(0.95, 0.65, 1.45),
}
local function descendantsAndSelf(asset)
	local items = asset:GetDescendants()
	table.insert(items, asset)
	return items
end

local function anchorOf(asset, attachment)
	local basis = if asset:IsA("Model") or asset:IsA("BasePart") then asset:GetPivot() else nil
	for _, item in descendantsAndSelf(asset) do
		if attachment and item:IsA("Attachment") and item.Name == attachment and item.Parent:IsA("BasePart") then
			return item.WorldCFrame, true
		end
		if item:IsA("MeshPart") and not basis then basis = item:GetPivot() end
	end
	return basis
end

local function bounds(rows)
	local lo = Vector3.new(math.huge, math.huge, math.huge)
	local hi = -lo
	for _, row in rows do
		local frame, half = row.frame, row.part.Size / 2
		for _, x in { -1, 1 } do
			for _, y in { -1, 1 } do
				for _, z in { -1, 1 } do
					local p = frame:PointToWorldSpace(Vector3.new(x * half.X, y * half.Y, z * half.Z))
					lo = Vector3.new(math.min(lo.X, p.X), math.min(lo.Y, p.Y), math.min(lo.Z, p.Z))
					hi = Vector3.new(math.max(hi.X, p.X), math.max(hi.Y, p.Y), math.max(hi.Z, p.Z))
				end
			end
		end
	end
	return lo, hi
end

local function clone(asset, limit, attachment, target)
	local basis, authoredAnchor = anchorOf(asset, attachment)
	if not basis then return nil end
	local model, rows = Instance.new("Model"), {}
	for _, src in descendantsAndSelf(asset) do
		if src:IsA("MeshPart") and src.Archivable then
			local part = src:Clone()
			part.Parent = model
			for _, child in part:GetChildren() do
				if not (child:IsA("SurfaceAppearance") or child:IsA("Decal")) then child:Destroy() end
			end
			part.Anchored, part.Massless = true, true
			part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
			table.insert(rows, { part = part, frame = basis:ToObjectSpace(src.CFrame) })
		end
	end
	if #rows == 0 then model:Destroy(); return nil end
	local lo, hi = bounds(rows)
	local size, center = hi - lo, (hi + lo) / 2
	local factor = math.min(1, limit.X / size.X, limit.Y / size.Y, limit.Z / size.Z)
	if factor < 1 then factor *= 0.9999 end
	local offset = if authoredAnchor then Vector3.zero else center
	for _, row in rows do
		row.part.Size *= factor
		row.frame = CFrame.new((row.frame.Position - offset) * factor) * row.frame.Rotation
	end
	lo, hi = bounds(rows)
	size = hi - lo
	if not (size.X <= limit.X and size.Y <= limit.Y and size.Z <= limit.Z) then
		model:Destroy()
		return nil
	end
	for _, row in rows do row.part.CFrame = target * row.frame end
	return model
end

local function bind(model, part)
	for _, mesh in model:GetChildren() do
		local weld = Instance.new("WeldConstraint")
		weld.Part0, weld.Part1, weld.Parent = part, mesh, mesh
		mesh.Anchored = false
	end
end

local function attach(asset, limit, body, attachmentName)
	local attachment = body:FindFirstChild(attachmentName)
	local target = if attachment and attachment:IsA("Attachment") then attachment.WorldCFrame else body.CFrame
	local model = clone(asset, limit, attachmentName, target)
	if model then bind(model, body) end
	return model
end

local function foot(asset, side)
	for _, name in { side, side .. "Foot", side .. "Cleat", side .. "Shoe" } do
		local found = asset:FindFirstChild(name, true)
		if found and not found:IsA("Attachment") then return found, true end
	end
	return asset, false
end

function Geometry.Equip(rig, category, id)
	local asset = Catalog.Resolve(category, id)
	if not asset or (category ~= "Helmet" and category ~= "Cleats") then return false end
	local name = "GridironPBR" .. category
	local holder = Instance.new("Folder")
	holder.Name = name
	if category == "Helmet" then
		local head = rig:FindFirstChild("Head")
		local model = head and head:IsA("BasePart") and attach(asset, limits.Helmet, head, "HatAttachment")
		if not model then holder:Destroy(); return false end
		model.Parent = holder
	else
		local left, hasLeft = foot(asset, "Left")
		local right, hasRight = foot(asset, "Right")
		if hasLeft ~= hasRight then holder:Destroy(); return false end
		for _, side in { "Left", "Right" } do
			local body = rig:FindFirstChild(side .. "Foot")
			local model = body and body:IsA("BasePart") and
				attach(if side == "Left" then left else right, limits.Cleats, body, side .. "FootAttachment")
			if not model then holder:Destroy(); return false end
			model.Name, model.Parent = side, holder
		end
	end
	local old = rig:FindFirstChild(name)
	if old then old:Destroy() end
	holder.Parent = rig
	return true
end

function Geometry.CloneBall(id, frame)
	local asset = Catalog.Resolve("Ball", id)
	return asset and clone(asset, limits.Ball, nil, frame)
end

function Geometry.SkinBall(id, physical)
	local model = Geometry.CloneBall(id, physical.CFrame)
	if not model then return false end
	local old = physical:FindFirstChild("GridironPBRBall")
	if old then old:Destroy() end
	model.Name = "GridironPBRBall"
	bind(model, physical)
	physical.Transparency = 1
	model.Parent = physical
	return true
end

return Geometry
]=]
module.Parent = root
print("[f17 gear] Installed GearGeometry")

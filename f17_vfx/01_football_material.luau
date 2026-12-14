-- Gridiron VFX 1/6: install and apply the football finish (Studio Edit mode).
if game:GetService("RunService"):IsRunning() then return end
local shared = game:GetService("ReplicatedStorage")
local folder = shared:FindFirstChild("GridironVFX")
if not folder then
	folder = Instance.new("Folder")
	folder.Name, folder.Parent = "GridironVFX", shared
end
assert(folder:IsA("Folder"), "GridironVFX must be a Folder")

local source = [==[
local Ball = {}
local names = { football = true, footballtemplate = true, templatefootball = true,
	gamefootball = true, practicefootball = true, balltemplate = true, templateball = true }

function Ball.part(item)
	if not item then return nil end
	if item:IsA("BasePart") then return item end
	if item:IsA("Tool") or item:IsA("Model") then
		local handle = item:FindFirstChild("Handle", true)
		return (item:IsA("Model") and item.PrimaryPart)
			or (handle and handle:IsA("BasePart") and handle)
			or item:FindFirstChildWhichIsA("BasePart", true)
	end
	return nil
end

function Ball.matches(item)
	return (item:IsA("Model") or item:IsA("Tool") or item:IsA("BasePart"))
		and (item:GetAttribute("GridironFootball") == true or names[item.Name:lower():gsub("[^%w]", "")] == true)
end

function Ball.apply(item)
	local body = Ball.part(item)
	if not body then return end
	local old = body:FindFirstChild("GridironVFXLaces")
	if old and not old:GetAttribute("GridironVFXOwned") then return end
	if old then old:Destroy() end
	body.Material = Enum.Material.Pebble
	body.Color = Color3.fromRGB(101, 53, 31)
	body.Reflectance = 0
	for _, child in item:GetDescendants() do
		if child.Name:lower():find("lace", 1, true) and (child:IsA("BasePart") or child:IsA("Decal")) then
			return
		end
	end

	local size = body.Size
	local axis = Vector3.xAxis
	if size.Z > size.X and size.Z >= size.Y then axis = Vector3.zAxis
	elseif size.Y > size.X then axis = Vector3.yAxis end
	local top = if axis == Vector3.yAxis then Vector3.zAxis else Vector3.yAxis
	local right = axis:Cross(top)
	local length, height, width = math.abs(size:Dot(axis)), math.abs(size:Dot(top)), math.abs(size:Dot(right))
	local lace = math.min(length, height, width)
	local stitches = Instance.new("Folder")
	stitches.Name = "GridironVFXLaces"
	stitches:SetAttribute("GridironVFXOwned", true)
	local origin = body:FindFirstChild("GridironVFXLaceOrigin")
	if origin and not (origin:IsA("Attachment") and origin:GetAttribute("GridironVFXOwned")) then return end
	if not origin then
		origin = Instance.new("Attachment")
		origin.Name = "GridironVFXLaceOrigin"
		origin:SetAttribute("GridironVFXOwned", true)
		origin.Parent = body
	end
	local function add(name, x, z, scale, widest, heightOffset, color)
		local y = height * 0.5 * math.sqrt(math.max(0, 1 - (2*x/length)^2 - (2*z/width)^2))
		local offset = CFrame.fromMatrix(axis * x + top * (y + heightOffset) + right * z, axis, top, right)
		local detail = Instance.new("Part")
		detail.Name, detail.Size, detail.CFrame = name, Vector3.new(scale, lace * 0.014, widest), body.CFrame * offset
		detail.Material, detail.Color = Enum.Material.Fabric, color
		detail.CanCollide, detail.CanTouch, detail.CanQuery, detail.CastShadow = false, false, false, false
		detail.Massless, detail.RootPriority = true, -127
		detail.Parent = stitches
		local socket = Instance.new("Attachment")
		socket.CFrame, socket.Parent = offset:Inverse(), detail
		local joint = Instance.new("RigidConstraint")
		joint.Attachment0, joint.Attachment1, joint.Parent = origin, socket, detail
	end
	local seam, thread = Color3.fromRGB(49, 26, 17), Color3.fromRGB(225, 211, 180)
	for i = -3, 3 do
		local x = length * i * 0.057
		add("Seam", x, 0, length * 0.061, lace * 0.080, lace * 0.008, seam)
		add("Stitch", x, 0, lace * 0.022, lace * 0.190, lace * 0.022, thread)
		for _, side in { -1, 1 } do
			add("Eyelet", x, side * lace * 0.095, lace * 0.031, lace * 0.024, lace * 0.007, seam)
		end
	end
	stitches.Parent = body
end

function Ball.scan(container)
	local seen, candidates = {}, {}
	for _, item in container:GetDescendants() do
		if Ball.matches(item) or item.Name:lower() == "ball" then
			local body = Ball.part(item)
			if body and not seen[body] then
				seen[body] = true
				table.insert(candidates, item)
			end
		end
	end
	for _, item in candidates do Ball.apply(item) end
end

return Ball
]==]

local module = folder:FindFirstChild("FootballFinish")
assert(not module or (module:IsA("ModuleScript") and module:GetAttribute("GridironVFXOwned")),
	"FootballFinish path is already in use")
if not module or module.Source ~= source then
	if module then module:Destroy() end
	module = Instance.new("ModuleScript")
	module.Name, module.Source = "FootballFinish", source
	module:SetAttribute("GridironVFXOwned", true)
	module.Parent = folder
end
local polish = require(module)
polish.apply(workspace:FindFirstChild("Football"))
polish.scan(shared)
print("[GridironVFX] Football finish installed.")

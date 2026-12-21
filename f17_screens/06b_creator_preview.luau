-- Edit mode: install GridironUIModules.CreatorPreview.
local mods = game:GetService("StarterGui"):WaitForChild("GridironUI"):WaitForChild("GridironUIModules")
local src = [=[
local M = {}

function M.thumbnail(button,name,color)
	local cos = game:GetService("ReplicatedStorage"):FindFirstChild("GridironCosmetics")
	local folder = cos and cos:FindFirstChild("Hairs")
	local hair = folder and folder:FindFirstChild(name)
	if not hair or not hair:IsA("Accessory") or not hair.Archivable then return false end
	local view = Instance.new("ViewportFrame")
	view.Name = name
	view.Size = UDim2.new(1,-8,1,-31)
	view.Position = UDim2.fromOffset(4,3)
	view.BackgroundTransparency = 1
	view.Ambient = Color3.fromRGB(185,193,209)
	view.LightDirection = Vector3.new(0.4,-0.8,0.6)
	view.LightColor = Color3.fromRGB(255,247,230)
	local model = Instance.new("Model")
	model.Parent = view
	local clone = hair:Clone()
	clone.Parent = model
	for _,part in ipairs(clone:GetDescendants()) do
		if part:IsA("BasePart") then
			part.Anchored = true
			if part.Material~=Enum.Material.Metal then part.Color = color end
		end
	end
	local cf,size = model:GetBoundingBox()
	local cam = Instance.new("Camera")
	local span = math.max(size.X,size.Y,size.Z)
	cam.FieldOfView = 32
	cam.CFrame = CFrame.lookAt(cf.Position+Vector3.new(0.7,0.9,-1.85)*span,cf.Position)
	cam.Parent,view.CurrentCamera = view,cam
	view.Parent = button
	return true
end

local function headgear(part,rig)
	local node = part
	while node and node~=rig do
		local name = string.lower(node.Name):gsub("[%s_%-]","")
		for _,key in ipairs({"helmet","visor","chinstrap","chincup","facemask","faceguard","mouthguard"}) do
			if name:find(key,1,true) then return true end
		end
		node = node.Parent
	end
	return false
end

function M.bindHeadgear(rig)
	local saved = {}
	local hidden = false
	local function hide(obj)
		if (obj:IsA("BasePart") or obj:IsA("Decal")) and headgear(obj,rig) and saved[obj]==nil then
			saved[obj] = obj.Transparency
			obj.Transparency = 1
		end
	end
	rig.DescendantAdded:Connect(function(obj)
		if hidden then hide(obj) end
	end)
	return function(value)
		if hidden==value then return end
		hidden = value
		if hidden then
			for _,obj in ipairs(rig:GetDescendants()) do hide(obj) end
		else
			for obj,alpha in pairs(saved) do
				if obj.Parent then obj.Transparency = alpha end
			end
			table.clear(saved)
		end
	end
end
-- Keep the hub's refreshable viewport separate: it replaces its model on every drag.
function M.bindPreview(source, st)
	local vp = source:Clone()
	vp.Name, vp.Parent = "BuilderPreview", source.Parent
	source.Visible = false
	local world = vp:FindFirstChild("WorldModel")
	local rig = world and world:FindFirstChild("PreviewRig")
	if not rig then
		local stage = require(script.Parent:WaitForChild("StageAndViewport"))
		rig = stage.refreshViewport(vp,0)
	end
	if not rig then return function() end end
	local cam = vp:FindFirstChild("ViewportCamera") or Instance.new("Camera")
	cam.Parent, vp.CurrentCamera = vp, cam
	local root = rig:FindFirstChild("HumanoidRootPart") or rig.PrimaryPart
	local head = rig:FindFirstChild("Head")
	local hideGear = M.bindHeadgear(rig)
	local front = root and root.CFrame.LookVector or Vector3.new(0,0,-1)
	local yaw = -14
	local function frame()
		local face = st.step==4 and st.zoom=="FACE" and head~=nil
		hideGear(face)
		local cf,size = rig:GetBoundingBox()
		local center = face and head.Position+Vector3.new(0,head.Size.Y*0.08,0) or cf.Position
		local aspect = vp.AbsoluteSize.X / math.max(1,vp.AbsoluteSize.Y)
		local width = face and head.Size.X*1.45 or math.max(size.X,size.Z)
		local height = face and head.Size.Y*2 or size.Y
		local span = math.max(height,width/math.max(0.3,aspect))
		cam.FieldOfView = 32
		local dist = span*0.57/math.tan(math.rad(16))
		local dir = CFrame.Angles(0,math.rad(yaw),0):VectorToWorldSpace(front)
		cam.CFrame = CFrame.lookAt(center+dir*dist,center)
	end
	local stage = require(script.Parent:WaitForChild("StageAndViewport"))
	stage.bindDragOrbit(vp,function(delta)
		yaw += delta
		frame()
	end)
	vp:GetPropertyChangedSignal("AbsoluteSize"):Connect(frame)
	vp.Destroying:Connect(function() hideGear(false) end)
	return frame,rig
end

return M
]=]

local m = mods:FindFirstChild("CreatorPreview") or Instance.new("ModuleScript")
m.Name = "CreatorPreview"
m.Source = src
m.Parent = mods
print("[Gridiron] Installed CreatorPreview")

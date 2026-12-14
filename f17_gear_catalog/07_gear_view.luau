assert(game:GetService("RunService"):IsEdit(), "Run in Studio Edit mode")
local mods = game:GetService("StarterGui"):WaitForChild("GridironUI"):WaitForChild("GridironUIModules")
local module = mods:FindFirstChild("GearView") or Instance.new("ModuleScript")
assert(module:IsA("ModuleScript"), "GearView must be a ModuleScript")
module.Name = "GearView"
module.Source = [=[
local RS = game:GetService("ReplicatedStorage")
local player = game:GetService("Players").LocalPlayer
local root = RS:WaitForChild("GridironCosmetics")
local Preview = require(root:WaitForChild("GearPreview"))
local Catalog = require(root:WaitForChild("OutfitsCatalog"))
local M = {}
local selected = setmetatable({}, { __mode = "k" })
local showing = setmetatable({}, { __mode = "k" })
local categories = { "Outfit", "Face", "Helmet", "Cleats", "Ball" }
local H, U = Color3.fromHex, UDim2.new

function M.IsPBR(category, id)
	return Catalog.Resolve(category, id) ~= nil
end

function M.CanPreview(category, id)
	if category == "Hair" then
		return root:WaitForChild("Hairs"):FindFirstChild(id) ~= nil
	end
	return M.IsPBR(category, id)
end

local function applyHair(rig, id)
	local utility = require(root:WaitForChild("HairEquipUtil"))
	return utility.EquipHair(rig, id, player:GetAttribute("EquippedHairColor"))
end

function M.Select(vp, category, id)
	selected[vp] = if id then { category = category, id = id } else nil
end

function M.Reset(vp)
	local previous = showing[vp]
	if not previous then return end
	showing[vp] = nil
	previous.rendered:Destroy()
	if vp:FindFirstChild("WorldModel") == previous.wm then
		previous.rig.Parent = previous.wm
	else
		previous.rig:Destroy()
	end
end

function M.Refresh(vp, focus)
	M.Reset(vp)
	local wm = vp:FindFirstChild("WorldModel")
	local rig = wm and wm:FindFirstChild("PreviewRig")
	if not rig then return end
	local choice = focus and selected[vp]
	for _, category in categories do
		local id = player:GetAttribute("Equipped" .. category)
		if category ~= "Ball" and id and rig:GetAttribute("Equipped" .. category) ~= id then
			Preview.Apply(rig, category, id)
		end
	end
	if vp.Name == "StoreViewport" then
		local id = player:GetAttribute("EquippedHair")
		if id and rig:GetAttribute("EquippedHair") ~= id then applyHair(rig, id) end
	end
	if not choice then return end

	local category = choice.category
	local camera = vp.CurrentCamera
	if not camera then return end
	local head = rig:FindFirstChild("Head")
	local foot = rig:FindFirstChild("LeftFoot")
	local body = rig:FindFirstChild("HumanoidRootPart")
	local aim, distance, rendered
	if (category == "Face" or category == "Helmet" or category == "Hair") and head then
		aim, distance = head.CFrame.Position, 3.1
	elseif category == "Cleats" and foot then
		local right = rig:FindFirstChild("RightFoot")
		aim, distance = (foot.CFrame.Position + (right and right.CFrame.Position or foot.CFrame.Position)) / 2, 3.4
	elseif category == "Ball" and body then
		aim = body.CFrame.Position + body.CFrame.LookVector * 1.25
		distance = 3.2
		rendered = Preview.CloneBall(choice.id, CFrame.new(aim) * CFrame.Angles(0, math.rad(37), math.rad(14)))
		if not rendered then return end
		rendered.Name = "PBRBallPreview"
	end
	if category ~= "Ball" then
		local wasArchivable = rig.Archivable
		rig.Archivable = true
		rendered = rig:Clone()
		rig.Archivable = wasArchivable
		if category == "Face" or category == "Hair" then
			local helmet = rendered:FindFirstChild("GridironPBRHelmet")
			if helmet then helmet:Destroy() end
		end
		local ok = if category == "Hair" then applyHair(rendered, choice.id) else Preview.Apply(rendered, category, choice.id)
		if not ok then
			rendered:Destroy()
			return
		end
		for _, part in rendered:GetDescendants() do
			if part:IsA("BasePart") then part.Anchored = true end
		end
	end
	if not rendered then return end
	rig.Parent, rendered.Parent = nil, wm
	showing[vp] = { rig = rig, rendered = rendered, wm = wm }
	if aim then
		local yaw = -camera.CFrame.LookVector
		local flat = Vector3.new(yaw.X, 0, yaw.Z)
		if flat.Magnitude < 0.001 then flat = Vector3.zAxis end
		camera.CFrame = CFrame.lookAt(aim + flat.Unit * distance + Vector3.new(0, 0.22, 0), aim)
		camera.FieldOfView = 33
	end
end

local busy = false
function M.Equip(category, id, done)
	local remote = RS:FindFirstChild("EquipCosmetic")
	if busy or not (remote and remote:IsA("RemoteEvent")) then done(false); return end
	busy = true
	local connection
	local function finish(ok)
		if not connection then return end
		connection:Disconnect()
		connection = nil
		busy = false
		done(ok)
	end
	connection = remote.OnClientEvent:Connect(function(reply)
		if type(reply) == "table" and reply.category == category and reply.id == id then
			finish(reply.success == true)
		end
	end)
	local ok = pcall(remote.FireServer, remote, category, id)
	if not ok then finish(false); return end
	task.delay(4, function() finish(false) end)
end

local function button(parent, text, order, activated)
	local b = Instance.new("TextButton")
	b.Size, b.LayoutOrder = U(1, -4, 0, 34), order
	b.BackgroundColor3, b.TextColor3 = H("#172334"), H("#E2E8F0")
	b.Font, b.TextSize, b.Text = Enum.Font.GothamBold, 12, text
	local corner = Instance.new("UICorner")
	corner.CornerRadius, corner.Parent = UDim.new(0, 9), b
	b.Activated:Connect(activated)
	b.Parent = parent
	return b
end

function M.LookToggle(host, st, render)
	button(host, "OUTFITS, FACES & GEAR", 0, function() st.gearLook = true; render() end)
end

function M.RenderLook(host, vp, det, st, render, data)
	local layout = Instance.new("UIListLayout")
	layout.Padding, layout.SortOrder, layout.Parent = UDim.new(0, 6), Enum.SortOrder.LayoutOrder, host
	button(host, "BACK TO SKIN, HAIR & BROWS", 1, function()
		st.gearLook = false
		M.Select(vp, nil, nil)
		render()
	end)
	st.gearCategory = st.gearCategory or "Outfit"
	local tabs = Instance.new("Frame")
	tabs.BackgroundTransparency, tabs.Size, tabs.LayoutOrder, tabs.Parent = 1, U(1, -4, 0, 70), 2, host
	local grid = Instance.new("UIGridLayout")
	grid.CellSize, grid.CellPadding = U(0.32, 0, 0, 31), U(0.015, 0, 0, 4)
	grid.SortOrder, grid.Parent = Enum.SortOrder.LayoutOrder, tabs
	local labels = { "OUTFITS", "FACES", "HELMETS", "CLEATS", "BALLS" }
	for i, category in categories do
		local tab = button(tabs, labels[i], i, function()
			if st.gearCategory ~= category then M.Select(vp, nil, nil) end
			st.gearCategory = category
			render()
		end)
		if st.gearCategory == category then tab.TextColor3 = H("#22C55E") end
	end
	det.cat.Text, det.tit.Text = "MYPLAYER LOOK", "GEAR PREVIEW"
	det.desc.Text = "Select an item to preview it. Equip applies it to your player."
	data.clear(det.body)
	local category = st.gearCategory
	local equipped = player:GetAttribute("Equipped" .. category)
	local choice = selected[vp]
	for i, row in Preview.List(category) do
		local b = button(host, row.name .. (equipped == row.id and "  ·  EQUIPPED" or ""), i + 2, function()
			M.Select(vp, category, row.id)
			render()
		end)
		if choice and choice.category == category and choice.id == row.id then
			b.TextColor3 = H("#FACC15")
			local apply
			apply = button(det.body, equipped == row.id and "EQUIPPED" or "EQUIP", 1, function()
				if apply.Text ~= "EQUIP" and apply.Text ~= "RETRY EQUIP" then return end
				apply.Text = "EQUIPPING…"
				M.Equip(category, row.id, function(ok)
					if not apply.Parent then return end
					if ok then render() else apply.Text = "RETRY EQUIP" end
				end)
			end)
		end
	end
end

return M
]=]
module.Parent = mods
print("[f17 gear] Installed GearView")

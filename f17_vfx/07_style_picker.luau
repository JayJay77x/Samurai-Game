-- Gridiron VFX: install the independent Locker/MyPlayer picker (Studio Edit mode).
if game:GetService("RunService"):IsRunning() then return end
local starter = game:GetService("StarterPlayer"):FindFirstChildOfClass("StarterPlayerScripts")
assert(starter, "StarterPlayerScripts is missing")
local source = [==[
local player = game:GetService("Players").LocalPlayer
local folder = game:GetService("ReplicatedStorage"):WaitForChild("GridironVFX")
local styles = require(folder:WaitForChild("StyleProfiles"))
local remote = folder:WaitForChild("SetEquippedVFX")
local playerGui = player:WaitForChild("PlayerGui")
if playerGui:FindFirstChild("GridironVFXPicker") then return end

local gui = Instance.new("ScreenGui")
gui.Name, gui.DisplayOrder, gui.ResetOnSpawn, gui.Enabled = "GridironVFXPicker", 60, false, false
local request = Instance.new("BindableFunction")
request.Name = "SetEquippedVFX"
request.OnInvoke = function(style)
	if not styles.valid(style) then return false end
	remote:FireServer(style)
	return true
end
request.Parent = gui

local function round(item)
	local corner = Instance.new("UICorner")
	corner.CornerRadius, corner.Parent = UDim.new(0, 8), item
end
local function button(parent, name, pos, size)
	local b = Instance.new("TextButton")
	b.Name, b.Position, b.Size = name, pos, size
	b.BackgroundColor3, b.TextColor3 = Color3.fromRGB(19, 25, 36), Color3.fromRGB(247, 249, 252)
	b.Font, b.TextSize = Enum.Font.GothamMedium, 13
	b.Parent = parent
	round(b)
	return b
end
local toggle = button(gui, "VFXStyles", UDim2.new(1, -12, 0, 70), UDim2.fromOffset(176, 40))
toggle.AnchorPoint = Vector2.new(1, 0)
local menu = Instance.new("Frame")
menu.Name, menu.AnchorPoint = "Styles", Vector2.new(1, 0)
menu.Position, menu.Size = UDim2.new(1, -12, 0, 114), UDim2.fromOffset(176, 148)
menu.BackgroundColor3, menu.Visible = Color3.fromRGB(12, 17, 27), false
menu.Parent = gui
round(menu)
toggle.Activated:Connect(function() menu.Visible = not menu.Visible end)
local buttons = {}
for index, value in styles.Order do
	local b = button(menu, value, UDim2.fromOffset(5, 5 + (index - 1) * 47), UDim2.fromOffset(166, 44))
	buttons[value] = b
	b.Activated:Connect(function()
		request:Invoke(value)
		menu.Visible = false
	end)
end
local function refreshStyle()
	local equipped = styles.forPlayer(player)
	toggle.Text = "VFX  ·  " .. equipped.label
	for value, b in buttons do
		local profile = styles.resolve(value)
		b.Text = (if equipped == profile then "✓  " else "") .. profile.label
		b.TextColor3 = profile.accent
	end
end
player:GetAttributeChangedSignal(styles.Attribute):Connect(refreshStyle)
refreshStyle()

local function shown(view)
	if not view then return false end
	while view and view ~= playerGui do
		if view:IsA("GuiObject") and not view.Visible then return false end
		if view:IsA("ScreenGui") and not view.Enabled then return false end
		view = view.Parent
	end
	return view == playerGui
end
local function views()
	local grid = playerGui:FindFirstChild("GridironUI")
	local root = grid and grid:FindFirstChild("Root")
	local modern = root and root:FindFirstChild("Views")
	if modern then
		return {modern:FindFirstChild("CreatorView"), modern:FindFirstChild("StoreView")}
	elseif grid then
		return {grid:FindFirstChild("Locker"), grid:FindFirstChild("MyPlayer")}
	end
	return {}
end
local function refreshVisibility()
	local visible = false
	for _, view in views() do visible = visible or shown(view) end
	if not visible then menu.Visible = false end
	gui.Enabled = visible
end
local observed = setmetatable({}, {__mode = "k"})
local function observe()
	for _, view in views() do
		while view and view ~= playerGui do
			local property = if view:IsA("GuiObject") then "Visible" elseif view:IsA("ScreenGui") then "Enabled" else nil
			if property and not observed[view] then
				observed[view] = true
				view:GetPropertyChangedSignal(property):Connect(refreshVisibility)
			end
			view = view.Parent
		end
	end
	refreshVisibility()
end
local relevant = {GridironUI = true, Root = true, Views = true, CreatorView = true, StoreView = true, Locker = true, MyPlayer = true}
local function changed(item)
	if relevant[item.Name] then task.defer(observe) end
end
playerGui.DescendantAdded:Connect(changed)
playerGui.DescendantRemoving:Connect(changed)
gui.Parent = playerGui
observe()
]==]

local old = starter:FindFirstChild("GridironVFXStylePicker")
if old then
	assert(old:GetAttribute("GridironVFXOwned"), "GridironVFXStylePicker path is already in use")
	old:Destroy()
end
local picker = Instance.new("LocalScript")
picker.Name, picker.Source = "GridironVFXStylePicker", source
picker:SetAttribute("GridironVFXOwned", true)
picker.Parent = starter
print("[GridironVFX] Locker/MyPlayer style picker installed.")

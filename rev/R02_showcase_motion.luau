local run = game:GetService("RunService")
assert(run:IsStudio() and not run:IsRunning(), "Run in Studio edit mode.")
assert(game.PlaceId == 113912396823399, "Open Gridiron (113912396823399).")
local ui = game:GetService("StarterGui"):FindFirstChild("GridironUI")
assert(ui and ui:GetAttribute("ShowcaseRevision") == 1, "Run R01 first.")
local hub = assert(ui:FindFirstChild("MainHub"), "Missing MainHub.")
local nav = assert(hub:FindFirstChild("Navigation"), "Missing Navigation.")
local start = assert(string.find(nav.Source, "local function updateCamera(view)", 1, true), "Unsupported Navigation version.")
local finish = assert(string.find(nav.Source, "local function refresh()", start, true), "Unsupported Navigation version.")
assert(string.find(nav.Source, "activeName, activeDialog = name, nil", finish, true), "Unsupported Navigation routing.")

local motion = hub:FindFirstChild("ShowcaseMotion") or Instance.new("ModuleScript")
motion.Name = "ShowcaseMotion"
motion.Source = [==[
local RunService = game:GetService("RunService")
local Input = game:GetService("UserInputService")
local Stage = require(script.Parent.ShowcaseStage)
local M = {}
local states = {}
local pose, previous, time = 1, 1, 0
local drag, warned, opened
local poses = {
	{.08, -.05, .12, .18, .01},
	{-.23, -.47, .27, .85, -.06},
	{-.38, -.29, .49, .46, .08},
}

local function visible(view)
	local node = view
	while node do
		if node:IsA("ScreenGui") then return node.Enabled end
		if node:IsA("GuiObject") and not node.Visible then return false end
		node = node.Parent
	end
	return false
end

local function classify(joint)
	local n = string.gsub(string.lower(joint.Name), "%s", "")
	if n == "leftshoulder" then return 1
	elseif n == "rightshoulder" then return 2
	elseif n == "leftelbow" then return 3
	elseif n == "rightelbow" then return 4
	elseif n == "waist" or n == "rootjoint" or n == "root" then return 5
	elseif n == "neck" then return 6 end
end

local function frame(view, state)
	Stage.frame(view, state, state.yaw + state.dragYaw, state.close)
end

local function setup(view)
	local data, status = Stage.prepare(view, workspace)
	local state = data or {}
	state.dragYaw, state.joints = 0, {}
	states[view] = state
	local stage = view.Parent
	local flag = stage:FindFirstChild("ShowcaseFallback")
	if not flag and status == "fallback" then
		flag = Instance.new("TextLabel")
		flag.Name = "ShowcaseFallback"
		flag.Size = UDim2.new(1, -28, 0, 18)
		flag.Position = UDim2.new(0, 14, 0, 37)
		flag.BackgroundTransparency = 1
		flag.TextXAlignment = Enum.TextXAlignment.Left
		flag.Font = Enum.Font.RobotoMono
		flag.TextSize, flag.TextColor3 = 11, Color3.fromHex("E4C878")
		flag.Text = "ROSTER RIG UNAVAILABLE"
		flag.Parent = stage
	end
	if flag then flag.Visible = status == "fallback" end
	if status == "fallback" and not warned then
		warned = true
		warn("Gridiron showcase: roster rig unavailable; using the fallback preview.")
	end
	if not data then return state end
	if not state.fallback then
		local humanoid = state.rig:FindFirstChildWhichIsA("Humanoid")
		if humanoid and not humanoid:FindFirstChildWhichIsA("Animator") then
			Instance.new("Animator", humanoid)
		end
		for _, joint in ipairs(state.rig:GetDescendants()) do
			if joint:IsA("Motor6D") then
				local index = classify(joint)
				if index then table.insert(state.joints, {joint, joint.C0, index}) end
			end
		end
	end
	view.Active = true
	view.InputBegan:Connect(function(input)
		local kind = input.UserInputType
		if kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch then
			drag = {view = view, input = input, x = input.Position.X}
		end
	end)
	view:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if state.yaw then frame(view, state) end
	end)
	return state
end

Input.InputChanged:Connect(function(input)
	if not drag or (input ~= drag.input and input.UserInputType ~= Enum.UserInputType.MouseMovement) then return end
	local view = drag.view
	if not visible(view) then drag = nil; return end
	local state = states[view]
	state.dragYaw -= (input.Position.X - drag.x) * .012
	drag.x = input.Position.X
	frame(view, state)
end)
Input.InputEnded:Connect(function(input)
	if drag and input == drag.input then drag = nil end
end)

function M.activate()
	if not opened then opened = true; return end
	previous, pose, time = pose, pose % #poses + 1, 0
	drag = nil
end

function M.update(view, yaw, close, skin, hairIndex)
	local state = states[view] or setup(view)
	if not state.rig then return end
	state.yaw, state.close = yaw, close
	if skin then
		local head = state.rig:FindFirstChild("Head")
		if head and head:IsA("BasePart") then head.Color = Color3.fromHex(skin) end
	end
	if hairIndex and state.fallback then
		local hair = state.rig:FindFirstChild("LowFade")
		if hair then
			hair.Transparency = hairIndex == 1 and 1 or 0
			hair.Size = Vector3.new(1.39, ({.70, .70, .91, .95, .80, .78, .59, .98})[hairIndex], 1.39)
		end
	end
	frame(view, state)
end

RunService.RenderStepped:Connect(function(dt)
	time += dt
	local mix = math.min(time * 2.5, 1)
	mix = mix * mix * (3 - 2 * mix)
	local breath = math.sin(time * 2.2)
	for view, state in pairs(states) do
		if #state.joints > 0 and visible(view) then
			for _, entry in ipairs(state.joints) do
				local joint, base, index = table.unpack(entry)
				local from, to = poses[previous][index] or 0, poses[pose][index] or 0
				local tilt = from + (to - from) * mix
				if index <= 2 then
					local direction = index == 1 and -1 or 1
					joint.C0 = base * CFrame.Angles(tilt + breath * .025, 0, direction * .11)
				elseif index <= 4 then
					joint.C0 = base * CFrame.Angles(tilt + breath * .015, 0, 0)
				elseif index == 5 then
					joint.C0 = base * CFrame.Angles(.015 * breath, tilt * .48, tilt)
				else
					joint.C0 = base * CFrame.Angles(-.022 * breath, -.28 * tilt, 0)
				end
			end
		end
	end
end)

return M
]==]
motion.Parent = hub

local source = nav.Source
if not string.find(source, "local showcase = require(script.Parent.ShowcaseMotion)", 1, true) then
	local patched = string.sub(source, 1, start - 1) .. [==[
local showcase = require(script.Parent.ShowcaseMotion)
local function updateCamera(view)
	local look = view:FindFirstAncestor("Look") ~= nil
	local skinIndex = look and table.find(optionLists.Skin, choices.Skin)
	local hairIndex = look and table.find(optionLists.Hair, choices.Hair) or nil
	showcase.update(view, yaw, look and choices.Camera == "Face", skinIndex and skinTones[skinIndex], hairIndex)
end

]==] .. string.sub(source, finish)
	nav.Source = (string.gsub(patched, "activeName, activeDialog = name, nil", "activeName, activeDialog = name, nil\n\tshowcase.activate()", 1))
end
ui:SetAttribute("ShowcaseRevision", 2)
print("Gridiron R02: viewport motion, face framing, rotate buttons and drag wired.")

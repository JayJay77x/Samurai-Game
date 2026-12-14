-- Gridiron VFX 3/6: install server-only cue ingress (Studio Edit mode).
if game:GetService("RunService"):IsRunning() then return end
local rs = game:GetService("ReplicatedStorage")
local storage = game:GetService("ServerStorage")
local scripts = game:GetService("ServerScriptService")
local folder = assert(rs:FindFirstChild("GridironVFX"), "Run chunk 01 first")
local function ensure(parent, name, class)
	local item = parent:FindFirstChild(name)
	if item then
		assert(item:IsA(class) and item:GetAttribute("GridironVFXOwned"), name .. " path is already in use")
	else
		item = Instance.new(class)
		item.Name = name
		item:SetAttribute("GridironVFXOwned", true)
		item.Parent = parent
	end
	return item
end
ensure(folder, "Cue", "RemoteEvent")
ensure(ensure(storage, "GridironVFX", "Folder"), "Cue", "BindableEvent")

local source = [==[
local rs = game:GetService("ReplicatedStorage")
local scripts = game:GetService("ServerScriptService")
local storage = game:GetService("ServerStorage")
local folder = rs:WaitForChild("GridironVFX")
local remote = folder:WaitForChild("Cue")
local ball = require(folder:WaitForChild("FootballFinish"))
local ingress = storage:WaitForChild("GridironVFX"):WaitForChild("Cue")
local generic = { MatchAction = true, MatchActions = true, MatchActionEvent = true, MatchActionRemote = true }
local dedicated = {
	HitStick = "HitStick", HitStickEvent = "HitStick", HitStickTackle = "HitStick",
	ContestedCatch = "ContestedCatch", ContestedCatchEvent = "ContestedCatch",
	OneHandCatch = "OneHandCatch", OneHandCatchEvent = "OneHandCatch",
	Touchdown = "Touchdown", TouchdownEvent = "Touchdown",
}
local hooked = setmetatable({}, { __mode = "k" })
local function watch(item)
	if not item:IsA("BindableEvent") or hooked[item] or item == ingress then return end
	local action = dedicated[item.Name]
	local parent = item.Parent
	if not action and not generic[item.Name] then
		if not parent or not generic[parent.Name] then return end
		action = item.Name
	end
	hooked[item] = true
	item.Event:Connect(function(...)
		remote:FireAllClients(action, ...)
	end)
end
ingress.Event:Connect(function(...)
	remote:FireAllClients(...)
end)
for _, root in { rs, scripts, storage, workspace } do
	for _, item in root:GetDescendants() do watch(item) end
	root.DescendantAdded:Connect(watch)
end

local function finish(item)
	if not ball.matches(item) then return end
	task.defer(function()
		local body = ball.part(item)
		if item:IsDescendantOf(workspace) and body and not body:FindFirstChild("GridironVFXLaces") then
			ball.apply(item)
		end
	end)
end
workspace.DescendantAdded:Connect(function(item)
	finish(item)
	if item:IsA("BasePart") and item.Parent and (item.Parent:IsA("Tool") or item.Parent:IsA("Model")) then
		finish(item.Parent)
	end
end)
for _, item in workspace:GetDescendants() do finish(item) end
]==]

local old = scripts:FindFirstChild("GridironVFXBridge")
if old then
	assert(old:GetAttribute("GridironVFXOwned"), "GridironVFXBridge path is already in use")
	old:Destroy()
end
local server = Instance.new("Script")
server.Name, server.Source = "GridironVFXBridge", source
server:SetAttribute("GridironVFXOwned", true)
server.Parent = scripts
print("[GridironVFX] Server cue bridge installed.")

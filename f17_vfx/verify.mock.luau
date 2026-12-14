local fs = require("@lune/fs")
local luau = require("@lune/luau")
local rbx = require("@lune/roblox")
local dir = "f17_vfx/"
local chunks = {}
for _, name in fs.readDir(dir) do
	if name:match("^%d%d[a-z]?_.*%.luau$") then table.insert(chunks, name) end
end
table.sort(chunks)
assert(#chunks == 8)
local function load(code, name, env)
	return luau.load(code, {debugName = name, environment = env})
end
for _, name in chunks do
	local code = fs.readFile(dir .. name)
	assert(#code < 8000 and not code:find("\r") and code:sub(-1) == "\n", name)
	load(code, name)
	local embedded = 0
	for source in code:gmatch("%[==%[(.-)%]==%]") do
		load(source, name .. " embedded")
		embedded += 1
	end
	assert(embedded == 1, name)
	print(("%s: %d LF bytes; outer + %d embedded compiled"):format(name, #code, embedded))
end

local function signal()
	local callbacks = {}
	return {
		Connect = function(_, callback) table.insert(callbacks, callback) end,
		Fire = function(_, ...) for _, callback in callbacks do callback(...) end end,
	}
end
local function events(class, property)
	local byInstance = {}
	rbx.implementProperty(class, property, function(item)
		local key = if property == "Activated" then item.Name else item:GetFullName()
		if not byInstance[key] then byInstance[key] = signal() end
		return byInstance[key]
	end)
end
events("BindableEvent", "Event")
events("RemoteEvent", "OnClientEvent")
events("RemoteEvent", "OnServerEvent")
events("Instance", "DescendantAdded")
events("Instance", "DescendantRemoving")
events("GuiButton", "Activated")
rbx.implementMethod("RemoteEvent", "FireAllClients", function(item, ...) item.OnClientEvent:Fire(...) end)
rbx.implementMethod("Instance", "WaitForChild", function(item, name) return assert(item:FindFirstChild(name), name) end)
local phase = signal()
rbx.implementMethod("Workspace", "GetAttributeChangedSignal", function(_, name)
	assert(name == "MatchPhase")
	return phase
end)

local function make(class, name, parent)
	local item = rbx.Instance.new(class)
	item.Name, item.Parent = name, parent
	return item
end
local world = make("Workspace", "Workspace")
local rs = make("ReplicatedStorage", "ReplicatedStorage")
local scripts = make("ServerScriptService", "ServerScriptService")
local storage = make("ServerStorage", "ServerStorage")
local starter = make("StarterPlayer", "StarterPlayer")
local playerScripts = make("StarterPlayerScripts", "StarterPlayerScripts", starter)
local ui = make("ScreenGui", "GridironUI", make("StarterGui", "StarterGui"))
local manager = make("ModuleScript", "DataManager", make("Folder", "DataSystems", scripts))
local ball = make("Part", "Football", world)
ball.Size, ball.Position, ball.Anchored = rbx.Vector3.new(1.6, 1.1, 1.1), rbx.Vector3.new(2, 3, 0), true
local templates = make("Folder", "Templates", rs)
local tool = make("Tool", "Football Template", templates)
local handle = make("Part", "Handle", tool)
local authored = make("Model", "Ball", templates)
local main = make("Part", "Body", authored)
authored.PrimaryPart = main
local originalLaces = make("Part", "Laces", authored)
local unrelated = make("Part", "SoccerGoal", rs)
local legacy = make("RemoteEvent", "TouchdownEvent", rs)
local legacyCatch = make("RemoteEvent", "OneHandCatchEvent", rs)
local match = make("BindableEvent", "MatchAction", scripts)
local render = signal()
local shake
local running = false
local calls = { cleats = {}, impact = {}, catch = {}, pyro = {} }
local simulated = {}
for name, bucket in calls do
	simulated[name] = function(...) table.insert(bucket, table.pack(...)) end
end
local character = make("Model", "Receiver", world)
local player = make("Player", "Receiver")
local other = make("Player", "Thrower")
local joined = signal()
player.Character = character
local playerGui = make("PlayerGui", "PlayerGui", player)
local replica = make("ScreenGui", "GridironUI", playerGui)
local views = make("Folder", "Views", make("Frame", "Root", replica))
local creator = make("Frame", "CreatorView", views)
creator.Visible = false
local visibility, equipped = signal(), signal()
rbx.implementMethod("Instance", "GetPropertyChangedSignal", function() return visibility end)
rbx.implementMethod("Player", "GetAttributeChangedSignal", function(_, name)
	assert(name == "EquippedVFX")
	return equipped
end)
rbx.implementMethod("RemoteEvent", "FireServer", function(item, ...) item.OnServerEvent:Fire(player, ...) end)
local onInvoke
rbx.implementProperty("BindableFunction", "OnInvoke", function() return onInvoke end, function(_, fn) onInvoke = fn end)
rbx.implementMethod("BindableFunction", "Invoke", function(_, ...) return onInvoke(...) end)
make("Humanoid", "Humanoid", character).Health = 100
local root = make("Part", "HumanoidRootPart", character)
root.Position, root.AssemblyLinearVelocity = rbx.Vector3.new(18, 4, 0), rbx.Vector3.zero
local hand = make("Part", "LeftHand", character)
hand.Position = root.Position + rbx.Vector3.new(1, 0, 0)
local camera = make("Camera", "Camera", world)
camera.CFrame = rbx.CFrame.new(0, 4, 10)
world.CurrentCamera = camera
local floor = make("Part", "TestFloor", world)
local zone = make("Part", "EndZone_Away", world)
zone.Size, zone.Position = rbx.Vector3.new(8, 0.3, 60), rbx.Vector3.new(2, 0, 0)
local services = {
	ReplicatedStorage = rs, ServerScriptService = scripts, ServerStorage = storage, StarterPlayer = starter,
	Players = {
		LocalPlayer = player, PlayerAdded = joined, GetPlayers = function() return {player, other} end,
		GetPlayerFromCharacter = function(_, model) return if model == character then player else nil end,
		FindFirstChild = function(_, name) return if name == other.Name then other elseif name == player.Name then player else nil end,
	},
	RunService = {
		IsRunning = function() return running end, RenderStepped = render,
		BindToRenderStep = function(_, name, _, callback)
			assert(name == "GridironVFXShake")
			shake = callback
		end,
	},
}
rbx.implementMethod("Workspace", "Raycast", function(_, pos)
	return { Position = rbx.Vector3.new(pos.X, 0, pos.Z), Normal = rbx.Vector3.yAxis, Material = floor.Material, Instance = floor }
end)
rbx.implementMethod("Trail", "Clear", function() end)
local env = {
	workspace = world, game = {GetService = function(_, name) return assert(services[name], name) end},
	task = {defer = function(fn) fn() end},
	RaycastParams = {new = function() return {} end},
}
for _, key in { "Instance", "CFrame", "Vector3", "Vector2", "UDim", "UDim2", "Color3", "ColorSequence",
	"NumberSequence", "NumberSequenceKeypoint", "Enum" } do
	env[key] = rbx[key]
end
local required = {}
env.require = function(item)
	if item.Name == "ParticleProfiles" then return simulated end
	if not required[item.Name] then
		local scope = table.clone(env)
		scope.script = item
		required[item.Name] = load(item.Source, item.Name, scope)()
	end
	return required[item.Name]
end
local function apply()
	for _, name in chunks do load(fs.readFile(dir .. name), name, env)() end
end
local function laces(body)
	local detail = assert(body:FindFirstChild("GridironVFXLaces"))
	assert(#detail:GetChildren() == 28 and body.Material == rbx.Enum.Material.Pebble)
	local origin = body.GridironVFXLaceOrigin
	assert(origin == body:FindFirstChildOfClass("Attachment"))
	for _, part in detail:GetChildren() do
		assert(part.Massless and not part.CanCollide and not part.CanTouch and not part.CanQuery)
		local joint = part.RigidConstraint
		assert(joint.Attachment0 == origin and joint.Attachment1.Parent == part)
		assert(((part.CFrame * joint.Attachment1.CFrame).Position - body.CFrame.Position).Magnitude < 1e-4)
	end
end
apply()
local ingress = storage.GridironVFX.Cue
local remote = rs.GridironVFX.Cue
local equip = rs.GridironVFX.SetEquippedVFX
apply()
assert(storage.GridironVFX.Cue == ingress and rs.GridironVFX.Cue == remote)
assert(rs.GridironVFX.SetEquippedVFX == equip)
assert(#playerScripts:GetChildren() == 2 and #rs.GridironVFX:GetChildren() == 7)
laces(ball)
laces(handle)
assert(main.Material == rbx.Enum.Material.Pebble and originalLaces.Parent == authored and not main:FindFirstChild("GridironVFXLaces"))
assert(unrelated.Material ~= rbx.Enum.Material.Pebble and ui.Name == "GridironUI" and manager.Source == "")
running = true
local client = playerScripts.GridironVFXClient
apply()
assert(playerScripts.GridironVFXClient == client and ball.Anchored)
print("Repeat install, runtime guard, templates: OK")

load(scripts.GridironVFXBridge.Source, "bridge", env)()
load(client.Source, "client", env)()
local styles = env.require(rs.GridironVFX.StyleProfiles)
local realistic, emerald = styles.resolve(nil), styles.resolve("EmeraldVolt")
assert(player:GetAttribute("EquippedVFX") == "RealisticTurf" and styles.resolve("unknown") == realistic)
local new = make("Player", "Joining")
joined:Fire(new)
assert(new:GetAttribute("EquippedVFX") == "RealisticTurf")
load(playerScripts.GridironVFXStylePicker.Source, "picker", env)()
local picker = playerGui.GridironVFXPicker
assert(not picker.Enabled and #replica:GetDescendants() == 3)
creator.Visible = true
visibility:Fire()
assert(picker.Enabled and picker.VFXStyles.Text:find("Realistic Turf", 1, true))
picker.VFXStyles.Activated:Fire()
assert(picker.Styles.Visible)
picker.Styles.EmeraldVolt.Activated:Fire()
equipped:Fire()
assert(not picker.Styles.Visible and picker.VFXStyles.Text:find("Emerald Volt", 1, true))
assert(player:GetAttribute("EquippedVFX") == "EmeraldVolt" and other:GetAttribute("EquippedVFX") == "RealisticTurf")
equip.OnServerEvent:Fire(player, "NotAStyle")
equip.OnServerEvent:Fire(player, {"NightParkGold"})
assert(player:GetAttribute("EquippedVFX") == "EmeraldVolt")
creator.Visible = false
visibility:Fire()
assert(not picker.Enabled)
replica.Parent = nil
local legacyRoot = make("Folder", "GridironUI", playerGui)
local locker = make("ScreenGui", "Locker", legacyRoot)
locker.DisplayOrder, locker.Enabled = 51, true
playerGui.DescendantAdded:Fire(legacyRoot)
assert(picker.Enabled and picker.DisplayOrder > locker.DisplayOrder and not picker.Styles.Visible)
locker.Enabled = false
visibility:Fire()
assert(not picker.Enabled and not picker.Styles.Visible)
print("Legacy Locker display order and closed state: OK")
print("Locker/MyPlayer picker, validated equip, and default/fallback: OK")
floor.Material = rbx.Enum.Material.Concrete
match.Event:Fire({Action = "SpinMove", Character = character})
assert(#calls.cleats == 0)
floor.Material = rbx.Enum.Material.Grass
match.Event:Fire({Action = "SpinMove", Character = character})
assert(#calls.cleats == 1 and calls.cleats[1][3])
assert(calls.cleats[1][4] == emerald)
remote.OnClientEvent:Fire("Catch", ball)
assert(#calls.catch == 0)
legacyCatch.OnClientEvent:Fire({Character = character, Hand = "Left"})
assert(#calls.catch == 1 and calls.catch[1][1] == hand.Position)
assert(calls.catch[1][2] == emerald)
ingress.Event:Fire({Action = "HitStick", Position = ball.Position, Player = other})
assert(#calls.impact == 1 and calls.impact[1][3] == true)
assert(calls.impact[1][4] == realistic)

assert(picker.SetEquippedVFX:Invoke("NightParkGold"))
assert(player:GetAttribute("EquippedVFX") == "NightParkGold")
equip.OnServerEvent:Fire(other, "EmeraldVolt")
local gold = styles.resolve("NightParkGold")
ingress.Event:Fire({Action = "Pass", Player = other})
ball.Anchored = false
ball.AssemblyLinearVelocity = rbx.Vector3.new(45, 0, 0)
render:Fire(1/60)
local spiral = assert(world:FindFirstChild("GridironVFXSpiral"))
local trail = assert(spiral:FindFirstChildOfClass("Trail"))
assert(trail.Enabled and trail.Color.Keypoints[1].Value == emerald.trailHead)
world:SetAttribute("IsCarrying", true)
render:Fire(1/60)
assert(not trail.Enabled)
world:SetAttribute("BallCarrier", player.Name)
legacy.OnClientEvent:Fire("Home", 7, 0)
world:SetAttribute("MatchPhase", "Touchdown")
phase:Fire()
assert(#calls.pyro == 3 and calls.pyro[1][1] ~= calls.pyro[3][1])
assert(calls.pyro[1][2] == gold)
local original = camera.CFrame
shake(1/30)
assert(camera.CFrame ~= original)
shake(0.5)
assert(camera.CFrame == original)
print("Turf, catch, hit-stick, vortex, touchdown burst/shake: OK")

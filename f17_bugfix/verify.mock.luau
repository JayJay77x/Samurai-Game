local fs = require("@lune/fs")
local luau = require("@lune/luau")
local rbx = require("@lune/roblox")

local function load(source, env)
	return luau.load(source, { environment = env })
end

local function signal()
	local callbacks = {}
	return {
		Connect = function(_, fn) table.insert(callbacks, fn) end,
		Fire = function(_, ...) for _, fn in callbacks do fn(...) end end,
	}
end

local function node(class, name, parent)
	local item = rbx.Instance.new(class)
	item.Name, item.Parent = name, parent
	return item
end

rbx.implementMethod("Instance", "WaitForChild", function(parent, name)
	return assert(parent:FindFirstChild(name), name)
end)

local starter = node("StarterPlayer", "StarterPlayer")
local scripts = node("StarterPlayerScripts", "StarterPlayerScripts", starter)
local starterGui = node("StarterGui", "StarterGui")
local gui = node("ScreenGui", "GridironUI", starterGui)
local root = node("Frame", "Root", gui)
local hud = node("ScreenGui", "BroadcastMatchHUD", gui)
local labels, fills = {}, {}
for _, name in { "Landscape", "Portrait" } do
	local layout = node("Frame", name, hud)
	local card = node("Frame", "ControlledPlayer", layout)
	labels[name] = node("TextLabel", "StaminaValue", card)
	fills[name] = node("Frame", "Fill", node("Frame", "Stamina", card))
end

local workspace = { Raycast = function() return nil end }
local attributes, signals = {}, {}
local hrp = { Size = rbx.Vector3.new(2, 2, 1), CFrame = rbx.CFrame.identity, Position = rbx.Vector3.zero }
local humanoid = { Health = 100, MoveDirection = rbx.Vector3.zero, WalkSpeed = 18, HipHeight = 2 }
local player = {
	Character = {
		FindFirstChild = function(_, name) if name == "HumanoidRootPart" then return hrp end end,
		FindFirstChildOfClass = function() return humanoid end,
	},
	CharacterAdded = signal(),
	CharacterRemoving = signal(),
	FindFirstChildOfClass = function(_, name) if name == "PlayerGui" then return starterGui end end,
	GetAttribute = function(_, name) return attributes[name] end,
	GetAttributeChangedSignal = function(_, name)
		if not signals[name] then signals[name] = signal() end
		return signals[name]
	end,
	SetAttribute = function(_, name, value)
		if attributes[name] == value then return end
		attributes[name] = value
		if signals[name] then signals[name]:Fire() end
	end,
}
local input = {
	InputBegan = signal(), InputEnded = signal(), GamepadDisconnected = signal(),
	WindowFocusReleased = signal(), GetFocusedTextBox = function() return nil end,
}
local run = { IsEdit = function() return true end, RenderStepped = signal() }
local render = run.RenderStepped
local services = {
	StarterPlayer = starter, StarterGui = starterGui, RunService = run, UserInputService = input,
	ServerStorage = node("ServerStorage", "ServerStorage"), Players = { LocalPlayer = player },
}
local now = 0
local env = {
	game = { PlaceId = 113912396823399, GetService = function(_, name) return assert(services[name], name) end },
	workspace = workspace, os = { clock = function() return now end },
	RaycastParams = { new = function() return {} end },
	Instance = { new = function(class)
		if class ~= "LocalScript" then return {} end
		return rbx.Instance.new(class)
	end },
}
for _, key in { "Enum", "Color3", "UDim", "UDim2", "CFrame", "Vector2", "Vector3" } do env[key] = rbx[key] end

local function check(path)
	local source = fs.readFile(path)
	assert(#source < 8000 and not source:find("\r", 1, true), path)
	local fn = load(source, env)
	local count = 0
	for _, embedded in source:gmatch("%[(=*)%[(.-)%]%1%]") do
		load(embedded, env)
		count += 1
	end
	print(("%s: %d bytes (LF); outer + %d embedded compiled"):format(path, #source, count))
	return fn
end

local installRing = check("f17_bugfix/04_sprint_stamina.luau")
local installDisplay = check("f17_bugfix/05_bind_broadcast_stamina.luau")
local patchClient = check("f17_hub/09_fix_clientmain_legacy.luau")
check("f17_screens/14_settings_view_ui.luau")
check("ui/12_broadcast_hud.luau")

local stale = node("LocalScript", "GridironStaminaRing", scripts)
local foot = node("LocalScript", "GridironFootIndicator", scripts)
installRing()
local footSource = foot.Source
installRing()
assert(scripts.GridironFootIndicator == foot and foot.Source == footSource and not stale.Parent)
installDisplay()
local binder = hud.GridironStaminaDisplay
installDisplay()
assert(hud.GridironStaminaDisplay == binder)

local displayEnv = table.clone(env)
displayEnv.script = binder
load(binder.Source, displayEnv)()
load(footSource, env)()
local function step(dt)
	now += dt
	render:Fire(dt)
end
local function expect(stamina, speed, sprinting)
	assert(attributes.Stamina == stamina and attributes.IsSprinting == sprinting and humanoid.WalkSpeed == speed,
		("stamina=%s sprinting=%s speed=%s"):format(tostring(attributes.Stamina), tostring(attributes.IsSprinting), humanoid.WalkSpeed))
	for name, label in labels do
		assert(label.Text == ("%d%%"):format(stamina))
		assert(math.abs(fills[name].Size.X.Scale - stamina / 100) < 0.0001)
	end
end
local function key(keyCode, userInputType)
	return { KeyCode = rbx.Enum.KeyCode[keyCode], UserInputType = rbx.Enum.UserInputType[userInputType] }
end
local q, lt = key("Q", "Keyboard"), key("ButtonL2", "Gamepad1")
root.Visible = false
input.InputBegan:Fire(q, false)
step(1)
expect(100, 18, false)
humanoid.MoveDirection = rbx.Vector3.new(1, 0, 0)
step(1)
expect(72, 24, true)
input.InputEnded:Fire(q)
step(0.25)
expect(72, 18, false)
step(0.25)
expect(78, 18, false)
input.InputBegan:Fire(lt, false)
step(0.25)
expect(71, 24, true)
input.GamepadDisconnected:Fire(lt.UserInputType)
player:SetAttribute("MobileSprint", true)
step(0.25)
expect(64, 24, true)
root.Visible = true
step(0.25)
expect(64, 18, false)
assert(not attributes.MobileSprint)
root.Visible = false
input.InputBegan:Fire(q, false)
step(3)
expect(0, 18, false)
step(0.5)
expect(11, 18, false)
player.CharacterRemoving:Fire()
expect(100, 18, false)
print("Sprint and both HUD meters: install twice, Q / LT / touch drain, release, regen, menu, exhaustion and reset OK")

local client = node("LocalScript", "ClientMain", node("Folder", "GridironClient", scripts))
local fixture = [=[
local function loadScreen(name)
	return function() return name end
end
return loadScreen("MainMenu")(), loadScreen("MatchHUD")()
]=]
client.Source = fixture
patchClient()
local patched = client.Source
local stub, native = load(patched, env)()
assert(type(stub) == "table" and stub:show() == nil and native == "MatchHUD")
client.Source = patched:gsub("local _f17ScreenStub\n_f17ScreenStub =", "local _f17ScreenStub =") .. "\n-- live customization"
patchClient()
assert(client.Source == patched .. "\n-- live customization")
patchClient()
assert(client.Source == patched .. "\n-- live customization")
print("ClientMain legacy screen stubs: callable, gameplay preserved, existing source repaired, reapply is a no-op")

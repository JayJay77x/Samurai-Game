local fs = require("@lune/fs")
local luau = require("@lune/luau")
local rbx = require("@lune/roblox")
local Instance, CFrame, Vector3 = rbx.Instance, rbx.CFrame, rbx.Vector3
local enum = rbx.Enum
local function make(class, name, parent)
	local item = Instance.new(class)
	item.Name, item.Parent = name, parent
	return item
end
local function compile(source, name, env)
	return luau.load(source, { debugName = name, environment = env })
end
local function signal()
	local event = {}
	function event:Connect(fn)
		self.fire = fn
		return { Disconnect = function() self.fire = nil end }
	end
	return event
end

local install = {}
for i, name in { "01_repair_player_rig.luau", "02_install_player_locomotion.luau" } do
	local source = fs.readFile("f17_player_anim/" .. name)
	assert(#source < 8000 and not source:find("\r", 1, true))
	compile(source, name)
	for block in source:gmatch("%[==%[(.-)%]==%]") do
		if block:find("local Players", 1, true) then compile(block, name .. " runtime") end
	end
	install[i] = source
	print(("%s: %d LF bytes; compile OK"):format(name, #source))
end

local starter = make("StarterPlayer", "StarterPlayer")
local rs = make("ReplicatedStorage", "ReplicatedStorage")
local rig = make("Model", "StarterCharacter", starter)
local hum = make("Humanoid", "Humanoid", rig)
hum.RigType = enum.HumanoidRigType.R15
local function part(name, position)
	local p = make("Part", name, rig)
	p.CFrame, p.Size, p.Anchored = CFrame.new(position, 0, 0), Vector3.one, true
	return p
end
local root = part("HumanoidRootPart", 0)
for i, spec in {
	{"Root", "HumanoidRootPart", "LowerTorso"}, {"Waist", "LowerTorso", "UpperTorso"},
	{"Neck", "UpperTorso", "Head"}, {"LeftShoulder", "UpperTorso", "LeftUpperArm"},
	{"LeftElbow", "LeftUpperArm", "LeftLowerArm"}, {"LeftWrist", "LeftLowerArm", "LeftHand"},
	{"RightShoulder", "UpperTorso", "RightUpperArm"}, {"RightElbow", "RightUpperArm", "RightLowerArm"},
	{"RightWrist", "RightLowerArm", "RightHand"}, {"LeftHip", "LowerTorso", "LeftUpperLeg"},
	{"LeftKnee", "LeftUpperLeg", "LeftLowerLeg"}, {"LeftAnkle", "LeftLowerLeg", "LeftFoot"},
	{"RightHip", "LowerTorso", "RightUpperLeg"}, {"RightKnee", "RightUpperLeg", "RightLowerLeg"},
	{"RightAnkle", "RightLowerLeg", "RightFoot"},
} do
	local name, a, b = spec[1], rig[spec[2]], part(spec[3], i)
	if name == "Neck" then
		local weld = make("WeldConstraint", "GridironWeld", b)
		weld.Part0, weld.Part1 = a, b
	else
		local motor = make("Motor6D", name, b)
		motor.Part0, motor.Part1, motor.C0, motor.C1 = a, b, CFrame.new(1, 0, 0), CFrame.identity
		motor.Enabled = name ~= "Waist"
	end
end
local accessory = part("Helmet", 16)
local helmetWeld = make("WeldConstraint", "HelmetWeld", accessory)
helmetWeld.Part0, helmetWeld.Part1 = rig.Head, accessory
local actions = make("ModuleScript", "MatchActionAnimator", rs)
local runtimeEnv = {
	Instance = Instance, Enum = enum, CFrame = CFrame,
	game = { GetService = function(_, name)
		return ({ StarterPlayer = starter, RunService = { IsRunning = function() return false end }, ReplicatedStorage = rs })[name]
	end },
}
for _, dir in { "f2/rig/", "anim/" } do
	local parts = {}
	for _, file in fs.readDir(dir) do
		if file:find("MatchActionAnimator_part", 1, true) then table.insert(parts, file) end
	end
	table.sort(parts)
	local source = ""
	for _, file in parts do source ..= assert(fs.readFile(dir .. file):match("%[==%[(.-)%]==%]")) end
	actions.Source = source
	for _ = 1, 2 do
		compile(install[1], "rig", runtimeEnv)()
		compile(install[2], "install", runtimeEnv)()
	end
	compile(actions.Source, "patched " .. dir)
	local _, markers = actions.Source:gsub("Gridiron player locomotion handoff", "")
	assert(markers == (if dir == "f2/rig/" then 1 else 0))
end
local neck = rig.Head.Neck
assert(neck.Part0 == rig.UpperTorso and neck.Part1 == rig.Head)
assert((neck.Part0.CFrame * neck.C0).Position == (neck.Part1.CFrame * neck.C1).Position)
assert(not root.Anchored and not rig.Head.Anchored and rig.UpperTorso.Waist.Enabled)
assert(rig.UpperTorso.Waist.C0 == CFrame.new(1, 0, 0))
assert(helmetWeld.Parent == accessory and not rig.Head:FindFirstChild("GridironWeld"))
local motorCount, controllerCount = 0, 0
for _, item in rig:GetDescendants() do
	if item:IsA("Motor6D") then motorCount += 1 end
	if item.Name == "GridironPlayerLocomotion" then controllerCount += 1 end
end
assert(motorCount == 15 and controllerCount == 1)
print("R15 neck, retained offsets, helmet weld, and both installer variants: OK")

local tracks, current = {}, nil
local animator = {}
function animator:LoadAnimation(animation)
	local track = { Length = 1, TimePosition = 0 }
	function track:Play(fade)
		assert(fade > 0)
		current = animation.Name
	end
	function track:Stop(fade)
		assert(fade > 0)
		if current == animation.Name then current = nil end
	end
	function track:AdjustSpeed(rate) self.rate = rate end
	tracks[animation.Name] = track
	return track
end
local state = enum.HumanoidStateType.Running
local fakeHum = { MoveDirection = Vector3.zero, Died = signal() }
function fakeHum:GetState() return state end
function fakeHum:WaitForChild(name) assert(name == "Animator"); return animator end
local fakeRoot = { AssemblyLinearVelocity = Vector3.zero }
local fakeChar = {}
function fakeChar:WaitForChild(name)
	return assert(({ Humanoid = fakeHum, HumanoidRootPart = fakeRoot })[name])
end
local player = { Character = fakeChar, CharacterRemoving = signal() }
local frame = signal()
compile(rig.GridironPlayerLocomotion.Source, "runtime", {
	Enum = enum, Vector3 = Vector3, script = { Parent = fakeChar },
	Instance = { new = function() return {} end },
	game = { GetService = function(_, name)
		return ({ Players = { LocalPlayer = player }, RunService = { PreAnimation = frame } })[name]
	end },
})()
local function tick(expected)
	frame.fire(1 / 60)
	assert(current == expected, ("expected %s, got %s"):format(tostring(expected), tostring(current)))
end
tick("Idle")
fakeHum.MoveDirection = Vector3.one
fakeRoot.AssemblyLinearVelocity = Vector3.new(16, 0, 0)
tick("Run")
tracks.Run.TimePosition = 0.4
tracks.Sprint.Length = 0
fakeRoot.AssemblyLinearVelocity = Vector3.new(22, 0, 0)
tick("Run")
tracks.Sprint.Length = 2
tick("Sprint")
assert(tracks.Sprint.TimePosition == 0.8)
fakeRoot.AssemblyLinearVelocity = Vector3.new(17.5, 0, 0)
tick("Sprint")
fakeRoot.AssemblyLinearVelocity = Vector3.new(16, 0, 0)
tick("Run")
state = enum.HumanoidStateType.Jumping
tick("Jump")
state = enum.HumanoidStateType.Freefall
tick("Jump")
frame.fire(0.25)
assert(current == "Fall")
state = enum.HumanoidStateType.Landed
tick("Run")
fakeHum.Died.fire()
assert(not current and not frame.fire)
print("Idle → run → sprint → run → jump → fall → land; cross-fades and cleanup: OK")

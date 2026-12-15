local fs = require("@lune/fs")
local luau = require("@lune/luau")
local rbx = require("@lune/roblox")

local directory = "f17_pro_anim/"
local chunks = {}
for _, name in fs.readDir(directory) do
	if name:match("^%d%d_.*%.luau$") then table.insert(chunks, name) end
end
table.sort(chunks)
assert(#chunks == 7)

local function compile(source, name, env)
	return luau.load(source, {debugName = name, environment = env})
end

for _, name in chunks do
	local source = fs.readFile(directory .. name)
	assert(#source < 8000 and not source:find("\r"), name .. " must be <8,000 bytes and LF-only")
	compile(source, name)
	local embedded = 0
	for code in source:gmatch("%[==%[(.-)%]==%]") do
		compile(code, name .. " embedded")
		embedded += 1
	end
	assert(embedded > 0, name)
	print(("%s: %d bytes, LF; outer + %d embedded compile OK"):format(name, #source, embedded))
end

local Instance, CFrame, Enum = rbx.Instance, rbx.CFrame, rbx.Enum
local heartbeat, disconnects
local function signal()
	return {Connect = function(_, cb)
		heartbeat = cb
		return {Disconnect = function() heartbeat = nil; disconnects += 1 end}
	end}
end
rbx.implementMethod("Instance", "WaitForChild", function(parent, name)
	return assert(parent:FindFirstChild(name), name)
end)
rbx.implementMethod("Keyframe", "AddMarker", function(frame, marker)
	marker.Parent = frame
end)
rbx.implementProperty("Instance", "ChildAdded", function()
	return {Connect = function() end}
end)
rbx.implementProperty("Instance", "Destroying", function()
	return {Connect = function() return {Disconnect = function() end} end}
end)

local tracks, delayed = {}, {}
rbx.implementMethod("Animator", "LoadAnimation", function(_, animation)
	local track = {
		id = animation.AnimationId, Length = 1,
		Play = function(self, fade) self.IsPlaying, self.fadeIn = true, fade end,
		Stop = function(self, fade) self.IsPlaying, self.fadeOut = false, fade end,
	}
	table.insert(tracks, track)
	return track
end)

local function make(class, name, parent)
	local item = Instance.new(class)
	item.Name, item.Parent = name, parent
	return item
end

local parents = {
	LowerTorso = "HumanoidRootPart", UpperTorso = "LowerTorso", Head = "UpperTorso",
	LeftUpperArm = "UpperTorso", LeftLowerArm = "LeftUpperArm", LeftHand = "LeftLowerArm",
	RightUpperArm = "UpperTorso", RightLowerArm = "RightUpperArm", RightHand = "RightLowerArm",
	LeftUpperLeg = "LowerTorso", LeftLowerLeg = "LeftUpperLeg", LeftFoot = "LeftLowerLeg",
	RightUpperLeg = "LowerTorso", RightLowerLeg = "RightUpperLeg", RightFoot = "RightLowerLeg",
}
local function makeRig(parent)
	local rig = make("Model", "R15Mock", parent)
	local humanoid = make("Humanoid", "Humanoid", rig)
	humanoid.RigType, humanoid.Health = Enum.HumanoidRigType.R15, 100
	make("Animator", "Animator", humanoid)
	local parts = {HumanoidRootPart = make("Part", "HumanoidRootPart", rig)}
	local motors = {}
	for part in parents do parts[part] = make("Part", part, rig) end
	for part, parentName in parents do
		local motor = make("Motor6D", if part == "LowerTorso" then "Root" else part .. "Motor", parts[parentName])
		motor.Part0, motor.Part1 = parts[parentName], parts[part]
		motor.Transform = CFrame.identity
		motors[part] = motor
	end
	return rig, motors
end

local expected = {
	StrideCatch = {"CatchSnap", "SpeedBurst"}, HighPointSnag = {"CatchSnap", "LandImpact"},
	OneHandCatch = {"CatchSnap", "LandImpact"}, DivingCatch = {"CatchSnap", "LandImpact"},
	QBPocketIdle = {}, QBQuickSlant = {"ThrowRelease"}, QBDeepBomb = {"ThrowRelease"}, QBThrowOnRun = {"ThrowRelease", "LandImpact"},
	WRStance = {}, JukeLeft = {"AnkleBreakerCheck", "EvasionStart", "SpeedBurst", "EvasionEnd"},
	JukeRight = {"AnkleBreakerCheck", "EvasionStart", "SpeedBurst", "EvasionEnd"},
	SpinMove = {"EvasionStart", "EvasionEnd", "SpeedBurst"}, StiffArm = {"StiffArmHitStart", "StiffArmHitEnd", "SpeedBurst"},
	Truck = {"TruckHitStart", "TruckHitEnd"}, BallSecurityTuck = {"BallTuckStart", "BallTuckEnd"},
	ReverseHurdle = {"EvasionStart", "EvasionEnd", "LandImpact"}, SprintLean = {},
	Backpedal = {}, PressJam = {"TackleHit"}, DiveTackle = {"TackleHit", "LandImpact"}, HitStick = {"TackleHit"}, PassSwat = {"SwatPeak", "LandImpact"},
	ShowcaseIdle = {}, TDFistPump = {"LandImpact"}, TDGriddy = {}, TDBackflip = {"LandImpact"},
}
local loops = {QBPocketIdle = true, WRStance = true, SprintLean = true, Backpedal = true, ShowcaseIdle = true}

local function near(a, b, tolerance)
	assert(math.abs(a - b) < (tolerance or 0.0002), ("%f differs from %f"):format(a, b))
end

local function nearFrame(a, b, tolerance)
	near((a.Position - b.Position).Magnitude, 0, tolerance)
	near(a.LookVector:Dot(b.LookVector), 1, tolerance)
	near(a.UpVector:Dot(b.UpVector), 1, tolerance)
end

local function checkSequence(sequence, markers, blender)
	local name = sequence.Name
	assert(sequence:IsA("KeyframeSequence") and sequence.Loop == (loops[name] == true), name)
	assert(sequence:GetAttribute("FadeIn") > 0 and sequence:GetAttribute("FadeOut") > 0, name)
	assert(sequence:GetAttribute("Group") and sequence:GetAttribute("PriorityName") and sequence:GetAttribute("Cooldown") > 0
		and sequence:GetAttribute("Lock") >= 0, name)
	local frames = sequence:GetChildren()
	table.sort(frames, function(a, b) return a.Time < b.Time end)
	assert(#frames >= 6 and frames[1].Time == 0, name)
	local found = {}
	for i, frame in frames do
		assert(frame:IsA("Keyframe") and (i == 1 or frame.Time > frames[i - 1].Time), name)
		local count = 0
		for _, item in frame:GetDescendants() do
			if item:IsA("Pose") then
				assert(item.Name == "HumanoidRootPart" and item.Parent == frame or parents[item.Name] == item.Parent.Name, item.Name)
				assert(item.Weight == 1, item.Name)
				count += 1
			else
				assert(item:IsA("KeyframeMarker") and item.Parent == frame and item.Value == name, item.Name)
				assert(not found[item.Name], name .. ": repeated " .. item.Name)
				found[item.Name] = i
			end
		end
		assert(count == 16, name)
		if i > 1 then
			local at = blender.SampleSequence(sequence, frame.Time, false)
			local before = blender.SampleSequence(sequence, frame.Time - .000001, false)
			for part, cf in at do nearFrame(cf, before[part]) end
		end
	end
	for _, marker in markers do assert(found[marker], name .. ": missing " .. marker) end
	if name == "Truck" or name == "BallSecurityTuck" then
		assert(found[markers[1]] < found[markers[2]] and found[markers[2]] < found.CancelWindow, name)
	end
	if not sequence.Loop then
		assert(found.CancelWindow == #frames, name .. ": missing final cancel window")
	else
		local length = frames[#frames].Time
		local first = blender.SampleSequence(sequence, 0, false)
		local last = blender.SampleSequence(sequence, length, false)
		local beforeWrap = blender.SampleSequence(sequence, length - .000001, true)
		local afterWrap = blender.SampleSequence(sequence, length + .000001, true)
		for part, cf in first do
			nearFrame(cf, last[part])
			nearFrame(cf, beforeWrap[part])
			nearFrame(cf, afterWrap[part])
		end
	end
	if name == "SpinMove" or name == "TDBackflip" then
		local total = 0
		local last = blender.SampleSequence(sequence, 0).LowerTorso
		for i = 2, #frames do
			local current = blender.SampleSequence(sequence, frames[i].Time).LowerTorso
			local _, angle = last:ToObjectSpace(current):ToAxisAngle()
			assert(angle < math.rad(120), name .. ": rotation segment too large")
			total += angle
			last = current
		end
		assert(total >= math.rad(350), name .. ": no full turn")
	end
end

local function checkBlender(blender, rig, motors)
	local function sequence(name, x, finish, style, direction)
		local seq = make("KeyframeSequence", name)
		seq.Loop = false
		for i = 0, 1 do
			local frame = make("Keyframe", tostring(i), seq)
			frame.Time = i
			local root = make("Pose", "HumanoidRootPart", frame)
			local lower = make("Pose", "LowerTorso", root)
			local upper = make("Pose", "UpperTorso", lower)
			upper.CFrame = CFrame.new(0, 3, 0)
			lower.CFrame = CFrame.new(if i == 0 then x else finish, 0, 0)
			lower.EasingStyle = style or Enum.PoseEasingStyle.Linear
			lower.EasingDirection = direction or Enum.PoseEasingDirection.In
		end
		return seq
	end
	local styles, directions = Enum.PoseEasingStyle, Enum.PoseEasingDirection
	local a, b = sequence("A", 0, 4, styles.Cubic, directions.Out), sequence("B", 8, 8)
	local empty = make("KeyframeSequence", "Empty")
	assert(not next(blender.SampleSequence(empty, 100, true)))
	assert(not pcall(blender.SampleSequence, rig, 0))
	assert(not pcall(blender.New, make("Model", "Invalid")))
	near(blender.SampleSequence(a, .5).LowerTorso.X, .5)
	near(blender.SampleSequence(a, 1.5).LowerTorso.X, 4)
	near(blender.SampleSequence(a, 1.5, true).LowerTorso.X, .5)
	local legacyCubic = sequence("LegacyCubic", 0, 1, styles.Cubic, directions.In)
	near(blender.SampleSequence(legacyCubic, .5).LowerTorso.X, .875)
	local hasCubicV2, cubicV2 = pcall(function() return styles.CubicV2 end)
	if hasCubicV2 and cubicV2 then
		local modernCubic = sequence("CubicV2", 0, 1, cubicV2, directions.In)
		near(blender.SampleSequence(modernCubic, .5).LowerTorso.X, .125)
	end
	local bounceOut = sequence("BounceOut", 0, 1, styles.Bounce, directions.In)
	local bounceIn = sequence("BounceIn", 0, 1, styles.Bounce, directions.Out)
	local bounceInOut = sequence("BounceInOut", 0, 1, styles.Bounce, directions.InOut)
	near(blender.SampleSequence(bounceOut, .5).LowerTorso.X, .765625)
	near(blender.SampleSequence(bounceIn, .5).LowerTorso.X, .234375)
	near(blender.SampleSequence(bounceInOut, .25).LowerTorso.X, .1171875)
	near(blender.SampleSequence(bounceInOut, .75).LowerTorso.X, .8828125)
	local elasticOut = sequence("ElasticOut", 0, 1, styles.Elastic, directions.In)
	local elasticIn = sequence("ElasticIn", 0, 1, styles.Elastic, directions.Out)
	near(blender.SampleSequence(elasticOut, .075).LowerTorso.X, 1)
	near(blender.SampleSequence(elasticIn, .925).LowerTorso.X, 0)

	local controller = blender.New(rig, {autoStep = false})
	local root, waist = motors.LowerTorso, motors.UpperTorso
	controller:CrossFade(a, b, .5, {fromTime = .5, mask = {Root = true}})
	near(root.Transform.X, .5)
	local previous = .5
	for i = 1, 10 do
		controller:Step(.05)
		local t = i / 10
		local from = 4 * (.5 + i * .05) ^ 3
		local alpha = t * t * (3 - 2 * t)
		near(root.Transform.X, from + (8 - from) * alpha)
		assert(root.Transform.X > previous)
		previous = root.Transform.X
		nearFrame(waist.Transform, CFrame.identity)
	end

	controller:BlendTo(a, .5, {startTime = .5, speed = 0})
	near(root.Transform.X, 8)
	controller:Step(.1)
	local mid = root.Transform
	controller:BlendTo(b, .5)
	nearFrame(root.Transform, mid)
	controller:Step(.2)
	mid = root.Transform
	controller:Stop(.4)
	nearFrame(root.Transform, mid)
	controller:Step(.2)
	near(root.Transform.X, mid.X / 2)
	controller:Step(.2)
	nearFrame(root.Transform, CFrame.identity)
	nearFrame(waist.Transform, CFrame.identity)
	controller:BlendTo(empty, 0)
	nearFrame(root.Transform, CFrame.identity)
	assert(not pcall(controller.Step, controller, -1))
	controller:Destroy()
	assert(not pcall(controller.BlendTo, controller, b))

	heartbeat, disconnects = nil, 0
	controller = blender.New(rig)
	controller:BlendTo(b, .4)
	assert(heartbeat)
	heartbeat(.2)
	near(root.Transform.X, 4)
	controller:Stop(.4)
	heartbeat(.4)
	assert(heartbeat == nil and disconnects == 1)
	nearFrame(root.Transform, CFrame.identity)
	controller:Destroy()
end

local function verify(builderDir, parkInstalled)
	local rs = make("ReplicatedStorage", "ReplicatedStorage")
	local starter = make("StarterPlayer", "StarterPlayer")
	local workspace = make("Workspace", "Workspace")
	local studio = true
	local services = {
		ReplicatedStorage = rs, StarterPlayer = starter, Workspace = workspace, Players = {}, UserInputService = {},
		RunService = {
			IsStudio = function() return studio end, IsServer = function() return true end,
			PreSimulation = if parkInstalled then signal() else nil,
			Stepped = {Connect = function(_, cb)
				return signal():Connect(function(dt) cb(0, dt) end)
			end},
		},
		KeyframeSequenceProvider = {RegisterKeyframeSequence = function(_, sequence) return "mock://" .. sequence.Name end},
	}
	local env = {
		game = {GetService = function(_, name) return assert(services[name], name) end}, workspace = workspace,
		Instance = Instance, CFrame = CFrame, Enum = Enum, Vector3 = rbx.Vector3,
		task = {delay = function(_, cb) table.insert(delayed, cb) end},
	}
	local poseCache = {}
	env.require = function(module)
		local isLibrary = module.Name:match("^GridironPro") ~= nil
		if isLibrary and poseCache[module] then return poseCache[module] end
		local scope = table.clone(env)
		scope.script = module
		local result = compile(module.Source, module.Name, scope)()
		if isLibrary then poseCache[module] = result end
		return result
	end
	local function run(path) compile(fs.readFile(path), path, env)() end

	local base = fs.readDir(builderDir)
	table.sort(base)
	for _, name in base do
		if name:find("GridironAnimationBuilder_part") or name:find("MatchActionAnimator_part") then
			run(builderDir .. name)
		end
	end
	local builder, animator = rs.GridironAnimationBuilder, rs.MatchActionAnimator
	local untouched
	if parkInstalled then
		run("f17_park_anim/01_r15_footwork.luau")
		run("f17_park_anim/02_r15_air_ball_score.luau")
		run("f17_park_anim/03_install_r15_actions.luau")
		untouched = rs.GridironAnimations.PowerHurdle
		rs.GridironAnimations.JukeLeft:SetAttribute("AssetId", "rbxassetid://123")
		assert(rs.GridironAnimations.QBThrow and rs.GridironAnimations.TDCelebration)
		rs.GridironAnimations.TDCelebration:SetAttribute("Group", "Legacy")
	end
	local builderSource, animatorSource
	for pass = 1, 2 do
		for i, name in chunks do
			if pass == 2 and i == 7 then
				local library = rs.GridironProCatching
				local source, count = library.Source:gsub("local ready = {R={%-10", "local ready = {R={-22", 1)
				assert(count == 1)
				library.Source = source
			end
			run(directory .. name)
		end
		local B, A = env.require(builder), env.require(animator)
		local folder = rs.GridironAnimations
		if pass == 1 then
			builderSource, animatorSource = builder.Source, animator.Source
			untouched = untouched or folder.PowerHurdle
			folder.QBQuickSlant:SetAttribute("AssetId", 456)
			folder.Truck:SetAttribute("AssetId", 852)
		else
			assert(builderSource == builder.Source and animatorSource == animator.Source, "non-idempotent source")
			assert(folder.QBQuickSlant:GetAttribute("AssetId") == 456)
			assert(folder.Truck:GetAttribute("AssetId") == 852)
		end
		assert(folder.PowerHurdle == untouched and B.Ensure() == folder)
		local opening = A.Blender.SampleSequence(folder.StrideCatch, 0).LowerTorso
		local pitch = math.rad(if pass == 1 then -10 else -22)
		nearFrame(opening, CFrame.new(0, -.1, 0) * CFrame.Angles(pitch, 0, 0))
		if parkInstalled then assert(folder.JukeLeft:GetAttribute("AssetId") == "rbxassetid://123") end
		assert(A.Resolve("QBThrow") == "QBQuickSlant" and A.Resolve("Pass Ball") == "QBQuickSlant")
		for _, alias in {"Truck", "Truck Stick", "Lower Shoulder", "Power Truck"} do
			assert(A.Resolve(alias) == "Truck", alias)
		end
		for _, alias in {"Ball Tuck", "Ball Security", "Ball Security Tuck", "Protect Ball", "Cover Ball"} do
			assert(A.Resolve(alias) == "BallSecurityTuck", alias)
		end
		assert(folder[A.Resolve("TDCelebration")]:GetAttribute("Group") == "Celebration")
		assert(A.Resolve("TDCelebration") ~= "TDCelebration")
		assert(folder[A.Resolve("Catch")]:GetAttribute("Group") == "Catch")
		assert(folder[A.Resolve("Defense")]:GetAttribute("Group") == "Defense")
		assert(A.Resolve("Juke", "Left") == "JukeLeft" and A.Resolve("Juke", "Right") == "JukeRight")
		assert(A.Resolve("not a move") == nil)
		local defs, order = {}, {}
		for _, d in B.DEFS do defs[d.name] = (defs[d.name] or 0) + 1 end
		for _, name in A.Order do order[name] = (order[name] or 0) + 1 end
		local count = 0
		for name, markers in expected do
			assert(A.Aliases[name:lower()] == name and A.Resolve(name) == name, name)
			assert(defs[name] == 1 and order[name] == 1 and B.ProNames[name], name)
			checkSequence(folder[name], markers, A.Blender)
			count += 1
		end
		local installed = 0
		for _ in B.ProNames do installed += 1 end
		assert(installed == count and count == 26)
		if pass == 2 then
			local rig, motors = makeRig(workspace)
			checkBlender(A.Blender, rig, motors)
			local blender = A.Blender
			local controller = blender.New(rig, {autoStep = false})
			local from, start = folder.StiffArm, .18
			local stride = blender.SampleSequence(from, 0)
			controller:BlendTo(from, 0, {startTime = start})
			for _, name in {"Truck", "BallSecurityTuck", "SprintLean"} do
				local target = folder[name]
				if name ~= "SprintLean" then
					local opening = blender.SampleSequence(target, 0)
					local closing = blender.SampleSequence(target, target:GetAttribute("Length"))
					for part, cf in stride do
						nearFrame(opening[part], cf)
						nearFrame(closing[part], cf)
					end
				end
				local before = blender.SampleSequence(from, start)
				controller:CrossFade(from, target, .2)
				for part, motor in motors do nearFrame(motor.Transform, before[part]) end
				controller:Step(.1)
				local sourceMid = blender.SampleSequence(from, start + .1)
				local targetMid = blender.SampleSequence(target, .1)
				for part, motor in motors do nearFrame(motor.Transform, sourceMid[part]:Lerp(targetMid[part], .5)) end
				controller:Step(.1)
				local finish = blender.SampleSequence(target, .2)
				for part, motor in motors do nearFrame(motor.Transform, finish[part]) end
				from, start = target, .2
			end
			controller:Destroy()
			for _, name in {"QBQuickSlant", "QBPocketIdle", "Truck", "BallSecurityTuck"} do
				assert(A.Play(rig, name, {force = true}))
				local track = tracks[#tracks]
				assert(track.id == "mock://" .. name and track.fadeIn > 0 and track.Looped == (loops[name] == true))
				delayed[#delayed]()
				assert(not track.IsPlaying and track.fadeOut > 0)
			end
		end
	end
	studio = false
	local live = env.require(animator)
	local folder = rs.GridironAnimations
	folder.StiffArm:SetAttribute("AssetId", 951)
	folder.Truck:SetAttribute("AssetId", "")
	assert(live.Resolve("truck") == "StiffArm")
	local rig = makeRig(workspace)
	local played, selected = live.Play(rig, "Truck", {force = true})
	assert(played and selected == "StiffArm" and tracks[#tracks].id == "rbxassetid://951")
	assert(live.Resolve("truckstick") == "Truck")
	folder.Truck:SetAttribute("AssetId", 852)
	assert(live.Resolve("truck") == "Truck")
	folder.Truck:SetAttribute("AssetId", "")
	live.Config.Overrides.Truck = "rbxassetid://753"
	assert(live.Resolve("truck") == "Truck")
	folder.QBQuickSlant:SetAttribute("AssetId", "")
	local throws = {"QBThrow", "QBPass", "PassBall", "ThrowBall", "Pass", "Throw"}
	if parkInstalled then
		folder.QBThrow:SetAttribute("AssetId", 123)
		for _, alias in throws do assert(live.Resolve(alias) == "QBThrow", alias) end
	end
	folder.QBQuickSlant:SetAttribute("AssetId", 456)
	for _, alias in throws do assert(live.Resolve(alias) == "QBQuickSlant", alias) end
	folder.QBQuickSlant:SetAttribute("AssetId", "")
	live.Config.Overrides.QBQuickSlant = "rbxassetid://789"
	for _, alias in throws do assert(live.Resolve(alias) == "QBQuickSlant", alias) end
	folder.OneHandCatch:SetAttribute("AssetId", 321)
	live.Config.Overrides.Griddy = 654
	folder.JukeRight:SetAttribute("AssetId", 987)
	folder.JukeLeft:SetAttribute("AssetId", "")
	for _ = 1, 20 do
		assert(live.Resolve("Catch") == "OneHandCatch")
		assert(live.Resolve("Catch", "Left") == "OneHandCatch")
		assert(live.Resolve("TDCelebration") == "Griddy")
		assert(live.Resolve("Juke") == "JukeRight")
		assert(live.Resolve("Juke", "Left") == "JukeLeft")
		assert(live.Resolve("Juke", "Right") == "JukeRight")
	end
	assert(folder[live.Resolve("Defense")]:GetAttribute("Group") == "Defense")
	print(("%s: 26 moves, R15 hierarchy, markers, rotation/loop continuity, aliases, assets and double install OK"):format(builderDir))
end

verify("f2/rig/", true)
verify("anim/", false)
print("Motor6D: cubic/linear/bounce/elastic samples, legacy direction, masked dual playback, interrupted fades, manual/auto steps and stop OK")
print("MatchActionAnimator: mock R15 playback, Studio sequence priority and track fade-out OK")
print("Carrier pack: matching stride endpoints, 200 ms cross-fades and live Truck fallback OK")

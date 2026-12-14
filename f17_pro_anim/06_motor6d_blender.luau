-- Studio command bar, Edit mode.
local rs = game:GetService("ReplicatedStorage")
local module = rs:FindFirstChild("GridironMotor6DBlender") or Instance.new("ModuleScript")
module.Name = "GridironMotor6DBlender"
module.Source = [==[
local run = game:GetService("RunService")
local Easing = Enum.PoseEasingStyle
local Direction = Enum.PoseEasingDirection
local identity = CFrame.identity
local Blender = {}
local Controller = {}
Controller.__index = Controller

local function smooth(a)
	return a * a * (3 - 2 * a)
end

local function cubicOut(a)
	return 1 - (1 - a) ^ 3
end

local function bounceOut(a)
	if a < 1 / 2.75 then return 7.5625 * a ^ 2 end
	if a < 2 / 2.75 then return 7.5625 * (a - 1.5 / 2.75) ^ 2 + .75 end
	if a < 2.5 / 2.75 then return 7.5625 * (a - 2.25 / 2.75) ^ 2 + .9375 end
	return 7.5625 * (a - 2.625 / 2.75) ^ 2 + .984375
end

local function elasticOut(a)
	if a == 0 or a == 1 then return a end
	return 2 ^ (-10 * a) * math.sin((10 * a - .75) * (2 * math.pi / 3)) + 1
end

local function ease(pose, a)
	local style, direction = pose.EasingStyle, pose.EasingDirection
	if style == Easing.Constant then return 0 end
	local curve
	if style.Name == "CubicV2" then
		curve = cubicOut
	else
		if style == Easing.Cubic then curve = cubicOut
		elseif style == Easing.Bounce then curve = bounceOut
		elseif style == Easing.Elastic then curve = elasticOut
		else return a end
		if direction == Direction.In then direction = Direction.Out
		elseif direction == Direction.Out then direction = Direction.In end
	end
	if direction == Direction.In then return 1 - curve(1 - a) end
	if direction == Direction.Out then return curve(a) end
	return if a < .5 then (1 - curve(1 - 2 * a)) / 2 else (1 + curve(2 * a - 1)) / 2
end

local function compile(sequence)
	assert(sequence:IsA("KeyframeSequence"), "Expected a KeyframeSequence")
	local frames = {}
	for _, child in sequence:GetChildren() do
		if child:IsA("Keyframe") then table.insert(frames, child) end
	end
	table.sort(frames, function(a, b) return a.Time < b.Time end)

	local tracks = {}
	for _, frame in frames do
		for _, pose in frame:GetDescendants() do
			if pose:IsA("Pose") and pose.Weight > 0 and pose.Parent:IsA("Pose") then
				local track = tracks[pose.Name]
				if not track then
					track = {}
					tracks[pose.Name] = track
				end
				table.insert(track, {time = frame.Time, pose = pose})
			end
		end
	end
	return tracks, if #frames > 0 then frames[#frames].Time else 0
end

local function sample(tracks, length, t, looped)
	local result = {}
	t = if looped and length > 0 then t % length else math.clamp(t, 0, length)
	for joint, track in tracks do
		local lo, hi = 1, #track
		while lo < hi do
			local mid = math.ceil((lo + hi) / 2)
			if track[mid].time <= t then lo = mid else hi = mid - 1 end
		end
		local from, to = track[lo], track[lo + 1]
		if to and t > from.time then
			local a = ease(from.pose, (t - from.time) / (to.time - from.time))
			result[joint] = from.pose.CFrame:Lerp(to.pose.CFrame, a)
		else
			result[joint] = from.pose.CFrame
		end
	end
	return result
end

function Blender.SampleSequence(sequence, t, looped)
	local tracks, length = compile(sequence)
	if looped == nil then looped = sequence.Loop end
	return sample(tracks, length, t, looped)
end

local function playback(sequence, opts)
	local tracks, length = compile(sequence)
	return {
		sequence = sequence, tracks = tracks, length = length,
		time = opts.startTime or 0, speed = opts.speed or 1, mask = opts.mask,
		looped = if opts.looped == nil then sequence.Loop else opts.looped,
	}
end

local function advance(layer, dt)
	if not layer then return {} end
	layer.time += dt * layer.speed
	return sample(layer.tracks, layer.length, layer.time, layer.looped)
end

function Blender.New(rig, opts)
	assert(rig:IsA("Model"), "Expected an R15 model")
	local humanoid = rig:FindFirstChildOfClass("Humanoid")
	assert(not humanoid or humanoid.RigType == Enum.HumanoidRigType.R15, "Expected an R15 rig")
	local joints = {}
	for _, child in rig:GetDescendants() do
		if child:IsA("Motor6D") and child.Part1 and child.Part1:IsDescendantOf(rig) then
			joints[child.Part1.Name] = child
		end
	end
	assert(joints.LowerTorso and joints.UpperTorso, "R15 Root and Waist motors are required")
	local self = setmetatable({
		joints = joints, output = {}, autoStep = not opts or opts.autoStep ~= false,
	}, Controller)
	self.destroying = rig.Destroying:Connect(function() self:Destroy() end)
	return self
end

function Controller:_drive()
	if self.autoStep and not self.connection then
		-- Animator evaluates before PreSimulation; the motor batch is applied after it.
		if run.PreSimulation then
			self.connection = run.PreSimulation:Connect(function(dt) self:Step(dt) end)
		else
			self.connection = run.Stepped:Connect(function(_, dt) self:Step(dt) end)
		end
	end
end

local function accepts(layer, part, motor)
	return not layer.mask or layer.mask[part] == true or layer.mask[motor.Name] == true
end

function Controller:_transition(target, duration, source)
	assert(not self.destroyed, "Controller is destroyed")
	self.fade = {source = source, snapshot = table.clone(self.output), duration = math.max(0, duration), time = 0}
	self.target = target
	self:_drive()
	self:Step(0)
end

function Controller:CrossFade(fromSeq, toSeq, duration, opts)
	opts = opts or {}
	local source = nil
	if not self.fade and self.target and self.target.sequence == fromSeq then
		source = self.target
	elseif not self.fade and not self.target and fromSeq then
		source = playback(fromSeq, {
			startTime = opts.fromTime, speed = opts.fromSpeed, looped = opts.fromLooped, mask = opts.fromMask or opts.mask,
		})
	end
	self:_transition(playback(toSeq, opts), duration or .2, source)
end

function Controller:BlendTo(targetSeq, fadeTime, opts)
	self:CrossFade(self.target and self.target.sequence, targetSeq, fadeTime, opts)
end

function Controller:Stop(fadeOut)
	if not self.destroyed and (self.target or self.fade) then
		self:_transition(nil, fadeOut or .2)
	end
end

function Controller:Step(dt)
	if self.destroyed or (not self.target and not self.fade) then return end
	assert(dt >= 0, "Step requires nonnegative dt")
	local fade = self.fade
	local target = advance(self.target, dt)
	local source = if fade and fade.source then advance(fade.source, dt) else nil
	local alpha = 1
	if fade then
		fade.time += dt
		if fade.duration > 0 then alpha = smooth(math.min(1, fade.time / fade.duration)) end
	end
	for part, motor in self.joints do
		local goal = if target[part] and accepts(self.target, part, motor) then target[part] else nil
		local old = nil
		if fade then
			if source then
				if accepts(fade.source, part, motor) then old = source[part] end
			else
				old = fade.snapshot[part]
			end
		end
		if goal or old or self.output[part] then
			local cf = if alpha == 1 then goal or identity else (old or identity):Lerp(goal or identity, alpha)
			motor.Transform = cf
			self.output[part] = if goal or (alpha < 1 and old) then cf else nil
		end
	end
	if alpha == 1 then self.fade = nil end
	if not self.fade and not self.target and self.connection then
		self.connection:Disconnect()
		self.connection = nil
	end
end

function Controller:Destroy()
	if self.destroyed then return end
	self:Stop(0)
	self.destroying:Disconnect()
	self.destroyed = true
	table.clear(self.joints)
end

return Blender
]==]
module.Parent = rs

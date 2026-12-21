-- Gridiron rig + animations install chunk 11/15: MatchActionAnimator part 4/5. Run chunks in order (edit mode).
local function at(path)
	local inst = game
	for name in string.gmatch(path, "[^%.]+") do
		inst = if inst == game then game:GetService(name) else inst:WaitForChild(name)
	end
	return inst
end
local parent = at("ReplicatedStorage")
local s = parent:FindFirstChild("MatchActionAnimator")
assert(s, "run the earlier chunks for MatchActionAnimator first")
assert(s:GetAttribute("InstallPart") == 3, "MatchActionAnimator: run part 3 before part 4")
s.Source = s.Source .. [==[
	elseif inst:IsA("ModuleScript") then
		if A.Config.RequireMatchActionModule then
			task.spawn(hookModule, inst)
		end
	elseif inst:IsA("Folder") or inst:IsA("Configuration") then
		for _, c in inst:GetChildren() do
			hook(c)
		end
		inst.ChildAdded:Connect(hook)
	else
		log("ignoring", inst:GetFullName(), inst.ClassName)
		return
	end
	log("hooked", inst:GetFullName())
end

local function discover()
	local names = {}
	for _, n in A.Config.MatchActionNames do
		names[n] = true
	end
	local roots: { Instance } = { ReplicatedStorage, workspace }
	if IS_SERVER then
		table.insert(roots, game:GetService("ServerStorage"))
		table.insert(roots, game:GetService("ServerScriptService"))
	end
	for _, root in roots do
		for _, d in root:GetDescendants() do
			if names[d.Name] then
				hook(d)
			end
		end
		root.DescendantAdded:Connect(function(d)
			if names[d.Name] then
				hook(d)
			end
		end)
	end
end

-- ===================================================================== locomotion
local AIRBORNE = {}
for _, n in { "Jumping", "Freefall", "Climbing", "Swimming", "Seated", "FallingDown", "Ragdoll", "PlatformStanding", "Physics", "Dead", "Flying" } do
	local ok, v = pcall(function()
		return (Enum.HumanoidStateType :: any)[n]
	end)
	if ok and v then
		AIRBORNE[v] = true
	end
end
local locomotion: { [Humanoid]: boolean } = setmetatable({}, { __mode = "k" }) :: any

local function patchAnimate(character: Model)
	local animate = character:WaitForChild("Animate", 5)
	local blank = animationFor("Blank")
	if not animate or not blank then
		return
	end
	for _, set in { "idle", "walk", "run" } do
		local config = animate:FindFirstChild(set)
		if config then
			for _, a in config:GetChildren() do
				if a:IsA("Animation") then
					a.AnimationId = blank.AnimationId
				end
			end
		end
	end
	log("patched default Animate idle/walk/run on", character.Name)
end

function A.StartLocomotion(character: Model): boolean
	local humanoid = character:FindFirstChildOfClass("Humanoid") or character:WaitForChild("Humanoid", 5)
	local root = character:FindFirstChild("HumanoidRootPart") or character:WaitForChild("HumanoidRootPart", 5)
	if not (humanoid and humanoid:IsA("Humanoid") and root and root:IsA("BasePart")) or humanoid.RigType ~= Enum.HumanoidRigType.R15 then
		return false
	end
	local hum = humanoid :: Humanoid
	if locomotion[hum] or not A.GetFolder() then
		return false
	end
	local animator = getAnimator(hum)
	if not animator then
		return false
	end
	locomotion[hum] = true
	if A.Config.PatchDefaultAnimate then
		task.spawn(patchAnimate, character)
	end
	local tracks: { [string]: AnimationTrack } = {}
	for _, name in A.Locomotion do
		local anim, ks = animationFor(name)
		if anim and ks then
			local ok, track = pcall(function()
				return (animator :: Animator):LoadAnimation(anim)
			end)
			if ok and track then
				local okP, priority = pcall(function()
					return (Enum.AnimationPriority :: any)[ks:GetAttribute("PriorityName")]
				end)
				track.Priority = if okP and priority then priority else Enum.AnimationPriority.Movement
				track.Looped = true
				track:Play(0.25, 0.0001, 1)
				tracks[name] = track
			end
		end
	end
	local weights, speeds = {}, {}
	local cfg = A.Config
	local conn: RBXScriptConnection
	conn = RunService.Heartbeat:Connect(function()
		if not character.Parent or hum.Health <= 0 or hum.Parent ~= character then
			conn:Disconnect()
			for _, t in tracks do
				t:Stop(0.3)
			end
			locomotion[hum] = nil
			return
		end
		local v = (root :: BasePart).AssemblyLinearVelocity
		local speed = Vector3.new(v.X, 0, v.Z).Magnitude
		local target = { Idle = 0, Run = 0, Sprint = 0 }
		if not AIRBORNE[hum:GetState()] then
			local move = math.clamp((speed - 0.5) / 2, 0, 1)
			local sprint = math.clamp((speed - cfg.SprintStartSpeed) / math.max(cfg.SprintFullSpeed - cfg.SprintStartSpeed, 0.1), 0, 1)
			target.Idle = 1 - move
			target.Run = move * (1 - sprint)
			target.Sprint = move * sprint
		end
		local rate = { Idle = 1, Run = math.clamp(speed / cfg.RunReferenceSpeed, 0.6, 1.6), Sprint = math.clamp(speed / cfg.SprintReferenceSpeed, 0.7, 1.5) }
		for name, t in tracks do
			local w = math.max(target[name], 0.0001)
			if weights[name] == nil or math.abs(w - weights[name]) > 0.04 or (w <= 0.0001 and weights[name] > 0.0001) then
				t:AdjustWeight(w, 0.18)
				weights[name] = w
			end
			if speeds[name] == nil or math.abs(rate[name] - speeds[name]) > 0.03 then
				t:AdjustSpeed(rate[name])
				speeds[name] = rate[name]
			end
		end
	end)
	log("locomotion on", character.Name)
	return true
end

-- ===================================================================== Studio tools
function A.Validate(rig: Model): (boolean, { string })
	local parentOf = {}
	for _, m in rig:GetDescendants() do
		if m:IsA("Motor6D") and m.Part0 and m.Part1 then
			parentOf[m.Part1.Name] = m.Part0.Name
		end
	end
	local issues = {}
	local f = A.GetFolder()
	for _, ks in (if f then f:GetChildren() else {}) do
		if ks:IsA("KeyframeSequence") then
			for _, kf in ks:GetChildren() do
				for _, pose in kf:GetDescendants() do
					if pose:IsA("Pose") and pose.Parent and pose.Parent:IsA("Pose") then
						if parentOf[pose.Name] ~= pose.Parent.Name then
							table.insert(issues, ks.Name .. ": " .. pose.Parent.Name .. " > " .. pose.Name .. " has no matching Motor6D")
						end
					end
				end
			end
		end
	end
	return #issues == 0, issues
end

function A.PreviewAll(target: any?)
	task.spawn(function()
		local t = target or (if IS_SERVER then nil else Players.LocalPlayer.Character)
		local all = table.clone(A.Locomotion)
		table.move(A.Order, 1, #A.Order, #all + 1, all)
		for _, name in all do
			local ok, res = A.Play(t, name, { force = true })
			print("[MatchActionAnimator] preview", name, ok and "" or res)
			local ks = seqByNorm[norm(name)]
			local length = if ks then (tonumber(ks:GetAttribute("Length")) or 1) * (tonumber(ks:GetAttribute("Loops")) or 1) else 1
			task.wait(length + 0.7)
		end
	end)
end

local HARNESS_KEYS = { Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three, Enum.KeyCode.Four, Enum.KeyCode.Five,
]==]
s:SetAttribute("InstallPart", 4)

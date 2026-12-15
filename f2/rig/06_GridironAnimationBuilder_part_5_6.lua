-- Gridiron rig + animations install chunk 6/15: GridironAnimationBuilder part 5/6. Run chunks in order (edit mode).
local function at(path)
	local inst = game
	for name in string.gmatch(path, "[^%.]+") do
		inst = if inst == game then game:GetService(name) else inst:WaitForChild(name)
	end
	return inst
end
local parent = at("ReplicatedStorage")
local s = parent:FindFirstChild("GridironAnimationBuilder")
assert(s, "run the earlier chunks for GridironAnimationBuilder first")
assert(s:GetAttribute("InstallPart") == 4, "GridironAnimationBuilder: run part 4 before part 5")
s.Source = s.Source .. [==[
Builder.RETARGET_MIN_DEG_FALLBACK = 35 -- vs straight-down limbs when no reference rig can be made

local function rotOnly(cf: CFrame): CFrame
	return cf - cf.Position
end

local function rigJoints(rig: Instance)
	local root = rig:FindFirstChild("HumanoidRootPart")
	if not (root and root:IsA("BasePart")) then
		return nil
	end
	local inv = root.CFrame:Inverse()
	local motors, pos = {}, {}
	for _, m in rig:GetDescendants() do
		if m:IsA("Motor6D") and m.Part0 and m.Part1 then
			motors[m.Part1.Name] = m
			pos[m.Part1.Name] = (inv * m.Part0.CFrame * m.C0).Position
		end
	end
	return root, inv, motors, pos
end

local function limbDirections(rig: Instance): { [string]: Vector3 }
	local dirs = {}
	local _, _, _, pos = rigJoints(rig)
	if pos then
		for name, child in LIMB_CHILD do
			if pos[name] and pos[child] and (pos[child] - pos[name]).Magnitude > 1e-3 then
				dirs[name] = (pos[child] - pos[name]).Unit
			end
		end
	end
	return dirs
end

local refDirs: { [string]: Vector3 }? = nil
function Builder.ReferenceDirections(): ({ [string]: Vector3 }?, string)
	if refDirs then
		return refDirs, "reference R15 rig"
	end
	local ok, rig = pcall(function()
		local Players = game:GetService("Players") :: any
		local desc = Instance.new("HumanoidDescription")
		if Players.CreateHumanoidModelFromDescriptionAsync then
			return Players:CreateHumanoidModelFromDescriptionAsync(desc, Enum.HumanoidRigType.R15)
		end
		return Players:CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R15)
	end)
	if ok and typeof(rig) == "Instance" then
		local dirs = limbDirections(rig)
		rig:Destroy()
		if next(dirs) then
			refDirs = dirs
			return dirs, "reference R15 rig"
		end
	end
	return nil, "straight-down fallback"
end

-- Per joint {A, B} so the rig's Transform is A:Inverse() * T * B, plus a report of rest corrections.
function Builder.RigFrames(rig: Instance?)
	local frames, report = {}, {}
	if not rig then
		return frames, report
	end
	local root, inv, motors = rigJoints(rig)
	if not root then
		return frames, report
	end
	local dirs = limbDirections(rig)
	local ref, refSource = Builder.ReferenceDirections()
	local threshold = math.rad(if ref then Builder.RETARGET_MIN_DEG else Builder.RETARGET_MIN_DEG_FALLBACK)
	local delta: { [string]: CFrame } = {}
	for name, d in dirs do
		local r = if ref and ref[name] then ref[name] else Vector3.new(0, -1, 0)
		local angle = math.acos(math.clamp(r:Dot(d), -1, 1))
		if angle > threshold then
			local axis = r:Cross(d)
			axis = if axis.Magnitude > 1e-6 then axis.Unit else Vector3.new(1, 0, 0)
			delta[name] = CFrame.fromAxisAngle(axis, angle)
			table.insert(report, string.format("%s rest pose %.0f deg off (%s): corrected", name, math.deg(angle), refSource))
		end
	end
	for leaf, parent in INHERIT do
		delta[leaf] = delta[leaf] or delta[parent]
	end
	local C: { [string]: CFrame } = { [root.Name] = CFrame.identity }
	for name, m in motors do
		local part = m.Part1 :: BasePart
		C[name] = (delta[name] or CFrame.identity):Inverse() * rotOnly(inv * part.CFrame)
	end
	for name, m in motors do
		local c0, c1 = C[(m.Part0 :: BasePart).Name], C[name]
		if c0 and c1 then
			frames[name] = { rotOnly(c0 * rotOnly(m.C0)), rotOnly(c1 * rotOnly(m.C1)) }
		end
	end
	return frames, report
end

function Builder.Signature(frames): string
	local parts = {}
	for name, f in frames do
		for _, cf in f do
			local _, _, _, a, b, c, d, e, g, h, i, j = cf:GetComponents()
			for _, v in { a, b, c, d, e, g, h, i, j } do
				local r = math.round(v * 1000) / 1000
				table.insert(parts, tostring(if r == 0 then 0 else r))
			end
		end
		parts[#parts] ..= ":" .. name
	end
	table.sort(parts)
	local identity = true
	for _, f in frames do
		for _, cf in f do
			if cf.LookVector:Dot(Vector3.new(0, 0, -1)) < 0.99999 or cf.UpVector:Dot(Vector3.new(0, 1, 0)) < 0.99999 then
				identity = false
			end
		end
	end
	if identity then
		return "identity"
	end
	return table.concat(parts, ",")
end

-- ===================================================================== building
local function priorityOf(name: string?)
	return enumOr(Enum.AnimationPriority, name or "Action", Enum.AnimationPriority.Action)
end

local function buildSequence(d, frames): KeyframeSequence
	local ks = Instance.new("KeyframeSequence")
	ks.Name = d.name
	ks.Loop = d.loop == true
	ks.Priority = priorityOf(d.p)
	local animated = {}
	for _, key in (d.only or ORDER) do
		animated[key] = true
	end
	local length = 0
	for _, kf in d.kf do
		local keyframe = Instance.new("Keyframe")
		keyframe.Name = string.format("%s_%03d", d.name, math.round(kf.t * 1000))
		keyframe.Time = kf.t
		length = math.max(length, kf.t)
		local style, direction = easing(kf.e)
		local root = Instance.new("Pose")
		root.Name = "HumanoidRootPart"
		root.Weight = 1
		root.Parent = keyframe
		local poses = {}
		for _, key in ORDER do
			local joint = JOINTS[key]
			local isAnimated = animated[key] == true
			-- Ancestors of animated joints are kept as weight-0 placeholders so overlays stay partial.
			local needed = isAnimated
			if not needed then
				for other in animated do
					local p = JOINTS[other][2]
					while p do
						if p == key then
							needed = true
							break
						end
						p = JOINTS[p][2]
					end
					if needed then
						break
					end
				end
			end
			if needed then
				local pose = Instance.new("Pose")
				pose.Name = joint[1]
				local cf = if isAnimated then toCFrame(kf.p[key], key == "R") else CFrame.identity
				local f = frames and frames[joint[1]]
				pose.CFrame = if f then f[1]:Inverse() * cf * f[2] else cf
				pose.Weight = if isAnimated then 1 else 0
				pose.EasingStyle = style
				pose.EasingDirection = direction
				pose.Parent = if joint[2] then poses[joint[2]] else root
				poses[key] = pose
			end
		end
		for _, markerName in kf.m or {} do
			local marker = Instance.new("KeyframeMarker")
			marker.Name = markerName
			marker.Value = d.name
			keyframe:AddMarker(marker)
		end
		keyframe.Parent = ks
	end
	ks:SetAttribute("GridironVersion", Builder.VERSION)
	ks:SetAttribute("Group", d.g or d.name)
	ks:SetAttribute("Length", length)
	ks:SetAttribute("FadeIn", d.fadeIn or 0.1)
	ks:SetAttribute("FadeOut", d.fadeOut or 0.2)
]==]
s:SetAttribute("InstallPart", 5)

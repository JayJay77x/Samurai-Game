-- Gridiron animations install chunk 4/12: GridironAnimationBuilder part 4/5. Run chunks in order (edit mode).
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
assert(s:GetAttribute("InstallPart") == 3, "GridironAnimationBuilder: run part 3 before part 4")
s.Source = s.Source .. [==[
	K(0, "o", { R = { -15, 0, 0, 0, -0.75, 0 }, W = { -15 }, N = { 20 }, LS = { -65, 0, -5 }, LE = { 20 }, RS = { -65, 0, 5 }, RE = { 20 },
		LH = { 95 }, LK = { -110 }, LA = { 30 }, RH = { 95 }, RK = { -110 }, RA = { 30 } }),
	K(0.18, "l", { R = { 35, 0, 0, 0, 1.8, 0 }, W = { 10 }, N = { 25 }, LS = { 165, 0, -5 }, LE = { 5 }, RS = { 165, 0, 5 }, RE = { 5 },
		LH = { -30 }, LK = { -5 }, LA = { -30 }, RH = { -30 }, RK = { -5 }, RA = { -30 } }, { "FlipLaunch" }),
	K(0.33, "l", { R = { 100, 0, 0, 0, 3.4, 0 }, W = { 0 }, N = { -10 }, LS = { 100, 0, -10 }, LE = { 60 }, RS = { 100, 0, 10 }, RE = { 60 },
		LH = { 80 }, LK = { -90 }, LA = { 20 }, RH = { 80 }, RK = { -90 }, RA = { 20 } }),
	K(0.48, "l", { R = { 180, 0, 0, 0, 4.2, 0 }, W = { -10 }, N = { -20 }, LS = { 60, 0, -10 }, LE = { 60 }, RS = { 60, 0, 10 }, RE = { 60 },
		LH = { 105 }, LK = { -115 }, LA = { 20 }, RH = { 105 }, RK = { -115 }, RA = { 20 } }, { "ApexClearance" }),
	K(0.63, "l", { R = { 250, 0, 0, 0, 3.2, 0 }, W = { -5 }, N = { -10 }, LS = { 40, 0, -40 }, LE = { 40 }, RS = { 40, 0, 40 }, RE = { 40 },
		LH = { 70 }, LK = { -70 }, LA = { 10 }, RH = { 70 }, RK = { -70 }, RA = { 10 } }),
	K(0.78, "b", { R = { 320, 0, 0, 0, 1.6, 0 }, W = { 0 }, N = { 15 }, LS = { 10, 0, -85 }, LE = { 10 }, RS = { 10, 0, 85 }, RE = { 10 },
		LH = { 30 }, LK = { -30 }, LA = { 0 }, RH = { 30 }, RK = { -30 }, RA = { 0 } }),
	K(0.94, "o", { R = { -10, 0, 0, 0, -0.4, 0 }, W = { 10 }, N = { 15 }, LS = { 20, 0, -110 }, LE = { 15 }, RS = { 20, 0, 110 }, RE = { 15 },
		LH = { 45, 0, -8 }, LK = { -75 }, LA = { 30 }, RH = { 45, 0, 8 }, RK = { -75 }, RA = { 30 } }, { "LandImpact" }),
	K(1.15, "l", { R = { 0, 0, 0, 0, -0.15, 0 }, W = { 12 }, N = { 18 }, LS = { 0, 0, -120 }, LE = { 10 }, RS = { 0, 0, 120 }, RE = { 10 },
		LH = { 15, 0, -8 }, LK = { -25 }, LA = { 10 }, RH = { 15, 0, 8 }, RK = { -25 }, RA = { 10 } }, { "CancelWindow" }),
} })

-- 6C Breakaway Peace Sign (Tyreek Hill): upper-body overlay, legs keep sprinting underneath.
def("PeaceSign", { g = "Taunt", p = "Action2", fadeIn = 0.12, fadeOut = 0.2, cd = 2, lock = 0, overlay = true,
	only = { "W", "N", "LS", "LE", "LW" }, kf = {
	K(0, "o", { W = { 0, 22, 0 }, N = { 0, 65, 0 }, LS = { -10, 0, -10 }, LE = { 40 }, LW = { 0 } }),
	K(0.16, "io", { W = { 0, 25, 0 }, N = { 5, 65, 0 }, LS = { -35, 0, -45 }, LE = { 35 }, LW = { 20 } }),
	K(0.55, "io", { W = { 0, 24, 0 }, N = { 5, 60, 0 }, LS = { -35, 0, -48 }, LE = { 35 }, LW = { 20 } }),
	K(0.70, "l", { W = { 0 }, N = { 0 }, LS = { -25, 0, -8 }, LE = { 70 }, LW = { 0 } }, { "CancelWindow" }),
} })

-- ===================================================================== building
local function priorityOf(name: string?)
	return enumOr(Enum.AnimationPriority, name or "Action", Enum.AnimationPriority.Action)
end

local function buildSequence(d): KeyframeSequence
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
				pose.CFrame = if isAnimated then toCFrame(kf.p[key], key == "R") else CFrame.identity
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
	ks:SetAttribute("Cooldown", d.cd or 1)
	ks:SetAttribute("Lock", d.lock or 0.75)
	ks:SetAttribute("Loops", d.loops or 1)
	ks:SetAttribute("Overlay", d.overlay == true)
	ks:SetAttribute("PriorityName", d.p or "Action")
	return ks
end
Builder.BuildSequence = buildSequence

local registered = {}
function Builder.Register(ks: KeyframeSequence): string?
	if registered[ks] then
		return registered[ks]
	end
	local ok, id = pcall(function()
		return KeyframeSequenceProvider:RegisterKeyframeSequence(ks)
	end)
	if ok and type(id) == "string" and id ~= "" then
		registered[ks] = id
		return id
	end
	warn("[GridironAnimationBuilder] RegisterKeyframeSequence failed for", ks.Name, id)
	return nil
end

function Builder.GetAnimationId(ks: KeyframeSequence): string?
	local asset = ks:GetAttribute("AssetId")
	if asset ~= nil and asset ~= "" and asset ~= 0 then
		local n = tonumber(asset)
		return if n then "rbxassetid://" .. tostring(n) else tostring(asset)
	end
	return Builder.Register(ks)
end

function Builder.Build(parent: Instance?): Folder
	parent = parent or ReplicatedStorage
	local folder = (parent :: Instance):FindFirstChild(Builder.FOLDER_NAME)
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = Builder.FOLDER_NAME
		folder.Parent = parent
	end
	for _, d in DEFS do
		local old = folder:FindFirstChild(d.name)
		local assetId = if old then old:GetAttribute("AssetId") else nil
		local ks = buildSequence(d)
		ks:SetAttribute("AssetId", assetId or "")
		if old then
]==]
s:SetAttribute("InstallPart", 4)

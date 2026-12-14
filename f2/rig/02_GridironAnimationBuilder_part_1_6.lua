-- Gridiron rig + animations install chunk 2/15: GridironAnimationBuilder part 1/6. Run chunks in order (edit mode).
local function at(path)
	local inst = game
	for name in string.gmatch(path, "[^%.]+") do
		inst = if inst == game then game:GetService(name) else inst:WaitForChild(name)
	end
	return inst
end
local parent = at("ReplicatedStorage")
local s = parent:FindFirstChild("GridironAnimationBuilder")
if s and not s:IsA("ModuleScript") then s:Destroy(); s = nil end
if not s then s = Instance.new("ModuleScript"); s.Name = "GridironAnimationBuilder"; s.Parent = parent end
s.Source = ""
s:SetAttribute("InstallPart", 0)
assert(s:GetAttribute("InstallPart") == 0, "GridironAnimationBuilder: run part 0 before part 1")
s.Source = s.Source .. [==[
--[[
	GridironAnimationBuilder  (ModuleScript -> ReplicatedStorage.GridironAnimationBuilder)

	Procedurally builds R15 KeyframeSequences for Gridiron's signature football moves
	(spec: gridiron_nfl_signature_moves_r15.md) into ReplicatedStorage.GridironAnimations
	and registers them with KeyframeSequenceProvider so they play in Studio with no asset IDs.

	Run modes:
	  * Paste into the Command Bar / run_code: builds immediately.
	  * As a ModuleScript: require(...).Ensure(parent?, rig?) / .Build() / .GetAnimationId(ks).

	Retargeting: pass the game's character rig (StarterPlayer.StarterCharacter) to Ensure/Build.
	Each pose is re-expressed in that rig's Motor6D joint frames, and limbs whose rest pose differs
	from the R15 reference (A-pose / T-pose arms) are rotated back so poses land as authored.
	Sequences are only rebuilt when the rig signature changes.

	Published overrides: set the "AssetId" attribute on any KeyframeSequence (e.g. "rbxassetid://123"
	or 123). Rebuilds preserve it. Published IDs are required in live servers.

	Pose angles are degrees in Motor6D.Transform space (YXZ order). R15 rig attachments are
	axis-aligned, so: +X pitch = limb swings forward (torso/root: leans BACK), knees bend with -X,
	elbows with +X, +Y = turn left, +Z = right limb abducts / left limb adducts / torso leans left.
	Root entries are {pitch, yaw, roll, x, y, z}. A pose's easing applies to the segment that
	starts at its keyframe.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local KeyframeSequenceProvider = game:GetService("KeyframeSequenceProvider")

local Builder = {}
Builder.VERSION = 2
Builder.FOLDER_NAME = "GridironAnimations"
Builder.VERTICAL_SCALE = 1 -- scales the visual root lift of hurdles/catches/flips (1 = spec heights)
-- Roblox's legacy Cubic/Bounce/Elastic pose easings run In/Out reversed vs TweenService.
Builder.LEGACY_DIRECTION_INVERTED = true

local function enumOr(enumType: any, name: string, fallback: any): any
	local ok, value = pcall(function()
		return enumType[name]
	end)
	if ok and value ~= nil then
		return value
	end
	return fallback
end

-- key = { Pose/Part1 name, parent key, Motor6D name }
local JOINTS = {
	R = { "LowerTorso", nil, "Root" },
	W = { "UpperTorso", "R", "Waist" },
	N = { "Head", "W", "Neck" },
	LS = { "LeftUpperArm", "W", "LeftShoulder" },
	LE = { "LeftLowerArm", "LS", "LeftElbow" },
	LW = { "LeftHand", "LE", "LeftWrist" },
	RS = { "RightUpperArm", "W", "RightShoulder" },
	RE = { "RightLowerArm", "RS", "RightElbow" },
	RW = { "RightHand", "RE", "RightWrist" },
	LH = { "LeftUpperLeg", "R", "LeftHip" },
	LK = { "LeftLowerLeg", "LH", "LeftKnee" },
	LA = { "LeftFoot", "LK", "LeftAnkle" },
	RH = { "RightUpperLeg", "R", "RightHip" },
	RK = { "RightLowerLeg", "RH", "RightKnee" },
	RA = { "RightFoot", "RK", "RightAnkle" },
}
local ORDER = { "R", "W", "N", "LS", "LE", "LW", "RS", "RE", "RW", "LH", "LK", "LA", "RH", "RK", "RA" }
local MIRROR = { LS = "RS", LE = "RE", LW = "RW", RS = "LS", RE = "LE", RW = "LW", LH = "RH", LK = "RK", LA = "RA", RH = "LH", RK = "LK", RA = "LA" }
Builder.JOINTS = JOINTS
Builder.ORDER = ORDER

local PES = Enum.PoseEasingStyle
local CUBIC = enumOr(PES, "CubicV2", PES.Cubic)
local EASE = {
	l = { PES.Linear, "In" },
	c = { PES.Constant, "In" },
	i = { CUBIC, "In" },
	o = { CUBIC, "Out" },
	io = { CUBIC, "InOut" },
	b = { PES.Bounce, "Out" },
	e = { PES.Elastic, "Out" },
}

local function easing(code: string?)
	local e = EASE[code or "io"] or EASE.io
	local style, dir = e[1], e[2]
	local legacy = style == PES.Cubic or style == PES.Bounce or style == PES.Elastic
	if legacy and Builder.LEGACY_DIRECTION_INVERTED then
		if dir == "In" then
			dir = "Out"
		elseif dir == "Out" then
			dir = "In"
		end
	end
	return style, (Enum.PoseEasingDirection :: any)[dir]
end

local rad = math.rad
local function toCFrame(v: { number }?, isRoot: boolean): CFrame
	local a = v or {}
	local cf = CFrame.fromEulerAnglesYXZ(rad(a[1] or 0), rad(a[2] or 0), rad(a[3] or 0))
	if isRoot then
		local y = a[5] or 0
		if y > 0 then
			y *= Builder.VERTICAL_SCALE
		end
		cf = CFrame.new(a[4] or 0, y, a[6] or 0) * cf
	end
	return cf
end

-- ===================================================================== move data
local DEFS = {}
Builder.DEFS = DEFS
local function K(t: number, e: string, p: { [string]: { number } }, m: { string }?)
	return { t = t, e = e, p = p, m = m }
end
local function merge(base, over)
	local t = table.clone(base)
	for k, v in over do
		t[k] = v
	end
	return t
end
local function def(name: string, d)
	d.name = name
	table.insert(DEFS, d)
	return d
end
local function mirrorFrames(frames)
	local out = {}
	for i, kf in frames do
		local p = {}
		for key, v in kf.p do
			local m = table.clone(v)
			m[1], m[2], m[3] = v[1] or 0, -(v[2] or 0), -(v[3] or 0)
			if v[4] then
				m[4] = -v[4]
			end
			p[MIRROR[key] or key] = m
		end
		out[i] = { t = kf.t, e = kf.e, m = kf.m, p = p }
	end
	return out
end

-- Shared poses: ball tucked high and tight in the right arm, mid-stride run exit.
local BALL_S, BALL_E = { 15, 0, 8 }, { 120 }
local RUN = {
	R = { -12, 0, 0, 0, -0.1, 0 }, W = { -6 }, N = { 10 },
	LS = { -35, 0, -8 }, LE = { 75 }, RS = { 12, 0, 8 }, RE = { 115 },
	LH = { 50 }, LK = { -60 }, LA = { 10 }, RH = { -8 }, RK = { -45 }, RA = { -10 },
}
local CROUCH = {
	R = { -20, 0, 0, 0, -0.7, 0 }, W = { -15 }, N = { 20 },
	LS = { 10, 0, -20 }, LE = { 60 }, RS = BALL_S, RE = BALL_E,
	LH = { 90 }, LK = { -110 }, LA = { 30 }, RH = { 60 }, RK = { -100 }, RA = { 40 },
}

-- 1A No-Look Reverse Hurdle (Saquon Barkley)
def("ReverseHurdle", { g = "Hurdle", p = "Action4", fadeIn = 0.08, fadeOut = 0.2, cd = 1.4, lock = 0.8, kf = {
	K(0, "o", RUN),
	K(0.08, "o", { R = { -15, 100, 0, 0, -0.45, 0 }, W = { -8 }, N = { 0, -20, 0 }, LS = { -20, 0, -15 }, LE = { 50 }, RS = { 20, 0, 8 }, RE = BALL_E,
		LH = { 50 }, LK = { -40 }, LA = { 10 }, RH = { -5 }, RK = { -60 }, RA = { -5 } }),
	K(0.17, "o", { R = { -25, 175, 0, 0, -0.65, 0 }, W = { -10 }, N = { 10 }, LS = { -50, 0, -10 }, LE = { 40 }, RS = { 20, 0, 8 }, RE = BALL_E,
		LH = { 70 }, LK = { -80 }, LA = { 30 }, RH = { 60 }, RK = { -75 }, RA = { 35 } }, { "TakeoffImpulse", "IFrameStart" }),
]==]
s:SetAttribute("InstallPart", 1)

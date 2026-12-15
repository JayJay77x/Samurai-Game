-- Gridiron rig + animations install chunk 5/15: GridironAnimationBuilder part 4/6. Run chunks in order (edit mode).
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
-- 6B End-Zone Backflip (Tyreek Hill). Root pitch steps stay < 180 deg so the flip keeps rotating back.
def("Backflip", { g = "Celebration", p = "Action4", fadeIn = 0.12, fadeOut = 0.3, cd = 3, lock = 0.9, kf = {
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

-- 7 Locomotion (Idle / Run / Sprint): seamless loops whose second half mirrors the first.
local function cycle(name: string, prio: string, period: number, contact, passing)
	local m = mirrorFrames({ K(0, "io", contact), K(0, "io", passing) })
	return def(name, { g = "Locomotion", p = prio, fadeIn = 0.2, fadeOut = 0.2, cd = 0, lock = 0, loops = 3, loop = true, locomotion = true, kf = {
		K(0, "io", contact), K(period / 4, "io", passing), K(period / 2, "io", m[1].p), K(period * 3 / 4, "io", m[2].p), K(period, "io", contact),
	} })
end
-- Run (jog, right foot contact): pelvis turns toward the lead leg, shoulders counter-rotate, arms pump.
cycle("Run", "Movement", 0.66, {
	R = { -10, 8, 0, 0, -0.12, 0 }, W = { -6, -14, 0 }, N = { 8, 6, 0 }, LS = { 50, 0, -6 }, LE = { 85 }, LW = { -10 }, RS = { -45, 0, 6 }, RE = { 60 },
	RH = { 50 }, RK = { -25 }, RA = { 5 }, LH = { -20 }, LK = { -35 }, LA = { -20 },
}, {
	R = { -12, 0, 0, 0, 0.08, 0 }, W = { -6 }, N = { 8 }, LS = { 0, 0, -6 }, LE = { 90 }, RS = { 5, 0, 6 }, RE = { 80 },
	RH = { -5 }, RK = { -30 }, RA = { -5 }, LH = { 35 }, LK = { -115 }, LA = { -15 },
})
-- Sprint: deeper forward lean, high knee drive, heel recovery to the hip, big arm swing.
cycle("Sprint", "Movement", 0.5, {
	R = { -18, 10, 0, 0, -0.15, 0 }, W = { -10, -16, 0 }, N = { 18, 6, 0 }, LS = { 70, 0, -8 }, LE = { 95 }, LW = { -15 }, RS = { -60, 0, 8 }, RE = { 70 },
	RH = { 70 }, RK = { -35 }, RA = { 10 }, LH = { -25 }, LK = { -45 }, LA = { -25 },
}, {
	R = { -20, 0, 0, 0, 0.15, 0 }, W = { -10 }, N = { 18 }, LS = { 5, 0, -8 }, LE = { 100 }, RS = { 0, 0, 8 }, RE = { 95 },
	RH = { -10 }, RK = { -40 }, RA = { -10 }, LH = { 55 }, LK = { -130 }, LA = { -20 },
})
-- Idle: athletic ready stance with breathing and a slow head scan.
local IDLE = { R = { -4, 0, 0, 0, -0.08, 0 }, W = { -3 }, N = { 5 }, LS = { 4, 0, -5 }, LE = { 18 }, RS = { 4, 0, 5 }, RE = { 18 },
	LH = { 12, 0, -3 }, LK = { -18 }, LA = { 6 }, RH = { 12, 0, 3 }, RK = { -18 }, RA = { 6 } }
local INHALE = merge(IDLE, { R = { -4, 0, 0, 0, -0.12, 0 }, W = { -1 }, LS = { 2, 0, -7 }, LE = { 22 }, RS = { 2, 0, 7 }, RE = { 22 },
	LH = { 15, 0, -3 }, LK = { -24 }, LA = { 9 }, RH = { 15, 0, 3 }, RK = { -24 }, RA = { 9 } })
def("Idle", { g = "Locomotion", p = "Idle", fadeIn = 0.25, fadeOut = 0.25, cd = 0, lock = 0, loops = 2, loop = true, locomotion = true, kf = {
	K(0, "io", IDLE), K(0.6, "io", merge(IDLE, { N = { 4, 8, 0 } })), K(1.2, "io", INHALE), K(1.8, "io", merge(IDLE, { N = { 4, -8, 0 } })), K(2.4, "io", IDLE),
} })
-- Blank: no joint poses. Swapped into the default Animate script's idle/walk/run so it never fights the locomotion layer.
def("Blank", { g = "Locomotion", p = "Core", cd = 0, lock = 0, loop = true, locomotion = true, only = {}, kf = { K(0, "l", {}), K(1, "l", {}) } })

-- ===================================================================== retargeting
local LIMB_CHILD = { LeftUpperArm = "LeftLowerArm", LeftLowerArm = "LeftHand", RightUpperArm = "RightLowerArm", RightLowerArm = "RightHand",
	LeftUpperLeg = "LeftLowerLeg", LeftLowerLeg = "LeftFoot", RightUpperLeg = "RightLowerLeg", RightLowerLeg = "RightFoot" }
local INHERIT = { LeftHand = "LeftLowerArm", RightHand = "RightLowerArm", LeftFoot = "LeftLowerLeg", RightFoot = "RightLowerLeg" }
Builder.RETARGET_MIN_DEG = 20 -- vs the engine's reference R15 rig
]==]
s:SetAttribute("InstallPart", 4)

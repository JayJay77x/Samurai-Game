-- Gridiron rig + animations install chunk 4/15: GridironAnimationBuilder part 3/6. Run chunks in order (edit mode).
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
assert(s:GetAttribute("InstallPart") == 2, "GridironAnimationBuilder: run part 2 before part 3")
s.Source = s.Source .. [==[
	K(0.24, "l", { R = { -15, 225, 0, 0, -0.25, 0 }, W = { -5, 10, 0 }, N = { 0, 20, 0 }, LS = { 60, -50, 0 }, LE = { 110 }, RS = BALL_S, RE = { 125 },
		LH = { 45, 0, -10 }, LK = { -90 }, LA = { 10 }, RH = { 30 }, RK = { -50 }, RA = { 15 } }),
	K(0.38, "o", { R = { -18, 350, 0, 0.8, -0.4, 0 }, W = { -8, -10, 0 }, N = { 0, -10, 0 }, LS = { -30, 0, -30 }, LE = { 70 }, RS = BALL_S, RE = BALL_E,
		LH = { 45, 0, -25 }, LK = { -70 }, LA = { 25 }, RH = { -5 }, RK = { -50 }, RA = { -10 } }, { "EvasionEnd", "SpeedBurst" }),
	K(0.55, "l", { R = { -22, 360, 0, 0, -0.15, 0 }, W = { -8 }, N = { 22 }, LS = { -35, 0, -8 }, LE = { 75 }, RS = BALL_S, RE = BALL_E,
		LH = { 65 }, LK = { -70 }, LA = { 10 }, RH = { 0 }, RK = { -45 }, RA = { -10 } }, { "CancelWindow" }),
} })

-- 4A Launching Stiff Arm (Derrick Henry): ball in the right arm, left arm locks out.
def("StiffArm", { g = "StiffArm", p = "Action3", fadeIn = 0.06, fadeOut = 0.18, cd = 1.0, lock = 0.7, kf = {
	K(0, "o", { R = { -15, 0, 0, 0, -0.2, 0 }, W = { -5, -20, 0 }, N = { 15, 10, 0 }, LS = { 20, 0, -10 }, LE = { 95 }, RS = BALL_S, RE = BALL_E,
		LH = { 45 }, LK = { -60 }, LA = { 10 }, RH = { 0 }, RK = { -50 }, RA = { -10 } }),
	K(0.12, "l", { R = { -18, 0, 0, 0, -0.15, 0 }, W = { -8, 32, 0 }, N = { 15, -15, 0 }, LS = { 88, -15, 0 }, LE = { 0 }, LW = { 50 }, RS = BALL_S, RE = BALL_E,
		LH = { 65 }, LK = { -80 }, LA = { 15 }, RH = { -15 }, RK = { -30 }, RA = { -30 } }, { "StiffArmHitStart" }),
	K(0.32, "io", { R = { -20, 0, 0, 0, -0.2, 0 }, W = { -10, 30, 0 }, N = { 15, -15, 0 }, LS = { 85, -15, 0 }, LE = { 0 }, LW = { 50 }, RS = BALL_S, RE = BALL_E,
		LH = { 5 }, LK = { -40 }, LA = { -10 }, RH = { 60 }, RK = { -75 }, RA = { 15 } }, { "StiffArmHitEnd" }),
	K(0.48, "io", { R = { -15, 0, 0, 0, -0.1, 0 }, W = { -6 }, N = { 10 }, LS = { -20, 0, -8 }, LE = { 75 }, RS = BALL_S, RE = BALL_E,
		LH = { 55 }, LK = { -65 }, LA = { 10 }, RH = { -10 }, RK = { -45 }, RA = { -10 } }),
	K(0.60, "l", RUN, { "CancelWindow" }),
} })

-- 4B "Beast Quake" Drive-Through Stiff Arm (Marshawn Lynch)
def("BeastQuake", { g = "StiffArm", p = "Action3", fadeIn = 0.06, fadeOut = 0.18, cd = 1.0, lock = 0.7, kf = {
	K(0, "o", { R = { -25, 0, 0, 0, -0.5, 0 }, W = { -8 }, N = { 28 }, LS = { 30, 0, -15 }, LE = { 90 }, RS = BALL_S, RE = { 125 },
		LH = { 60 }, LK = { -80 }, LA = { 20 }, RH = { 10 }, RK = { -60 }, RA = { -10 } }),
	K(0.15, "io", { R = { -28, 0, 0, 0, -0.45, 0 }, W = { -10, 15, 0 }, N = { 30, -10, 0 }, LS = { 68, -10, 0 }, LE = { 8 }, LW = { 40 }, RS = BALL_S, RE = { 125 },
		LH = { 5 }, LK = { -45 }, LA = { -10 }, RH = { 85 }, RK = { -90 }, RA = { 20 } }, { "StiffArmHitStart" }),
	K(0.28, "io", { R = { -28, 0, 0, 0, -0.48, 0 }, W = { -12, 10, 0 }, N = { 30, -10, 0 }, LS = { 55, -10, 0 }, LE = { 15 }, LW = { 40 }, RS = BALL_S, RE = { 125 },
		LH = { 80 }, LK = { -90 }, LA = { 20 }, RH = { 10 }, RK = { -45 }, RA = { -10 } }),
	K(0.42, "io", { R = { -22, 0, 0, 0, -0.35, 0 }, W = { -8, -10, 12 }, N = { 25, 0, -8 }, LS = { -10, 0, -30 }, LE = { 60 }, RS = BALL_S, RE = BALL_E,
		LH = { 10 }, LK = { -50 }, LA = { -10 }, RH = { 75 }, RK = { -85 }, RA = { 20 } }, { "StiffArmHitEnd" }),
	K(0.65, "l", RUN, { "CancelWindow" }),
} })

-- 5A Ankle-Breaker Double Cut (Lamar Jackson): sells left, plants left foot, cuts right. Left = mirror.
local JUKE_RIGHT = {
	K(0, "o", { R = { -12, 0, 0, 0, -0.1, 0 }, W = { -6, 20, 18 }, N = { 0, 15, 0 }, LS = { 15, 0, -25 }, LE = { 60 }, RS = BALL_S, RE = BALL_E,
		LH = { 27 }, LK = { -35 }, LA = { 0 }, RH = { 20 }, RK = { -55 }, RA = { 15 } }),
	K(0.14, "o", { R = { -15, 0, -15, -0.3, -0.5, 0 }, W = { -8, 0, -5 }, N = { 0, -25, 0 }, LS = { 30, 0, -40 }, LE = { 50 }, RS = BALL_S, RE = BALL_E,
		LH = { 20, 0, -40 }, LK = { -65 }, LA = { 15, 0, 20 }, RH = { 50, 0, 5 }, RK = { -90 }, RA = { 15 } }, { "AnkleBreakerCheck" }),
	K(0.26, "io", { R = { -26, -20, -28, 0.9, -0.35, 0 }, W = { -5, -5, 0 }, N = { 10, 0, 20 }, LS = { 50, 0, -55 }, LE = { 40 }, RS = BALL_S, RE = BALL_E,
		LH = { -15, 0, -35 }, LK = { -25 }, LA = { -30 }, RH = { 65, 0, -10 }, RK = { -90 }, RA = { 15 } }, { "EvasionStart", "SpeedBurst" }),
	K(0.40, "io", { R = { -16, 0, -8, 0.5, -0.2, 0 }, W = { -6 }, N = { 12, 0, 6 }, LS = { -25, 0, -12 }, LE = { 70 }, RS = BALL_S, RE = BALL_E,
		LH = { 50, 0, -10 }, LK = { -80 }, LA = { 10 }, RH = { 35 }, RK = { -55 }, RA = { 15 } }, { "EvasionEnd" }),
	K(0.50, "l", RUN, { "CancelWindow" }),
}
def("JukeRight", { g = "Juke", p = "Action3", fadeIn = 0.05, fadeOut = 0.15, cd = 0.8, lock = 0.7, kf = JUKE_RIGHT })
def("JukeLeft", { g = "Juke", p = "Action3", fadeIn = 0.05, fadeOut = 0.15, cd = 0.8, lock = 0.7, kf = mirrorFrames(JUKE_RIGHT) })

-- 6A The Griddy (Justin Jefferson): forward heel taps, swinging arms, then goggles. Loops twice.
local G_TAP = { R = { -6, 10, 0, 0, 0.2, 0 }, W = { -8, -6, 0 }, N = { 5 }, LH = { 55 }, LK = { -20 }, LA = { 35 }, RH = { -5 }, RK = { -15 }, RA = { -15 } }
local G_MID = { R = { -6, 0, 0, 0, -0.2, 0 }, W = { -10 }, N = { 5 }, LH = { 20 }, LK = { -40 }, LA = { 10 }, RH = { 20 }, RK = { -40 }, RA = { 10 },
	LS = { 0, 0, -8 }, LE = { 70 }, RS = { 0, 0, 8 }, RE = { 70 } }
local G_TAP_R = mirrorFrames({ K(0, "io", G_TAP) })[1].p
local ARMS_BACK = { LS = { -45, 0, -10 }, LE = { 40 }, RS = { -45, 0, 10 }, RE = { 40 } }
local ARMS_FWD = { LS = { 50, 0, -10 }, LE = { 60 }, RS = { 50, 0, 10 }, RE = { 60 } }
local GOGGLES = { LS = { 75, 30, 0 }, LE = { 125 }, RS = { 75, -30, 0 }, RE = { 125 } }
local G_L = merge(G_TAP, ARMS_BACK)
def("Griddy", { g = "Celebration", p = "Action2", fadeIn = 0.15, fadeOut = 0.3, cd = 3, lock = 0.5, loops = 2, loop = true, kf = {
	K(0, "io", G_L),
	K(0.125, "io", G_MID),
	K(0.25, "io", merge(G_TAP_R, ARMS_FWD)),
	K(0.375, "io", G_MID),
	K(0.5, "io", merge(merge(G_TAP, ARMS_BACK), { W = { -14, -6, 0 } })),
	K(0.65, "io", merge(G_MID, GOGGLES)),
	K(0.8, "io", merge(merge(G_TAP_R, GOGGLES), { N = { 5, 0, 12 } })),
	K(0.925, "io", merge(G_MID, GOGGLES)),
	K(1.05, "io", merge(merge(G_TAP, GOGGLES), { N = { 5, 0, -12 } })),
	K(1.175, "io", merge(G_MID, GOGGLES)),
	K(1.3, "io", merge(merge(G_TAP_R, GOGGLES), { N = { 5, 0, 12 } })),
	K(1.45, "io", G_MID),
	K(1.6, "io", G_L),
} })

]==]
s:SetAttribute("InstallPart", 3)

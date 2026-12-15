-- Gridiron rig + animations install chunk 3/15: GridironAnimationBuilder part 2/6. Run chunks in order (edit mode).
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
assert(s:GetAttribute("InstallPart") == 1, "GridironAnimationBuilder: run part 1 before part 2")
s.Source = s.Source .. [==[
	K(0.34, "io", { R = { 20, 180, 0, 0, 3.4, 0 }, W = { 5 }, N = { 10, 55, 0 }, LS = { 60, 0, -35 }, LE = { 60 }, RS = { 20, 0, 10 }, RE = { 125 },
		LH = { 95, 0, -5 }, LK = { -105 }, LA = { 20 }, RH = { 95, 0, 5 }, RK = { -105 }, RA = { 20 } }, { "ApexClearance" }),
	K(0.46, "io", { R = { -5, 110, 0, 0, 2.5, 0 }, W = { -5 }, N = { 5, 30, 0 }, LS = { 40, 0, -55 }, LE = { 30 }, RS = { 20, 0, 10 }, RE = { 125 },
		LH = { 60 }, LK = { -70 }, LA = { 15 }, RH = { 55 }, RK = { -60 }, RA = { 15 } }),
	K(0.57, "b", { R = { -10, 35, 0, 0, 1.2, 0 }, W = { -10 }, N = { 5, 10, 0 }, LS = { 20, 0, -60 }, LE = { 20 }, RS = BALL_S, RE = BALL_E,
		LH = { 25 }, LK = { -20 }, RH = { 20 }, RK = { -20 }, RA = { 5 } }, { "IFrameEnd" }),
	K(0.72, "o", { R = { -20, 0, 0, 0, -0.35, 0 }, W = { -20 }, N = { 20 }, LS = { -25, 0, -30 }, LE = { 50 }, RS = BALL_S, RE = { 115 },
		LH = { 10 }, LK = { -60 }, LA = { -10 }, RH = { 45 }, RK = { -70 }, RA = { 30 } }, { "LandImpact" }),
	K(0.88, "l", RUN, { "CancelWindow" }),
} })

-- 1B Forward Power Hurdle (Josh Allen)
def("PowerHurdle", { g = "Hurdle", p = "Action3", fadeIn = 0.08, fadeOut = 0.2, cd = 1.2, lock = 0.8, kf = {
	K(0, "o", { R = { -20, 0, 0, 0, -0.35, 0 }, W = { -10 }, N = { 20 }, LS = { -30, 0, -8 }, LE = { 70 }, RS = BALL_S, RE = { 115 },
		LH = { 40 }, LK = { -50 }, LA = { 15 }, RH = { -5 }, RK = { -60 }, RA = { -15 } }),
	K(0.12, "o", { R = { -22, 0, 0, 0, 0.6, 0 }, W = { -12 }, N = { 22 }, LS = { 60, 0, -10 }, LE = { 40 }, RS = BALL_S, RE = { 115 },
		LH = { -8 }, LK = { -10 }, LA = { -25 }, RH = { 107 }, RK = { -70 }, RA = { 20 } }, { "TakeoffImpulse", "IFrameStart" }),
	K(0.34, "io", { R = { -28, 0, 0, 0, 3.2, 0 }, W = { -10 }, N = { 30 }, LS = { 75, 0, -10 }, LE = { 20 }, RS = BALL_S, RE = BALL_E,
		LH = { 60, 0, -40 }, LK = { -95 }, LA = { 10 }, RH = { 95 }, RK = { -25 }, RA = { 15 } }, { "ApexClearance" }),
	K(0.45, "b", { R = { -18, 0, 0, 0, 1.6, 0 }, W = { -10 }, N = { 20 }, LS = { 40, 0, -12 }, LE = { 40 }, RS = BALL_S, RE = BALL_E,
		LH = { 70, 0, -20 }, LK = { -100 }, RH = { 55 }, RK = { -15 }, RA = { 10 } }),
	K(0.56, "o", { R = { -15, 0, 0, 0, -0.3, 0 }, W = { -12 }, N = { 18 }, LS = { -20, 0, -10 }, LE = { 70 }, RS = BALL_S, RE = BALL_E,
		LH = { 80, 0, -5 }, LK = { -95 }, RH = { 35 }, RK = { -50 }, RA = { 20 } }, { "IFrameEnd", "LandImpact" }),
	K(0.75, "l", RUN, { "CancelWindow" }),
} })

-- 2A Falling Back-Arch One-Handed Grab (Odell Beckham Jr.)
def("OneHandCatch", { g = "Catch", p = "Action4", fadeIn = 0.1, fadeOut = 0.3, cd = 1.5, lock = 0.85, kf = {
	K(0, "o", { R = { 5, -15, 0, 0, 1.6, 0 }, W = { 8, -25, 0 }, N = { 35 }, LS = { 20, 0, -25 }, LE = { 40 }, RS = { 110, 0, 15 }, RE = { 20 },
		LH = { 60 }, LK = { -80 }, LA = { 10 }, RH = { -15 }, RK = { -40 }, RA = { -20 } }),
	K(0.22, "io", { R = { 15, -15, 0, 0, 2.4, 0 }, W = { 25, -20, -12 }, N = { 40 }, LS = { -30, 0, -20 }, LE = { 10 }, RS = { 155, 0, 15 }, RE = { 0 }, RW = { -25 },
		LH = { 25 }, LK = { -40 }, LA = { -10 }, RH = { -20 }, RK = { -60 }, RA = { -20 } }),
	K(0.35, "o", { R = { 15, -15, 0, 0, 2.5, 0 }, W = { 25, -20, -12 }, N = { 38 }, LS = { -30, 0, -20 }, LE = { 10 }, RS = { 150, 0, 15 }, RE = { 8 }, RW = { -15 },
		LH = { 25 }, LK = { -40 }, LA = { -10 }, RH = { -20 }, RK = { -60 }, RA = { -20 } }, { "CatchSnap" }),
	K(0.58, "i", { R = { 75, -10, 0, 0, 0.6, 0 }, W = { 10 }, N = { -20 }, LS = { 50, -25, 0 }, LE = { 100 }, RS = { 40, 0, 10 }, RE = { 95 },
		LH = { 40 }, LK = { -60 }, LA = { 10 }, RH = { 30 }, RK = { -70 }, RA = { 10 } }),
	K(0.78, "o", { R = { 85, -5, 0, 0, -1.8, 0 }, W = { 5 }, N = { -30 }, LS = { 50, -25, 0 }, LE = { 105 }, RS = { 35, 0, 10 }, RE = { 110 },
		LH = { 60 }, LK = { -30 }, LA = { 10 }, RH = { 80 }, RK = { -40 }, RA = { 10 } }, { "LandImpact" }),
	K(0.92, "io", { R = { 30, 0, 0, 0, -1.2, 0 }, W = { -20 }, N = { -10 }, LS = { 20, 0, -30 }, LE = { 70 }, RS = BALL_S, RE = BALL_E,
		LH = { 110 }, LK = { -130 }, LA = { 20 }, RH = { 100 }, RK = { -125 }, RA = { 20 } }),
	K(1.05, "l", CROUCH, { "CancelWindow" }),
} })

-- 2B Contested High-Point Snag (Justin Jefferson)
def("HighPointSnag", { g = "Catch", p = "Action4", fadeIn = 0.08, fadeOut = 0.3, cd = 1.5, lock = 0.85, kf = {
	K(0, "o", { R = { -15, 0, 0, 0, -0.5, 0 }, W = { -10 }, N = { 25 }, LS = { -40 }, LE = { 30 }, RS = { -40 }, RE = { 30 },
		LH = { 65 }, LK = { -90 }, LA = { 30 }, RH = { 65 }, RK = { -90 }, RA = { 30 } }),
	K(0.24, "io", { R = { 0, 0, 0, 0, 3.0, 0 }, W = { 5 }, N = { 35 }, LS = { 65, 40, 0 }, LE = { 20 }, RS = { 168, 0, 5 }, RE = { 0 }, RW = { -15 },
		LH = { 10 }, LK = { -30 }, LA = { -30 }, RH = { -5 }, RK = { -50 }, RA = { -30 } }),
	K(0.36, "o", { R = { 0, 30, 0, 0, 2.6, 0 }, W = { -5, 45, 0 }, N = { 0, 20, 0 }, LS = { 40, -20, 0 }, LE = { 90 }, RS = { 40, 0, 10 }, RE = { 110 },
		LH = { 40 }, LK = { -70 }, LA = { 10 }, RH = { 20 }, RK = { -80 }, RA = { 10 } }, { "CatchSnap" }),
	K(0.52, "b", { R = { 35, 30, 0, 0, 1.0, 0 }, W = { 0, 25, 0 }, N = { -15 }, LS = { 60, -20, 0 }, LE = { 90 }, RS = { 70, 0, 10 }, RE = { 100 },
		LH = { 60 }, LK = { -50 }, LA = { 10 }, RH = { 55 }, RK = { -60 }, RA = { 10 } }),
	K(0.68, "io", { R = { 65, 20, 0, 0, -1.5, 0 }, W = { 5, 10, 0 }, N = { -30 }, LS = { 60, -20, 0 }, LE = { 90 }, RS = { 110, 0, 10 }, RE = { 60 },
		LH = { 70 }, LK = { -60 }, LA = { 10 }, RH = { 50 }, RK = { -80 }, RA = { 10 } }, { "LandImpact" }),
	K(0.95, "l", CROUCH, { "CancelWindow" }),
} })

-- 3A 360 Houdini Spin (Lamar Jackson). Yaw steps stay < 180 deg so interpolation keeps spinning left.
def("SpinMove", { g = "Spin", p = "Action3", fadeIn = 0.06, fadeOut = 0.18, cd = 1.0, lock = 0.75, kf = {
	K(0, "o", { R = { -15, 0, 0, 0, -0.35, 0 }, W = { -8 }, N = { 0, -25, 0 }, LS = { 20, 0, -25 }, LE = { 60 }, RS = BALL_S, RE = BALL_E,
		LH = { 0 }, LK = { -50 }, LA = { -10 }, RH = { 40 }, RK = { -60 }, RA = { 20 } }),
	K(0.10, "l", { R = { -12, 115, 0, 0, -0.3, 0 }, W = { -6, 15, 0 }, N = { 0, 25, 0 }, LS = { 75, -60, 0 }, LE = { 100 }, RS = BALL_S, RE = { 125 },
		LH = { 45, 0, -20 }, LK = { -80 }, LA = { 10 }, RH = { 35 }, RK = { -55 }, RA = { 15 } }, { "EvasionStart" }),
]==]
s:SetAttribute("InstallPart", 2)

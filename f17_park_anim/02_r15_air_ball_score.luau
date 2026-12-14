-- Studio command bar, edit mode. Installs airborne, passing and TD keyframes.
local rs = game:GetService("ReplicatedStorage")
local source = [==[
local function K(t, p, ...)
	return { t = t, e = "l", p = p, m = { ... } }
end
local tuck, grip = { 19, 0, 10 }, { 113 }
local jog = { R = { -9 }, W = { -6 }, N = { 12 }, LS = { -22, 0, -12 }, LE = { 68 },
	RS = tuck, RE = grip, LH = { 34 }, LK = { -46 }, RH = { -12 }, RK = { -34 } }

return {
	ReverseHurdle = {
		K(0, jog),
		K(0.1, { R = { -15, 39, 5, 0, -0.28 }, W = { -9, 23 }, N = { 12, 30 }, LS = { -15, 0, -25 }, LE = { 57 },
			RS = tuck, RE = grip, LH = { 38, 25 }, LK = { -54 }, LA = { 15 }, RH = { 20, 28 }, RK = { -49 } }),
		K(0.19, { R = { -10, 122, 5, 0, -0.31 }, W = { -8, 22 }, N = { 13, 38 }, LS = { -18, 0, -23 }, LE = { 57 },
			RS = tuck, RE = grip, LH = { 59, 17 }, LK = { -74 }, LA = { 25 }, RH = { 31, 23 }, RK = { -64 } }, "TakeoffImpulse", "IFrameStart"),
		K(0.28, { R = { 7, 174, 3, 0, 0.9 }, W = { 9, -4 }, N = { 10, 52 }, LS = { 64, 0, -31 }, LE = { 56 },
			RS = tuck, RE = grip, LH = { 92, 0, -9 }, LK = { -100 }, RH = { 76, 0, 11 }, RK = { -94 } }),
		K(0.39, { R = { 16, 185, 2, 0, 1.58 }, W = { 11, -6 }, N = { 6, 57 }, LS = { 66, 0, -42 }, LE = { 64 },
			RS = tuck, RE = grip, LH = { 105, 0, -10 }, LK = { -98 }, LA = { 15 }, RH = { 95, 0, 10 }, RK = { -108 }, RA = { 14 } }, "ApexClearance"),
		K(0.5, { R = { 8, 145, 5, 0, 1.23 }, W = { 3, -13 }, N = { 9, -35 }, LS = { 35, 0, -40 }, LE = { 43 },
			RS = tuck, RE = grip, LH = { 53 }, LK = { -63 }, RH = { 65 }, RK = { -67 } }),
		K(0.62, { R = { -8, 65, 3, 0, 0.39 }, W = { -7, -11 }, N = { 12, -32 }, LS = { 28, 0, -35 }, LE = { 35 },
			RS = tuck, RE = grip, LH = { 17 }, LK = { -31 }, RH = { 29 }, RK = { -42 } }, "IFrameEnd"),
		K(0.73, { R = { -15, 6, 3, 0, -0.32 }, W = { -12 }, N = { 16 }, LS = { -12, 0, -19 }, LE = { 65 },
			RS = tuck, RE = grip, LH = { 26 }, LK = { -53 }, LA = { 15 }, RH = { 46 }, RK = { -63 }, RA = { 18 } }, "LandImpact"),
		K(0.9, jog, "CancelWindow"),
	},
	OneHandCatch = {
		K(0, { R = { -8, -9, 4, 0, -0.22 }, W = { 4, -10 }, N = { 26, 7 }, LS = { 12, 0, -20 }, LE = { 58 },
			RS = { 43, 0, 21 }, RE = { 66 }, LH = { 34 }, LK = { -64 }, RH = { 29 }, RK = { -60 } }),
		K(0.13, { R = { 4, -10, 4, 0, 0.52 }, W = { 10, -13 }, N = { 27, 7 }, LS = { 23, 0, -27 }, LE = { 36 },
			RS = { 118, 0, 21 }, RE = { 32 }, LH = { 40 }, LK = { -57 }, RH = { -7 }, RK = { -36 } }),
		K(0.27, { R = { 12, -14, 7, 0.1, 1.23 }, W = { 16, -12, -7 }, N = { 28, 10 }, LS = { -10, 0, -28 }, LE = { 25 },
			RS = { 157, -5, 17 }, RE = { 11 }, RW = { -17, 12 }, LH = { 27 }, LK = { -43 }, RH = { -16 }, RK = { -43 } }, "CatchSnap"),
		K(0.43, { R = { 7, -9, 6, 0.12, 0.94 }, W = { 7, 8, -5 }, N = { 12, -8 },
			LS = { 48, -13, -10 }, LE = { 85 }, RS = { 85, 0, 17 }, RE = { 74 }, RW = { -12 },
			LH = { 32 }, LK = { -58 }, RH = { 5 }, RK = { -37 } }),
		K(0.58, { R = { -13, -4, 3, 0, -0.29 }, W = { -10 }, N = { 16 }, LS = { 30, -12, -7 }, LE = { 90 },
			RS = tuck, RE = grip, LH = { 53 }, LK = { -75 }, LA = { 19 }, RH = { 31 }, RK = { -60 }, RA = { 12 } }, "LandImpact"),
		K(0.79, jog, "CancelWindow"),
	},
	QBThrow = {
		K(0, { R = { -3, -10 }, W = { 0, -14 }, N = { 5, 23 }, LS = { 44, -18, -9 }, LE = { 89 },
			RS = { 44, 10, 23 }, RE = { 96 }, LH = { 15 }, LK = { -23 }, RH = { -10 }, RK = { -23 } }),
		K(0.19, { R = { 4, -25, -4, 0.11, -0.14 }, W = { 3, -24, -6 }, N = { 3, 43 },
			LS = { 78, -8, -19 }, LE = { 27 }, RS = { 32, 37, 74 }, RE = { 91 }, RW = { -21 },
			LH = { 29, 10 }, LK = { -29 }, LA = { 8 }, RH = { -14, -17 }, RK = { -32 } }),
		K(0.28, { R = { -4, 4, -5, 0.03, -0.12, -0.11 }, W = { -5, 10, -8 }, N = { 6, -11 },
			LS = { 52, 14, -10 }, LE = { 67 }, RS = { 109, 12, 42 }, RE = { 88 }, RW = { -18 },
			LH = { 35 }, LK = { -36 }, RH = { -12 }, RK = { -24 }, RA = { -13 } }),
		K(0.34, { R = { -10, 29, -3, -0.08, -0.1, -0.24 }, W = { -9, 23, 1 }, N = { 11, -40 },
			LS = { 27, 10, -10 }, LE = { 93 }, RS = { 129, -20, 16 }, RE = { 14 }, RW = { 17, -8 },
			LH = { 27 }, LK = { -37 }, LA = { 12 }, RH = { -11 }, RK = { -16 }, RA = { -20 } }, "ThrowRelease"),
		K(0.46, { R = { -17, 31, 5, -0.08, -0.1, -0.28 }, W = { -15, 27, 8 }, N = { 15, -42 },
			LS = { 12, 0, -9 }, LE = { 81 }, RS = { 63, -42, 1 }, RE = { 30 }, RW = { 34 },
			LH = { 25 }, LK = { -34 }, RH = { 11 }, RK = { -42 }, RA = { -17 } }),
		K(0.67, { R = { -4 }, W = { -3, 5 }, N = { 7 }, LS = { 12, 0, -10 }, LE = { 35 },
			RS = { 13, 0, 12 }, RE = { 40 }, LH = { 15 }, LK = { -24 }, RH = { 9 }, RK = { -23 } }, "CancelWindow"),
	},
	TDCelebration = {
		K(0, {}),
		K(0.17, { R = { -9, -8, 4, 0, -0.26 }, W = { -7, -9 }, N = { 9 }, LS = { -27, 0, -16 }, LE = { 51 },
			RS = { 24, 0, 11 }, RE = grip, LH = { 25 }, LK = { -44 }, RH = { 34 }, RK = { -49 } }),
		K(0.34, { R = { 5, 1, -5, 0, 0.69 }, W = { 8, 12 }, N = { 15 }, LS = { 94, 0, -32 }, LE = { 99 },
			RS = { 42, 0, 12 }, RE = grip, LH = { 36 }, LK = { -53 }, RH = { -12 }, RK = { -42 } }),
		K(0.49, { R = { 6, 12, -5, 0, 0.43 }, W = { 7, 14 }, N = { 16 }, LS = { 151, 0, -18 }, LE = { 24 },
			RS = { 36, 0, 11 }, RE = grip, LH = { 24 }, LK = { -37 }, RH = { 5 }, RK = { -32 } }),
		K(0.65, { R = { -9, 14, -5, 0, -0.19 }, W = { -7, 4 }, N = { 13 }, LS = { 126, 0, -20 }, LE = { 48 },
			RS = tuck, RE = grip, LH = { 25 }, LK = { -43 }, RH = { 29 }, RK = { -49 } }, "LandImpact"),
		K(0.86, { R = { 2, 11, -3 }, W = { 2, 9 }, N = { 8 }, LS = { 140, 0, -23 }, LE = { 30 },
			RS = tuck, RE = grip, LH = { 10 }, LK = { -14 }, RH = { 8 }, RK = { -15 } }),
		K(1.18, { LS = { 12, 0, -13 }, LE = { 33 }, RS = tuck, RE = grip }, "CancelWindow"),
	},
}
]==]
local mod = rs:FindFirstChild("GridironR15AirBallScore") or Instance.new("ModuleScript")
assert(mod:IsA("ModuleScript"), "GridironR15AirBallScore must be a ModuleScript")
mod.Name, mod.Source, mod.Parent = "GridironR15AirBallScore", source, rs
print("[Gridiron f17] R15 air, throw and TD frames installed")

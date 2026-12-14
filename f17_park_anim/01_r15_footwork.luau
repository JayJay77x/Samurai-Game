-- Studio command bar, edit mode. Installs R15 footwork frames for the Gridiron builder.
local rs = game:GetService("ReplicatedStorage")
local source = [==[
local function K(t, p, ...)
	return { t = t, e = "l", p = p, m = { ... } }
end
local tuck, grip = { 18, 0, 10 }, { 112 }
local stride = {
	R = { -9 }, W = { -7 }, N = { 12 }, LS = { -20, 0, -12 }, LE = { 62 },
	RS = tuck, RE = grip, LH = { 31 }, LK = { -39 }, LA = { 9 }, RH = { -13 }, RK = { -32 },
}

local right = {
	K(0, stride),
	K(0.09, { R = { -13, 9, 9, -0.12, -0.19 }, W = { -4, 14, 6 }, N = { 13, -10 },
		LS = { 27, 0, -18 }, LE = { 74 }, RS = tuck, RE = grip,
		LH = { 34, 6, -17 }, LK = { -52 }, LA = { 13, 0, 13 }, RH = { 10 }, RK = { -49 } }),
	K(0.18, { R = { -16, 8, 2, -0.23, -0.36 }, W = { -5, 7, -8 }, N = { 11, -19 },
		LS = { 22, 0, -30 }, LE = { 67 }, RS = tuck, RE = grip,
		LH = { 18, 7, -27 }, LK = { -46 }, LA = { 15, 0, 22 }, RH = { 42, -5, 7 }, RK = { -63 }, RA = { 9 } }, "AnkleBreakerCheck"),
	K(0.27, { R = { -17, -16, -15, 0.12, -0.29 }, W = { -7, -8, -7 }, N = { 14, -5, 10 },
		LS = { 37, 0, -30 }, LE = { 53 }, RS = tuck, RE = grip,
		LH = { -19, 4, -21 }, LK = { -22 }, LA = { -16 }, RH = { 53, -13, 16 }, RK = { -67 } }, "EvasionStart", "SpeedBurst"),
	K(0.39, { R = { -12, -15, -10, 0.39, -0.12 }, W = { -8, 5 }, N = { 14, 2, 5 },
		LS = { 17, 0, -18 }, LE = { 58 }, RS = tuck, RE = grip,
		LH = { 17 }, LK = { -60 }, RH = { 34, -7, 13 }, RK = { -42 }, RA = { 10 } }, "EvasionEnd"),
	K(0.53, stride, "CancelWindow"),
}
local function mirror(frames)
	local result = {}
	for i, frame in ipairs(frames) do
		local p = {}
		for joint, angles in pairs(frame.p) do
			local first = joint:sub(1, 1)
			local other = if #joint == 1 then joint else (if first == "L" then "R" else "L") .. joint:sub(2)
			p[other] = { angles[1], -(angles[2] or 0), -(angles[3] or 0), -(angles[4] or 0), angles[5], angles[6] }
		end
		result[i] = { t = frame.t, p = p, e = frame.e, m = frame.m }
	end
	return result
end

return {
	JukeRight = right,
	JukeLeft = mirror(right),
	SpinMove = {
		K(0, stride),
		K(0.09, { R = { -11, -14, 6, -0.12, -0.27 }, W = { -5, -12 }, N = { 11, 14 },
			LS = { 28, 0, -23 }, LE = { 81 }, RS = tuck, RE = grip, LH = { 31, -12 }, LK = { -53 }, RH = { 3 }, RK = { -44 } }),
		K(0.19, { R = { -12, 62, -7, -0.06, -0.25 }, W = { -8, 20 }, N = { 9, 24 },
			LS = { 65, 17, -14 }, LE = { 99 }, RS = tuck, RE = grip, LH = { 13, 27 }, LK = { -32 }, RH = { 47, 10 }, RK = { -74 } }, "EvasionStart"),
		K(0.28, { R = { -9, 154, -10, 0.1, -0.19 }, W = { -4, 12 }, N = { 7, 23 },
			LS = { 53, 15, -12 }, LE = { 106 }, RS = tuck, RE = grip, LH = { 38 }, LK = { -60 }, RH = { 17 }, RK = { -39 } }),
		K(0.38, { R = { -10, 257, -7, 0.19, -0.22 }, W = { -6, 8 }, N = { 8, 22 },
			LS = { 36, 11, -16 }, LE = { 83 }, RS = tuck, RE = grip, LH = { 19 }, LK = { -44 }, RH = { 38 }, RK = { -64 } }),
		K(0.49, { R = { -14, 342, -5, 0.16, -0.24 }, W = { -9, -6 }, N = { 14, 13 },
			LS = { -12, 0, -23 }, LE = { 68 }, RS = tuck, RE = grip, LH = { 49 }, LK = { -67 }, LA = { 17 }, RH = { -17 }, RK = { -34 } }, "EvasionEnd", "SpeedBurst"),
		K(0.64, stride, "CancelWindow"),
	},
	StiffArm = {
		K(0, stride),
		K(0.1, { R = { -13, -9, 6, 0, -0.12 }, W = { -9, -17, 3 }, N = { 15, 16 },
			LS = { 29, 0, -16 }, LE = { 101 }, RS = tuck, RE = grip, LH = { 44 }, LK = { -61 }, RH = { -10 }, RK = { -33 } }),
		K(0.21, { R = { -17, 8, 4, -0.12, -0.2 }, W = { -11, 20, 8 }, N = { 18, -9 },
			LS = { 87, -10, -19 }, LE = { 12 }, LW = { 32 }, RS = tuck, RE = grip,
			LH = { 24 }, LK = { -36 }, LA = { 12 }, RH = { 21 }, RK = { -52 } }, "StiffArmHitStart"),
		K(0.32, { R = { -16, 11, 1, -0.14, -0.15 }, W = { -9, 16, 5 }, N = { 15, -11 },
			LS = { 82, -12, -21 }, LE = { 19 }, LW = { 37 }, RS = tuck, RE = grip,
			LH = { -12 }, LK = { -28 }, RH = { 47 }, RK = { -60 } }, "StiffArmHitEnd"),
		K(0.45, { R = { -13, 2 }, W = { -6, 3 }, N = { 13 },
			LS = { 39, 0, -16 }, LE = { 65 }, RS = tuck, RE = grip, LH = { 14 }, LK = { -47 }, RH = { 25 }, RK = { -50 } }),
		K(0.61, stride, "CancelWindow"),
	},
}
]==]
local mod = rs:FindFirstChild("GridironR15Footwork") or Instance.new("ModuleScript")
assert(mod:IsA("ModuleScript"), "GridironR15Footwork must be a ModuleScript")
mod.Name, mod.Source, mod.Parent = "GridironR15Footwork", source, rs
print("[Gridiron f17] R15 footwork installed")

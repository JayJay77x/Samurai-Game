local run = game:GetService("RunService")
assert(run:IsStudio() and not run:IsRunning(), "Run in Studio edit mode.")
assert(game.PlaceId == 113912396823399, "Open Gridiron (113912396823399).")
local starter = game:GetService("StarterGui")
local root = starter:FindFirstChild("GridironUI")
assert(root and root:GetAttribute("InstallStep") == 3, "Run chunk 03 first, in order.")
local setup = assert(root:FindFirstChild("InstallHelpers"), "Missing InstallHelpers; restart at 01.")

local module = Instance.new("ModuleScript")
module.Name = "Stage"
module.Source = [==[
return function(H)
local C, color, make, place, box, frame = H.C, H.color, H.make, H.place, H.box, H.frame
local label, meta, button, stroke, center, plate = H.label, H.meta, H.button, H.stroke, H.center, H.plate

local function piece(model, name, shape, size, position, hex, zAngle)
	return make("Part", model, name, {
		Shape = shape, Anchored = true, CanCollide = false, CanTouch = false, CanQuery = false,
		Size = Vector3.new(table.unpack(size)), Color = color(hex), Material = Enum.Material.SmoothPlastic,
		CFrame = CFrame.new(table.unpack(position)) * CFrame.Angles(0, 0, math.rad(zAngle or 0)),
	})
end

local function athlete(stage, x, y, w, h, bare)
	local viewport = place(make("ViewportFrame", stage, "AthleteViewport", {
		BackgroundTransparency = 1, Ambient = color("B1CBD1"), LightColor = color("D7F7EE"),
		LightDirection = Vector3.new(-1, -1, -1),
	}), stage, x, y, w, h)
	local cam = make("Camera", viewport, "PreviewCamera", {
		CFrame = CFrame.lookAt(Vector3.new(4.4, 4.1, 15), Vector3.new(0, 3.45, 0)),
		FieldOfView = 30,
	})
	viewport.CurrentCamera = cam
	local world = make("WorldModel", viewport, "PreviewWorld")
	local model = make("Model", world, "GridironAthlete12")
	local ballShape, blockShape = Enum.PartType.Ball, Enum.PartType.Block
	piece(model, "Jersey", ballShape, {2.5, 2.65, 1.5}, {0, 4.43, 0}, "275F5C")
	piece(model, "Waist", ballShape, {1.85, 1, 1.28}, {0, 3.25, 0}, "253C48")
	for _, s in ipairs({-1, 1}) do
		local side = s == 1 and "Right" or "Left"
		piece(model, side .. "ShoulderPad", ballShape, {1.3, 1.12, 1.49}, {s * 1.03, 5.23, 0}, "549E8B", s * 28)
		piece(model, side .. "UpperArm", ballShape, {.59, 1.33, .63}, {s * 1.40, 4.56, 0}, "A56952", s * 19)
		piece(model, side .. "Forearm", ballShape, {.53, 1.20, .57}, {s * 1.59, 3.68, .10}, "B97D5D", s * 8)
		piece(model, side .. "Glove", ballShape, {.61, .61, .60}, {s * 1.66, 3.03, .14}, "5F8F92")
		piece(model, side .. "Thigh", ballShape, {.98, 1.64, 1.16}, {s * .53, 2.62, 0}, "435667", s * 4)
		piece(model, side .. "Shin", ballShape, {.69, 1.58, .81}, {s * .59, 1.40, .05}, "2B3B4F", s * 5)
		piece(model, side .. "KneePad", ballShape, {.74, .60, .39}, {s * .57, 1.81, .47}, "586A7A")
		piece(model, side .. "Cleat", ballShape, {.82, .40, 1.45}, {s * .65, .53, .28}, "6C9295")
	end
	piece(model, "Neck", ballShape, {.62, .73, .65}, {0, 5.66, 0}, "A56952")
	piece(model, bare and "Head" or "HelmetShell", ballShape, {1.38, 1.52, 1.39}, {0, 6.30, 0}, bare and "AD7D66" or "45817F")
	if bare then
		piece(model, "LowFade", ballShape, {1.39, .70, 1.39}, {0, 6.82, -.03}, "151E29")
		piece(model, "LeftBrow", blockShape, {.21, .038, .05}, {-.23, 6.43, .66}, "30272A")
		piece(model, "RightBrow", blockShape, {.21, .038, .05}, {.23, 6.43, .66}, "30272A")
	else
		piece(model, "HelmetStripe", ballShape, {.21, .25, 1.04}, {0, 7.00, .12}, "BAEBDC")
		piece(model, "Visor", ballShape, {1.07, .44, .51}, {0, 6.40, .61}, "263E58")
		for i = 1, 3 do
			piece(model, "FaceGuardBar" .. i, blockShape, {1.02 - (i - 1) * .15, .065, .067}, {0, 6.27 - i * .105, .80 - i * .035}, "A5CACB")
		end
		piece(model, "FaceGuardLeft", blockShape, {.065, .41, .07}, {-.38, 6.03, .72}, "A5CACB", 15)
		piece(model, "FaceGuardRight", blockShape, {.065, .41, .07}, {.38, 6.03, .72}, "A5CACB", -15)
	end
	for i, bar in ipairs({
		{-.17, 4.57, .08, .60}, {-.23, 4.82, .15, .095},
		{.19, 4.83, .27, .078}, {.31, 4.70, .075, .24}, {.19, 4.58, .27, .078},
		{.07, 4.43, .075, .24}, {.19, 4.31, .27, .078},
	}) do
		piece(model, "JerseyDigit" .. i, blockShape, {bar[3], bar[4], .028}, {bar[1], bar[2], .743}, "D7F2E5")
	end
	return viewport
end

local function stage(parent, x, y, w, h, mobile, hub, bare)
	local p = box(parent, "AthleteStage", x, y, w, h, "121C25", nil, 12)
	meta(p, "StageKicker", hub and "Roster Showcase / 01" or "Athlete Preview / 360°", 8, 13, w - 16, 25, nil, center)
	local pad = mobile and 16 or 25
	local brackets = frame(p, "StageBrackets", pad, 11, w - 2 * pad, h - 22)
	local bw, bh = w - 2 * pad, h - 22
	for _, bx in ipairs({0, bw - 21}) do
		for _, by in ipairs({0, bh - 1}) do
			frame(brackets, "BracketHorizontal", bx, by, 21, 1, "506B6A")
			frame(brackets, "BracketVertical", bx == 0 and 0 or bw - 1, by == 0 and 0 or bh - 13, 1, 13, "506B6A")
		end
	end
	local ring = frame(p, "SpotlightRing", w * .20, h * .77, w * .60, h * .058, nil, 99)
	stroke(ring, "375754")
	athlete(p, 8, 33, w - 16, h - (hub and 113 or 69), bare)
	if hub then
		plate(p, 14, h - 92, w - 28, 82, "Active Build / Slot 01", "ROUTE RUNNER", "WR · 6′0″ · 190 LB")
		button(p, "SwitchBuild", mobile and "↗" or "Switch Build ↗", w - (mobile and 64 or 158), h - 73, mobile and 48 or 138, 44, "open:MyPlayer")
	else
		button(p, "RotatePreview", "↔  Rotate / No. 12", w * .20, h - (mobile and 49 or 37), w * .60, mobile and 44 or 32, "rotate", false, C.sub)
	end
	return p
end

H.stage = stage
end
]==]
module.Parent = setup

root:SetAttribute("InstallStep", 4)
print("Gridiron UI 04: athlete preview complete.")

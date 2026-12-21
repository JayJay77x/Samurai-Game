local run = game:GetService("RunService")
assert(run:IsStudio() and not run:IsRunning(), "Run in Studio edit mode.")
assert(game.PlaceId == 113912396823399, "Open Gridiron (113912396823399).")
local starter = game:GetService("StarterGui")
local root = starter:FindFirstChild("GridironUI")
assert(root and root:GetAttribute("InstallStep") == 7, "Run chunk 07 first, in order.")
local setup = assert(root:FindFirstChild("InstallHelpers"), "Missing InstallHelpers; restart at 01.")

local H = {root = root}
require(assert(setup:FindFirstChild("Primitives"), "Missing Primitives; restart at 01."))(H)
require(assert(setup:FindFirstChild("Layout"), "Missing Layout; restart at 01."))(H)
require(assert(setup:FindFirstChild("Stage"), "Missing Stage; restart at 01."))(H)
require(assert(setup:FindFirstChild("Creator"), "Missing Creator; restart at 01."))(H)
local C, regular, bold, display, mono, color = H.C, H.regular, H.bold, H.display, H.mono, H.color
local make, place, dimensions, frame, box, label = H.make, H.place, H.dimensions, H.frame, H.box, H.label
local meta, button, corner, stroke, gradient, choice = H.meta, H.button, H.corner, H.stroke, H.gradient, H.choice
local tabs, meter, line, center, rightAlign, plate = H.tabs, H.meter, H.line, H.center, H.rightAlign, H.plate
local panel, note, statList, creators, creator = H.panel, H.note, H.statList, H.creators, H.creator

if root:FindFirstChild("Frame") then root["Frame"]:Destroy() end
if root:FindFirstChild("Finish") then root["Finish"]:Destroy() end

local function frameForm(left, right, w, rw, mobile)
	local fields = {
		{"Height", "6′0″", "Affects reach, speed and jumping.", {"5′8″", "6′5″"}, .44},
		{"Weight", "190 LB", "Trade acceleration for strength.", {"175 LB", "215 LB"}, .38},
		{"Body", "ATHLETIC", "Balanced speed and strength.", {"Lean", "Athletic", "Built", "Heavy"}},
		{"Arms", "NORMAL", "Baseline reach and handling.", {"Short", "Normal", "Long"}},
		{"Hand", "RIGHT", "Dominant hand for throwing and carrying.", {"Left", "Right"}},
	}
	local h = mobile and 127 or 109
	for i, entry in ipairs(fields) do
		local card = box(left, entry[1] .. "Control", 0, (i - 1) * (h + 10), w, h)
		local controlX = mobile and 13 or w * .48
		local cw = w - controlX - 13
		local titles = {Body = "Body type", Arms = "Arm length", Hand = "Handedness"}
		meta(card, "FieldName", titles[entry[1]] or entry[1], 13, 8, mobile and 108 or controlX - 22, 25, C.sub)
		label(card, "Value", entry[2], mobile and 118 or 13, mobile and 4 or 31, mobile and w - 131 or controlX - 20, 35, 25, nil, display):SetAttribute("BoundText", entry[1])
		label(card, "Help", entry[3], 13, mobile and 34 or 68, mobile and w - 26 or controlX - 19, 28, 16, C.sub, nil, nil, true)
		if entry[5] then
			button(card, "Decrease", "−", controlX, mobile and 65 or 30, 45, 44, "adjust:" .. entry[1] .. ":-1")
			button(card, "Increase", "+", w - 58, mobile and 65 or 30, 45, 44, "adjust:" .. entry[1] .. ":1")
			local track = meter(card, "Slider", controlX + 54, mobile and 82 or 49, cw - 108, 8, entry[5], C.gold)
			track:SetAttribute("BoundMeter", entry[1])
			meta(card, "Minimum", entry[4][1], controlX + 54, mobile and 92 or 64, (cw - 108) / 2, 23, C.sub)
			meta(card, "Maximum", entry[4][2], controlX + cw / 2, mobile and 92 or 64, (cw - 108) / 2, 23, C.sub, rightAlign)
		else
			tabs(card, "Segments", entry[4], ({Body = "Athletic", Arms = "Normal", Hand = "Right"})[entry[1]],
				controlX, mobile and 68 or 30, cw, 44, entry[1])
		end
	end
	local p = panel(right, 0, 0, rw, 531, "Route Runner / Frame", "YOUR FRAME", "6′0″ · 190 LB · ATHLETIC · NORMAL ARMS")
	p.Description:SetAttribute("BoundText", "FrameDetails")
	meta(p, "CapColumn", "Athletics                 Change     MAX", 18, 178, rw - 36, 24, C.sub)
	for i, data in ipairs({{"Speed", "+1", "92"}, {"Strength", "+1", "77"}, {"Jumping", "—", "84"}, {"Stamina", "—", "88"}, {"Field IQ", "—", "84"}}) do
		local row = frame(p, data[1], 18, 210 + (i - 1) * 42, rw - 36, 36, "1A2230", 8)
		label(row, "Attribute", data[1], 10, 0, rw - 175, 36, 17, nil, bold)
		label(row, "Delta", data[2], rw - 149, 0, 51, 36, 16, C.mint, mono, rightAlign)
		label(row, "Cap", data[3], rw - 91, 0, 42, 36, 16, C.gold, mono, rightAlign)
	end
	note(p, 427, "Frame tradeoff", "Height and mass change reach and leverage. The cap table shows the example WR setup.")
end

local function finishForm(left, right, w, rw)
	plate(left, 0, 0, w, 90, "Projected", "ROUTE RUNNER", "WR · SECONDARY RB")
	left.BuildPlate.Archetype:SetAttribute("BoundText", "StyleName")
	left.BuildPlate.BuildDetails:SetAttribute("BoundText", "RoleSummary")
	local rows = {
		{"Position", "Wide Receiver · WR", "RoleName"},
		{"Play Style", "Route Runner · Secondary RB", "StyleSummary"},
		{"Frame", "6′0″ · 190 LB · Athletic · Normal · Right", "FrameDetails"},
		{"Look", "Low Fade", "Hair"},
		{"Ratings", "1,100 points unspent", "Unspent"},
	}
	for i, entry in ipairs(rows) do
		local row = box(left, "Review" .. creators[i], 0, 103 + (i - 1) * 74, w, 65)
		meta(row, "Step", entry[1], 12, 6, w - 104, 21, C.sub)
		label(row, "Summary", entry[2], 12, 27, w - 104, 32, 18, C.white, bold, nil, true):SetAttribute("BoundText", entry[3])
		button(row, "Edit", "Edit ↗", w - 84, 10, 74, 44, "open:" .. creators[i])
	end
	local p = panel(right, 0, 0, rw, 442, "MyPlayer / Save destination", "BUILD SLOT 01", "Your build preview appears in MyPlayer once confirmed. Gear can be swapped later in the locker room.")
	meta(p, "ReviewKicker", "Build review", 18, 181, rw - 36, 28)
	for i, entry in ipairs({"Primary position and style set", "Frame and appearance selected", "Slot 01 · Preview only"}) do
		label(p, "Checklist" .. i, "✓   " .. entry, 18, 207 + (i - 1) * 34, rw - 36, 33, 17, C.mint, bold)
	end
	note(p, 338, "1,100 points unspent", "Go back to Ratings to allocate points, or continue and confirm creation.")
	p.Callout.NoteTitle:SetAttribute("BoundText", "Unspent")
end
creator(3, frameForm)
creator(6, finishForm)
root:SetAttribute("InstallStep", 8)
print("Gridiron UI 08: frame finish complete.")

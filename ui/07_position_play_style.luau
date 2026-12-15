local run = game:GetService("RunService")
assert(run:IsStudio() and not run:IsRunning(), "Run in Studio edit mode.")
assert(game.PlaceId == 113912396823399, "Open Gridiron (113912396823399).")
local starter = game:GetService("StarterGui")
local root = starter:FindFirstChild("GridironUI")
assert(root and root:GetAttribute("InstallStep") == 6, "Run chunk 06 first, in order.")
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

if root:FindFirstChild("Position") then root["Position"]:Destroy() end
if root:FindFirstChild("PlayStyle") then root["PlayStyle"]:Destroy() end

local roles = {
	{"QB", "Quarterback", "Lead the passing attack.", "234EAD", "101B3C"},
	{"WR", "Wide Receiver", "Create separation. Finish catches.", "16704E", "0D2620"},
	{"RB", "Running Back", "Find the crease and explode.", "87421C", "2B1A13"},
	{"CB", "Cornerback", "Challenge receivers at the break.", "852846", "2B1322"},
	{"S", "Safety", "Read the field and close deep.", "633E9A", "221630"},
	{"DL", "Defensive Line", "Collapse the pocket. Set the edge.", "756020", "2B2414"},
}
local categories = {{"Athletics", "C388FF", 85}, {"Passing", "71A8FF", 42}, {"Receiving", "49E2A1", 94}, {"Ball Carrier", "FFA063", 79}, {"Defense", "FF7797", 62}}
local styles = {
	{"Route Runner", "Create clean separation out of the break.", {"99 Short Routes", "99 Deep Routes", "95 Catching"}},
	{"Deep Threat", "Win vertically and track the ball over your shoulder.", {"98 Deep Tracking", "95 Catching", "95 Speed"}},
	{"Possession Receiver", "Control the middle and hold on in traffic.", {"99 Catching", "99 Traffic Catch", "97 Deep Tracking"}},
	{"Physical Receiver", "Win contested throws and run through contact.", {"99 Traffic Catch", "97 Spectacular Catch", "96 Catching"}},
}

local function positionForm(left, right, w, rw, mobile)
	local h, gap = mobile and 133 or 185, mobile and 8 or 13
	local tw = (w - gap) / 2
	for i, role in ipairs(roles) do
		local id, name, desc, a, b = table.unpack(role)
		local tile = box(left, id .. "RoleCard", (i - 1) % 2 * (tw + gap), math.floor((i - 1) / 2) * (h + gap), tw, h, a, b, 14)
		local route = frame(tile, "RouteDiagram", tw * .58, h * .18, tw * .40, h * .60)
		for j = 1, 4 do frame(route, "YardMark", 0, j * h * .10, tw * .40, 1, "528D8C").BackgroundTransparency = .35 end
		line(route, "Release", tw * .04, h * .49, tw * .15, h * .30, 2, "74A3A0")
		line(route, "Cross", tw * .15, h * .30, tw * .26, h * .30, 2, "74A3A0")
		line(route, "Break", tw * .26, h * .30, tw * .37, h * .13, 2, "74A3A0")
		label(tile, "Abbreviation", id, 13, 10, tw - 26, mobile and 52 or 67, 56, nil, display)
		label(tile, "Position", name, 13, mobile and 62 or 82, tw - 26, 31, 24, nil, bold)
		label(tile, "Purpose", desc, 13, mobile and 91 or 115, tw - 26, mobile and 33 or 40, 17, "E2EDF5", nil, nil, true)
		choice(button(tile, "SelectRole", "", 0, 0, tw, h, "choice", false), "Primary", id, id == "WR", tile)
	end
	local p = panel(right, 0, 0, rw, 444, "Selected role / WR", "WIDE RECEIVER", "Stretch coverage, find space and finish the catch. On defense, stay in phase and play the ball.")
	for _, key in ipairs({"Context", "Heading", "Description"}) do p[key]:SetAttribute("RoleInspector", key) end
	meta(p, "StrengthsKicker", "Example strengths", 18, 182, rw - 36, 23)
	statList(p, 214, {{"Route Running", "49E2A1", 96}, {"Catching", "49E2A1", 94}, {"Burst", "C388FF", 89}})
	note(p, 342, "Next / Play Style", "Choose whether to win with routes, speed, hands or physicality.")
end

local function styleForm(left, right, w, rw, mobile)
	local h = mobile and 110 or 108
	for i, item in ipairs(styles) do
		local card = box(left, "Style" .. i, 0, (i - 1) * (h + 10), w, h, i == 1 and "163F34" or nil)
		label(card, "StyleName", string.upper(item[1]), 13, 5, w - 60, 35, 25, nil, display)
		label(card, "Description", item[2], 13, 40, w - 26, 26, 17, C.sub, nil, nil, true)
		for n, cap in ipairs(item[3]) do
			local cw = math.min((w - 35) / 3, 156)
			local tag = frame(card, "Cap" .. n, 13 + (n - 1) * (cw + 4), 71, cw, 27, "131A25", 99)
			meta(tag, "CapLabel", cap, 4, 0, cw - 8, 27, C.gold, center)
		end
		choice(button(card, "SelectStyle", "", 0, 0, w, h, "choice", false), "Style", item[1], i == 1, card)
	end
	local at = 4 * (h + 10)
	meta(left, "SecondaryKicker", "Secondary Position / Optional", 2, at, w - 4, 24)
	tabs(left, "SecondaryPosition", {"None", "RB", "CB", "S", "DL"}, "RB", 0, at + 32, w, mobile and 44 or 41, "Secondary")
	local secondary = label(left, "SecondaryHelp", "RB boosts the Carrying cap in this build.", 2, at + 81, w - 4, 26, 16, C.sub)
	secondary:SetAttribute("BoundText", "SecondaryHelp")
	local p = panel(right, 0, 0, rw, 537, "Wide Receiver / Play Style", "ROUTE RUNNER", "Win early with sharp cuts and reliable separation.")
	p.Context:SetAttribute("BoundText", "StyleContext")
	p.Heading:SetAttribute("BoundText", "StyleName")
	p.Description:SetAttribute("BoundText", "StyleDescription")
	meta(p, "CapKicker", "Category cap preview", 18, 181, rw - 36, 23)
	statList(p, 214, categories)
	note(p, 430, "Tradeoff", "Lower passing and defensive caps than a primary specialist.")
end
creator(1, positionForm)
creator(2, styleForm)
root:SetAttribute("InstallStep", 7)
print("Gridiron UI 07: position play style complete.")

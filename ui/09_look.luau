local run = game:GetService("RunService")
assert(run:IsStudio() and not run:IsRunning(), "Run in Studio edit mode.")
assert(game.PlaceId == 113912396823399, "Open Gridiron (113912396823399).")
local starter = game:GetService("StarterGui")
local root = starter:FindFirstChild("GridironUI")
assert(root and root:GetAttribute("InstallStep") == 8, "Run chunk 08 first, in order.")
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

if root:FindFirstChild("Look") then root["Look"]:Destroy() end

local lookSets = {
	{"Skin", {"Umber", "Bronze", "Ochre", "Honey", "Tan", "Sand", "Beige", "Ivory"}},
	{"Hair", {"None", "Low Fade", "Twists", "Cloud Crop", "Side Sweep", "Center Part", "Buzz Cut", "Freeform"}},
	{"Facial Hair", {"Clean", "Stubble", "Goatee", "Mustache", "Short Beard", "Full Beard", "Chin Strap", "Van Dyke"}},
	{"Brows", {"Natural", "Straight", "Arched", "Rounded", "Thin", "Heavy", "Slit", "Soft"}},
}

local skinTones = {"624139", "885A48", "A36B4D", "AD7D66", "B98A65", "C69B78", "DCB18E", "EBC8AD"}

local function portrait(tile, w, h, set, variant)
	local skin = set == 1 and skinTones[variant] or skinTones[4]
	local art = frame(tile, "PortraitArt", (w - 80) / 2, (h - 80) / 2, 80, 80)
	frame(art, "Jersey", 12, 59, 56, 20, "397B73", 13)
	frame(art, "Neck", 30, 47, 21, 25, skin, 8)
	frame(art, "Face", 19, 10, 42, 54, skin, 19)
	local haircut = set == 2 and variant or 2
	if haircut > 1 then
		frame(art, "Hairline", 17 - haircut % 3, 6 + haircut % 3, 45, 13 + haircut % 4 * 3, "151E29", haircut % 2 == 0 and 10 or 5)
		if haircut == 3 or haircut == 4 or haircut == 8 then
			for i = 1, 5 do frame(art, "Curl" .. i, 14 + i * 7, 1 + i % 2 * 5, 12, 13, "151E29", 7) end
		end
	end
	for i = 1, 2 do
		line(art, "Brow" .. i, 15 + i * 14, 34, 23 + i * 14, 34 - (set == 4 and variant % 3 or 0), 2, "42313A")
		frame(art, "Eye" .. i, 17 + i * 14, 39, 5, 2, "392D32", 2)
	end
	if set == 3 and variant > 1 then
		frame(art, "FacialHair", 29 - variant % 3, 48 + variant % 2 * 3, 17 + variant % 4 * 3, 4 + variant % 3 * 3, "49363B", 5)
	end
end

local function lookForm(left, right, w, rw, mobile)
	local names = {"Skin", "Hair", "Facial Hair", "Brows"}
	tabs(left, "AppearanceTabs", names, "Hair", 0, 0, w, 44, "LookTab")
	local gap, h = 8, mobile and 120 or 153
	local tw = (w - gap * 3) / 4
	for set, group in ipairs(lookSets) do
		local grid = frame(left, group[1] .. "Picker", 0, 57, w, (h + gap) * 2)
		grid:SetAttribute("TabGroup", "LookTab")
		grid:SetAttribute("TabValue", group[1])
		grid.Visible = set == 2
		for i, option in ipairs(group[2]) do
			local tile = box(grid, "Option" .. i, (i - 1) % 4 * (tw + gap), math.floor((i - 1) / 4) * (h + gap),
				tw, h, "3B5060", "151E29")
			meta(tile, "Index", string.format("%02d", i), 8, 4, 23, 22, C.sub)
			portrait(tile, tw, h, set, i)
			label(tile, "OptionName", option, 3, h - 32, tw - 6, 29, 15, nil, bold, center, true)
			choice(button(tile, "Choose", "", 0, 0, tw, h, "choice", false), group[1], option, i == ({4, 2, 1, 1})[set], tile)
		end
	end
	local selected = box(left, "LookSelection", 0, 66 + (h + gap) * 2, w, 65)
	meta(selected, "Section", "Hair / Selected", 12, 6, w - 162, 22):SetAttribute("BoundText", "LookLabel")
	label(selected, "Name", "LOW FADE", 12, 27, w - 162, 31, 23, nil, display):SetAttribute("BoundText", "LookName")
	button(selected, "PreviousOption", "‹", w - 146, 10, 44, 44, "look:-1")
	meta(selected, "Index", "2 OF 8", w - 98, 10, 48, 44, C.sub, center):SetAttribute("BoundText", "LookIndex")
	button(selected, "NextOption", "›", w - 46, 10, 44, 44, "look:1")
	local p = panel(right, 0, 0, rw, 493, "Appearance / Camera", "ATHLETE LOOK", "Preview the whole kit or switch to a face close-up before choosing a detail.")
	tabs(p, "CameraMode", {"Full Body", "Face"}, "Full Body", 18, 177, rw - 36, 44, "Camera")
	button(p, "Randomize", "Randomize", 18, 235, (rw - 45) / 2, 44, "randomize")
	button(p, "Undo", "Undo", (rw + 9) / 2, 235, (rw - 45) / 2, 44, "undo")
	meta(p, "LockerKicker", "Locker Room", 18, 292, rw - 36, 23)
	label(p, "LockerDescription", "Jerseys, pads, gloves and cleats can be equipped after the build is created.", 18, 322, rw - 36, 54, 18, C.sub, nil, nil, true)
	note(p, 389, "Cosmetic only", "Appearance never changes your ratings.")
end
creator(4, lookForm)
root:SetAttribute("InstallStep", 9)
print("Gridiron UI 09: look complete.")

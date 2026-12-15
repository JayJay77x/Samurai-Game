local run = game:GetService("RunService")
assert(run:IsStudio() and not run:IsRunning(), "Run in Studio edit mode.")
assert(game.PlaceId == 113912396823399, "Open Gridiron (113912396823399).")
local starter = game:GetService("StarterGui")
local root = starter:FindFirstChild("GridironUI")
assert(root and root:GetAttribute("InstallStep") == 9, "Run chunk 09 first, in order.")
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

if root:FindFirstChild("Ratings") then root["Ratings"]:Destroy() end

local categories = {{"Athletics", "C388FF", 85}, {"Passing", "71A8FF", 42}, {"Receiving", "49E2A1", 94}, {"Ball Carrier", "FFA063", 79}, {"Defense", "FF7797", 62}}

local ratingSets = {
	{{"Speed", 92}, {"Strength", 77}, {"Jumping", 84}, {"Stamina", 88}, {"Field IQ", 84}},
	{{"Short Accuracy", 71}, {"Deep Accuracy", 70}, {"Throw Power", 72}},
	{{"Catching", 95}, {"Traffic Catch", 94}, {"Spectacular Catch", 89}, {"Deep Tracking", 90}, {"Short Routes", 99}, {"Deep Routes", 99}},
	{{"Carrying", 86}, {"Break Tackle", 78}, {"Juke", 83}},
	{{"Coverage", 76}, {"Tackling", 72}, {"Play Recognition", 81}},
}

local function ratingsForm(left, right, w, rw, mobile)
	local budget = box(left, "PointsBudget", 0, 0, w, 63, "393111", "171910", 10)
	meta(budget, "BudgetLabel", "Points left", 12, 3, 123, 25, C.gold)
	label(budget, "Budget", "1,100 / 1,100", 12, 25, 160, 31, 24, C.gold, bold):SetAttribute("BoundText", "Budget")
	meter(budget, "BudgetMeter", 176, 29, w - 195, 7, 1, C.gold):SetAttribute("BoundMeter", "Budget")
	local names = {}
	for i, cat in ipairs(categories) do names[i] = cat[1] end
	tabs(left, "RatingCategories", names, "Receiving", 0, 75, w, 44, "RatingsTab")
	for cat, ratings in ipairs(ratingSets) do
		local list = frame(left, names[cat] .. "Ratings", 0, 131, w, 432)
		list:SetAttribute("TabGroup", "RatingsTab")
		list:SetAttribute("TabValue", names[cat])
		list.Visible = cat == 3
		for i, rating in ipairs(ratings) do
			local id = rating[1]
			local row = box(list, id, 0, (i - 1) * 72, w, 64, i == 1 and cat == 3 and "163F34" or nil)
			row:SetAttribute("RatingRow", id)
			row:SetAttribute("RatingCap", rating[2])
			if i == 1 and cat == 3 then stroke(row, C.selected, 2, "FeaturedOutline") end
			local controlX = w - 108
			label(row, "Attribute", id, 12, 5, controlX - 103, 31, 18, nil, bold)
			meter(row, "Progress", 12, 46, controlX - 111, 6, 60 / 99, categories[cat][2]):SetAttribute("BoundMeter", id)
			label(row, "Current", "60", controlX - 89, 0, 40, 64, 23, nil, mono, center):SetAttribute("BoundText", "rating:" .. id)
			meta(row, "CapLabel", "MAX", controlX - 44, 10, 35, 18, C.gold, center)
			label(row, "CapValue", tostring(rating[2]), controlX - 44, 25, 35, 28, 19, C.gold, mono, center)
			button(row, "Decrease", "−", controlX, 10, 44, 44, "rate:" .. id .. ":-1")
			button(row, "Increase", "+", controlX + 53, 10, 44, 44, "rate:" .. id .. ":1")
		end
	end
	local p = panel(right, 0, 0, rw, 526, "Receiving / Attribute", "CATCHING", "Helps you secure the ball on well-timed receptions and finish the play through contact.")
	p.Context:SetAttribute("BoundText", "RatingContext")
	p.Heading:SetAttribute("BoundText", "RatingName")
	p.Description:SetAttribute("BoundText", "RatingHelp")
	note(p, 182, "Why is 95 the MAX?", "Route Runner caps Catching at 95 with the current frame. Other styles shift the ceiling and tradeoffs.")
	p.Callout.NoteTitle:SetAttribute("BoundText", "CapTitle")
	p.Callout.NoteText:SetAttribute("BoundText", "CapHelp")
	meta(p, "BadgeKicker", "Badge progress", 18, 291, rw - 36, 30)
	local badge = box(p, "SureHands", 18, 326, rw - 36, 72, "222A36", "19202F", 9)
	label(badge, "BadgeName", "◆  Sure Hands", 10, 5, rw - 139, 31, 19, C.white, bold)
	meta(badge, "BadgeTier", "Bronze", rw - 126, 5, 75, 31, C.gold, rightAlign)
	label(badge, "BadgeProgress", "Catching 60 / 72 · Traffic Catch 60 / 68", 12, 33, rw - 59, 30, 16, C.sub):SetAttribute("BoundText", "BadgeProgress")
	button(p, "SeeBadges", "See all badges", 18, 417, 144, 44, "show:Badges")
	if mobile then
		button(p, "AutoSpend", "Auto Spend", 18, 472, 140, 44, "auto")
		button(p, "ResetRatings", "Reset", 166, 472, 130, 44, "show:ResetRatings")
	end
end
creator(5, ratingsForm)
root:SetAttribute("InstallStep", 10)
print("Gridiron UI 10: ratings complete.")

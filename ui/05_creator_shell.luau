local run = game:GetService("RunService")
assert(run:IsStudio() and not run:IsRunning(), "Run in Studio edit mode.")
assert(game.PlaceId == 113912396823399, "Open Gridiron (113912396823399).")
local starter = game:GetService("StarterGui")
local root = starter:FindFirstChild("GridironUI")
assert(root and root:GetAttribute("InstallStep") == 4, "Run chunk 04 first, in order.")
local setup = assert(root:FindFirstChild("InstallHelpers"), "Missing InstallHelpers; restart at 01.")

local module = Instance.new("ModuleScript")
module.Name = "Creator"
module.Source = [==[
return function(H)
local C, color, dimensions, bold, display, mono = H.C, H.color, H.dimensions, H.bold, H.display, H.mono
local frame, box, label, meta, meter, button = H.frame, H.box, H.label, H.meta, H.meter, H.button
local center, rightAlign, creators, stepNames, screen, topbar = H.center, H.rightAlign, H.creators, H.stepNames, H.screen, H.topbar
local scroller, block, title, footer, stage = H.scroller, H.block, H.title, H.footer, H.stage

local function panel(parent, x, y, w, h, eyebrow, heading, description)
	local p = box(parent, "Inspector", x, y, w, h, "151D2A", "0C111B", 18)
	frame(p, "AccentRule", 18, 0, 45, 2, C.mint)
	meta(p, "Context", eyebrow, 18, 15, w - 36, 24)
	label(p, "Heading", heading, 18, 39, w - 36, 49, 32, nil, display)
	label(p, "Description", description, 18, 91, w - 36, 61, 19, C.sub, nil, nil, true)
	frame(p, "Divider", 18, 165, w - 36, 1, "283445")
	return p
end

local function note(parent, y, titleText, description)
	local w = dimensions[parent].w
	local p = box(parent, "Callout", 18, y, w - 36, 91, "2B2513", "211E10", 9)
	p.Outline.Color = color("463D1D")
	meta(p, "NoteTitle", titleText, 12, 9, w - 60, 22, C.gold)
	label(p, "NoteText", description, 12, 32, w - 60, 49, 17, C.sub, nil, nil, true)
end

local function statList(parent, y, list)
	local w = dimensions[parent].w
	for i, entry in ipairs(list) do
		local at = y + (i - 1) * 42
		label(parent, "StatName" .. i, entry[1], 18, at, w - 99, 25, 17, C.white, bold)
		label(parent, "StatValue" .. i, tostring(entry[3]), w - 78, at, 59, 25, 20, C.white, mono, rightAlign)
		meter(parent, "StatTrack" .. i, 18, at + 29, w - 36, 7, entry[3] / 99, entry[2])
	end
end

local function dialog(parent, name, heading, description, entries, mobile)
	local w, h = mobile and 366 or 660, 210 + #entries * 59
	local fullW, fullH = mobile and 390 or 1920, mobile and 844 or 1080
	local modal = frame(parent, name, 0, 0, fullW, fullH, C.base)
	modal.ZIndex = 20
	modal.Visible = false
	modal.Active = true
	modal.BackgroundTransparency = .18
	modal:SetAttribute("Dialog", true)
	local p = panel(modal, (fullW - w) / 2, (fullH - h) / 2, w, h, "Gridiron / Night Series", heading, description)
	if mobile then
		p.AnchorPoint = Vector2.new(.5, .5)
		p.Position = UDim2.fromScale(.5, .5)
		p.Size = UDim2.new(w / fullW, 0, 0, h)
	end
	button(p, "Close", "×", w - 58, 12, 44, 44, "close:" .. name)
	for i, entry in ipairs(entries) do
		button(p, "Action" .. i, entry[1], 18, 153 + i * 56, w - 36, 48, entry[2],
			i == 1 and C.green or nil, i == 1 and C.dark or nil)
	end
	return modal
end

local headings = {
	{"PICK YOUR POSITION", "Choose where your build makes the biggest impact."},
	{"PICK YOUR PLAY STYLE", "Pick how you get open, win matchups and finish the play."},
	{"BUILD YOUR FRAME", "Tune the size and leverage of your athlete."},
	{"GET YOUR LOOK", "Make your athlete recognizable from the first snap."},
	{"SPEND YOUR POINTS", "Upgrade attributes within the caps set by your build."},
	{"REVIEW YOUR BUILD", "One last look at the athlete you’re taking to the field."},
}

local function creator(index, form)
	local _, desktop, phone = screen(creators[index])
	for _, layout in ipairs({desktop, phone}) do
		local mobile = layout == phone
		topbar(layout, "MyPlayer / Build Creator", mobile)
		local content = mobile and scroller(layout, 64) or layout
		local intro = mobile and block(content, "Intro", 1, 117) or content
		title(intro, string.format("MyPlayer Lab / %02d of 06", index), headings[index][1], headings[index][2],
			mobile and 0 or 64, mobile and 3 or 117, mobile and 366 or 1792, mobile)
		local strip = mobile and block(content, "Stepper", 2, 96) or frame(content, "Stepper", 64, 245, 1792, 52)
		for j, name in ipairs(stepNames) do
			local w = mobile and 117 or 143
			button(strip, creators[j], (j < index and "✓" or tostring(j)) .. "  " .. name,
				mobile and (j - 1) % 3 * 123 or (j - 1) * 152, mobile and math.floor((j - 1) / 3) * 49 or 0,
				w, mobile and 44 or 38, j < index and "open:" .. creators[j] or nil,
				j == index and "E7FFF6" or "131A25", j == index and C.dark or (j < index and C.mint or C.sub), 40)
		end
		if not mobile then
			meta(strip, "Draft", "BUILD SLOT 01   /   DRAFT", 1280, 0, 512, 39, C.sub, rightAlign)
			frame(strip, "Rule", 0, 51, 1792, 1, "304253")
		end
		local left, right
		if mobile then
			left = block(content, "Inputs", 3, ({420, 592, 680, 400, 568, 468})[index])
			local preview = block(content, "PreviewSection", 4, 48)
			preview:SetAttribute("Collapsible", true)
			button(preview, "TogglePreview", "Show athlete preview  +", 0, 0, 366, 44, "preview")
			local previewStage = stage(preview, 0, 51, 366, 297, true, false, index == 4)
			previewStage.Visible = false
			previewStage.Position = UDim2.fromOffset(0, 51)
			previewStage.Size = UDim2.new(1, 0, 0, 297)
			preview.TogglePreview.Size = UDim2.new(1, 0, 0, 44)
			right = block(content, "Context", 5, ({444, 537, 531, 493, 526, 442})[index])
		else
			left = frame(content, "Inputs", 64, 320, 700, 632)
			stage(content, 788, 320, 528, 632, false, false, index == 4)
			right = frame(content, "Context", 1340, 320, 516, 632)
		end
		form(left, right, mobile and 366 or 700, mobile and 366 or 516, mobile)
		local bar = footer(layout, mobile, "GRIDIRON / MYPLAYER LAB",
			index == 1 and "show:LeaveCreator" or "open:" .. creators[index - 1],
			index == 6 and "show:ConfirmBuild" or "open:" .. creators[index + 1], index == 6 and "Create Build →" or nil)
		if index >= 5 then
			meta(bar, "Unspent", "1,100 points unspent", mobile and 106 or 1334, mobile and 8 or 37,
				mobile and 106 or 245, mobile and 49 or 35, C.gold, center):SetAttribute("BoundText", mobile and "UnspentShort" or "Unspent")
		end
		if index == 1 then
			dialog(layout, "LeaveCreator", "LEAVE CREATOR?", "Your draft stays available in this play session.", {{"Return to MyPlayer", "open:MyPlayer"}, {"Keep editing", "close:LeaveCreator"}}, mobile)
		elseif index == 5 then
			if not mobile then
				button(bar, "AutoSpend", "Auto Spend", 148, 30, 111, 49, "auto")
				button(bar, "Reset", "Reset", 271, 30, 95, 49, "show:ResetRatings")
			end
			dialog(layout, "Badges", "BADGE PREVIEW", "Sure Hands is an example badge. Earn progress by upgrading Catching and Traffic Catch.", {}, mobile)
			dialog(layout, "ResetRatings", "RESET RATINGS?", "This restores the example ratings to their baselines and refunds local points.", {{"Reset ratings", "reset"}, {"Cancel", "close:ResetRatings"}}, mobile)
		elseif index == 6 then
			dialog(layout, "ConfirmBuild", "CREATE BUILD?", "You can preview your draft in MyPlayer. This does not save to a live build slot.",
				{{"Confirm preview build", "create"}, {"Keep editing", "close:ConfirmBuild"}}, mobile)
		end
	end
end

H.panel = panel
H.note = note
H.statList = statList
H.dialog = dialog
H.creator = creator
end
]==]
module.Parent = setup

root:SetAttribute("InstallStep", 5)
print("Gridiron UI 05: creator shell complete.")

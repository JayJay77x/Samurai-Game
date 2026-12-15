local run = game:GetService("RunService")
assert(run:IsStudio() and not run:IsRunning(), "Run in Studio edit mode.")
assert(game.PlaceId == 113912396823399, "Open Gridiron (113912396823399).")
local starter = game:GetService("StarterGui")
local root = starter:FindFirstChild("GridironUI")
assert(root and root:GetAttribute("InstallStep") == 2, "Run chunk 02 first, in order.")
local setup = assert(root:FindFirstChild("InstallHelpers"), "Missing InstallHelpers; restart at 01.")

local module = Instance.new("ModuleScript")
module.Name = "Layout"
module.Source = [==[
return function(H)
local C, bold, display, mono, color, make = H.C, H.bold, H.display, H.mono, H.color, H.make
local dimensions, desktopW, desktopH, phoneW, frame, box = H.dimensions, H.desktopW, H.desktopH, H.phoneW, H.frame, H.box
local label, center, meta, button, line = H.label, H.center, H.meta, H.button, H.line

local root = H.root
local function wordmark(parent, x, y, w, h)
	local mark = frame(parent, "SpeedMark", x, y + h * .21, h * .67, h * .58)
	line(mark, "Upright", 1, h * .50, h * .23, 2, h * .09, C.mint)
	line(mark, "Top", h * .2, 3, h * .63, 3, h * .1, C.mint)
	line(mark, "Bottom", h * .16, h * .44, h * .51, h * .44, h * .09, C.mint)
	line(mark, "Return", h * .51, h * .44, h * .61, h * .24, h * .08, C.mint)
	label(parent, "GridironWordmark", "GRIDIRON", x + h * .78, y, w - h * .78, h, 30, C.white, display)
end

local function backdrop(gui)
	local bg = frame(gui, "BroadcastMatte", 0, 0, desktopW, desktopH, C.base)
	bg.Size = UDim2.fromScale(1, 1)
	local field = frame(bg, "FieldPlan", 0, 280, desktopW, 800, "0C131B")
	for i = 1, 9 do
		local mark = frame(field, "YardLine" .. i, i * 192, 0, 1, 800, "17232D")
		for _, y in ipairs({268, 532}) do
			frame(mark, "Hash", -8, y, 17, 2, "24343B")
		end
	end
	frame(bg, "FieldEdge", 0, 280, desktopW, 1, "1C2B34")
end

local function screen(name, overlay)
	local gui = make("ScreenGui", root, name, {
		Enabled = false, ResetOnSpawn = false,
		ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = overlay and 52 or 51,
	})
	if not overlay then backdrop(gui) end
	local desktop = frame(gui, "Landscape", 0, 0, desktopW, desktopH)
	desktop.Size = UDim2.fromScale(1, 1)
	local phone = frame(gui, "Portrait", 0, 0, phoneW, 844)
	phone.Size = UDim2.fromScale(1, 1)
	phone.Visible = false
	return gui, desktop, phone
end

local function topbar(parent, section, mobile)
	local width = mobile and 366 or 1792
	local bar = frame(parent, "TopBar", mobile and 12 or 64, 0, width, mobile and 58 or 88)
	if mobile then
		bar.Position = UDim2.new(12 / 390, 0, 0, 0)
		bar.Size = UDim2.new(width / 390, 0, 0, 58)
	end
	local h = dimensions[bar].h
	wordmark(bar, 0, mobile and 12 or 22, mobile and 132 or 200, mobile and 30 or 42)
	if not mobile then meta(bar, "Section", section, 235, 28, 600, 32, C.sub) end
	for i, currency in ipairs({"Coins", "Tokens"}) do
		local chipW = mobile and 74 or 141
		local chipX = width - (mobile and 58 or 164) - (3 - i) * (chipW + 8)
		local chip = box(bar, currency, chipX, (h - 36) / 2, chipW, 36, nil, nil, 20)
		label(chip, "Balance", i == 1 and "24,800" or "30", 5, 1, chipW - 10, mobile and 19 or 21, 16, C.gold, bold, center)
		meta(chip, "Currency", currency, 5, 18, chipW - 10, 15, C.sub, center)
	end
	button(bar, "ProfileShortcut", mobile and "JR" or "JR / J. Rivers", width - (mobile and 51 or 150), (h - 44) / 2,
		mobile and 51 or 150, 44, "open:MyPlayer", "17242B")
	frame(bar, "Rule", 0, h - 1, width, 1, "2B3543")
end

local function title(parent, eyebrow, text, sub, x, y, w, mobile, hub)
	frame(parent, "EyebrowRule", x, y + 9, mobile and 14 or 20, 2, C.mint)
	meta(parent, "TitleKicker", eyebrow, x + 28, y, w - 28, 22)
	label(parent, "PageTitle", text, x, y + 23, w, mobile and 45 or (hub and 81 or 60), mobile and 32 or (hub and 70 or 52), nil, display)
	label(parent, "PageDescription", sub, x, y + (mobile and 69 or (hub and 104 or 85)), w, mobile and 42 or 32, mobile and 15 or 20, C.sub, nil, nil, true)
end

local function scroller(parent, bottom)
	local scroll = make("ScrollingFrame", parent, "ScrollArea", {
		BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(0, 59),
		Size = UDim2.new(1, 0, 1, -59 - bottom), CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 3, ScrollBarImageColor3 = color(C.mint),
	})
	dimensions[scroll] = {w = phoneW}
	local content = frame(scroll, "Content", 12, 0, 366, 1)
	content.AutomaticSize = Enum.AutomaticSize.Y
	dimensions[content] = {w = 366}
	make("UIListLayout", content, "ReadingOrder", {
		SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 12),
	})
	return content
end

local function block(parent, name, index, height)
	local pane = frame(parent, name, 0, 0, 366, height)
	pane.LayoutOrder = index
	return pane
end

local function footer(parent, mobile, caption, back, nextAction, nextText)
	local w, h = mobile and 366 or 1792, mobile and 64 or 109
	local bar = frame(parent, "Footer", mobile and 12 or 64, desktopH - h, w, h, mobile and C.base or nil)
	if mobile then
		bar.Position = UDim2.new(12 / 390, 0, 1, -h)
		bar.Size = UDim2.new(w / phoneW, 0, 0, h)
	end
	frame(bar, "Rule", 0, 0, w, 1, "2B3543")
	if not mobile then meta(bar, "FooterCaption", caption, 440, 37, 912, 32, C.muted, center) end
	if back then
		button(bar, "Back", "← Back", 0, mobile and 9 or 30, mobile and 99 or 137, 49, back, C.red, "FFFFFF")
	end
	if nextAction then
		local bw = mobile and 145 or 188
		button(bar, "Continue", nextText or "Next →", w - bw, mobile and 9 or 30, bw, 49, nextAction, C.green, C.dark)
	end
	return bar
end

local function plate(parent, x, y, w, h, eyebrow, heading, description)
	local p = box(parent, "BuildPlate", x, y, w, h, "15232C", "0A111A")
	local side = math.min(h - 20, 68)
	frame(p, "OverallBadge", 10, (h - side) / 2, side, side, C.gold, 9)
	label(p, "Overall", "79", 10, 9, side, h - 32, 36, C.dark, display, center)
	meta(p, "OverallUnit", "OVR", 10, h - 32, side, 20, C.dark, center)
	meta(p, "BuildStatus", eyebrow, side + 23, 9, w - side - 33, 18)
	label(p, "Archetype", heading, side + 23, 26, w - side - 33, 28, 25, nil, display)
	label(p, "BuildDetails", description, side + 23, 54, w - side - 33, 22, 15, C.sub, mono)
	return p
end

H.wordmark = wordmark
H.screen = screen
H.topbar = topbar
H.title = title
H.scroller = scroller
H.block = block
H.footer = footer
H.plate = plate
end
]==]
module.Parent = setup

root:SetAttribute("InstallStep", 3)
print("Gridiron UI 03: screen shell complete.")

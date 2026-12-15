local run = game:GetService("RunService")
assert(run:IsStudio() and not run:IsRunning(), "Run in Studio edit mode.")
assert(game.PlaceId == 113912396823399, "Open Gridiron (113912396823399).")
local starter = game:GetService("StarterGui")
local root = starter:FindFirstChild("GridironUI")
assert(root and root:GetAttribute("InstallStep") == 10, "Run chunk 10 first, in order.")
local setup = assert(root:FindFirstChild("InstallHelpers"), "Missing InstallHelpers; restart at 01.")

local H = {root = root}
require(assert(setup:FindFirstChild("Primitives"), "Missing Primitives; restart at 01."))(H)
require(assert(setup:FindFirstChild("Layout"), "Missing Layout; restart at 01."))(H)
require(assert(setup:FindFirstChild("Stage"), "Missing Stage; restart at 01."))(H)
require(assert(setup:FindFirstChild("Creator"), "Missing Creator; restart at 01."))(H)
local C, display, dimensions, screen, stage, topbar = H.C, H.display, H.dimensions, H.screen, H.stage, H.topbar
local footer, scroller, block, title, frame, box = H.footer, H.scroller, H.block, H.title, H.frame, H.box
local plate, label, button, meta, dialog = H.plate, H.label, H.button, H.meta, H.dialog

if root:FindFirstChild("MyPlayer") then root["MyPlayer"]:Destroy() end

local _, desktop, phone = screen("MyPlayer")
for _, layout in ipairs({desktop, phone}) do
	local mobile = layout == phone
	topbar(layout, "MyPlayer / Locker Room", mobile)
	footer(layout, mobile, "Gridiron / MyPlayer", "open:MainHub")
	local content = mobile and scroller(layout, 64) or layout
	local intro = mobile and block(content, "Intro", 1, 120) or content
	title(intro, "Your career / Locker Room", "MYPLAYER", "Pick up your active build or start a new one.",
		mobile and 0 or 64, mobile and 4 or 116, mobile and 366 or 1792, mobile, true)
	local pane = mobile and block(content, "Builds", 2, 432) or frame(content, "Builds", 64, 288, 808, 664)
	local w = dimensions[pane].w
	local card = box(pane, "BuildSlot01", 0, 0, w, 224, "172A29")
	plate(card, 16, 16, w - 32, 92, "Active Build / Slot 01", "ROUTE RUNNER", "WR · 6′0″ · 190 LB")
	card.BuildPlate.Archetype:SetAttribute("BoundText", "ActiveStyle")
	card.BuildPlate.BuildDetails:SetAttribute("BoundText", "ActiveDetails")
	label(card, "Description", "Preview your athlete and equipment.", 16, 120, w - 32, 28, 18, C.sub)
	button(card, "LockerRoom", "Locker Room →", 16, 160, w - 32, 48, "show:Locker")
	local empty = box(pane, "NewBuild", 0, 240, w, 192)
	meta(empty, "Slot", "MyPlayer Lab / New Build", 16, 16, w - 32, 24)
	label(empty, "Heading", "START A BUILD", 16, 44, w - 32, 40, 32, nil, display)
	label(empty, "Description", "Pick a role, develop your frame and spend your points.", 16, 88, w - 32, 32, 17, C.sub, nil, nil, true)
	button(empty, "OpenCreator", "Open Build Creator →", 16, 128, w - 32, 48, "open:Position", C.green, C.dark)
	if mobile then stage(block(content, "Roster", 3, 368), 0, 0, 366, 368, true, false)
	else stage(content, 896, 288, 960, 664, false, false) end
	dialog(layout, "Locker", "LOCKER ROOM", "Equipment selection is not connected in this UI preview.", {}, mobile)
end

root:SetAttribute("InstallStep", 11)
print("Gridiron UI 11: myplayer complete.")

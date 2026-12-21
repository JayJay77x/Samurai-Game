local run = game:GetService("RunService")
assert(run:IsStudio() and not run:IsRunning(), "Run in Studio edit mode.")
assert(game.PlaceId == 113912396823399, "Open Gridiron (113912396823399).")
local starter = game:GetService("StarterGui")
local root = starter:FindFirstChild("GridironUI")
assert(root and root:GetAttribute("InstallStep") == 5, "Run chunk 05 first, in order.")
local setup = assert(root:FindFirstChild("InstallHelpers"), "Missing InstallHelpers; restart at 01.")

local H = {root = root}
require(assert(setup:FindFirstChild("Primitives"), "Missing Primitives; restart at 01."))(H)
require(assert(setup:FindFirstChild("Layout"), "Missing Layout; restart at 01."))(H)
require(assert(setup:FindFirstChild("Stage"), "Missing Stage; restart at 01."))(H)
require(assert(setup:FindFirstChild("Creator"), "Missing Creator; restart at 01."))(H)
local C, bold, display, color, frame, box = H.C, H.bold, H.display, H.color, H.frame, H.box
local label, meta, button, line, center, dimensions = H.label, H.meta, H.button, H.line, H.center, H.dimensions
local screen, topbar, scroller, block, title, stage = H.screen, H.topbar, H.scroller, H.block, H.title, H.stage
local footer, dialog = H.footer, H.dialog

if root:FindFirstChild("MainHub") then root["MainHub"]:Destroy() end

local function routeArt(p, w, h, kind)
	local art = frame(p, "Diagram", w * .43, 0, w * .57, h, "101C24")
	local aw = w * .57
	for i = 1, 5 do
		frame(art, "YardLine" .. i, i * aw / 6, 0, 1, h, "22363E")
	end
	if kind == "Locker" or kind == "Pass" then
		label(art, "EditionNumber", kind == "Locker" and "12" or "01", 0, 0, aw, h * .60, 102, "29414A", display, center)
		frame(art, "EditionRule", aw * .22, h * .53, aw * .56, 2, "3C5B61")
	elseif kind == "Park" then
		for i = 1, 3 do
			local x = aw * (.08 + (i - 1) * .28)
			frame(art, "Pavilion" .. i, x, h * .23, aw * .23, h * .29, "263C45")
			frame(art, "Awning" .. i, x, h * .23, aw * .23, 2, "628779")
			frame(art, "Entry" .. i, x + aw * .08, h * .35, aw * .07, h * .17, "111D24")
		end
	else
		for i, point in ipairs({{.16, .48}, {.38, .43}, {.61, .45}, {.83, .51}}) do
			local x, y = aw * point[1], h * point[2]
			frame(art, "Formation" .. i, x - 4, y - 4, 8, 8, "75A599", 4)
		end
		line(art, "Stem", aw * .38, h * .42, aw * .38, h * .24, 2, "98D7B8")
		line(art, "Break", aw * .38, h * .24, aw * .70, h * .14, 2, "98D7B8")
		line(art, "ArrowUpper", aw * .64, h * .13, aw * .70, h * .14, 2, "98D7B8")
		line(art, "ArrowLower", aw * .67, h * .19, aw * .70, h * .14, 2, "98D7B8")
	end
end

local function hero(parent, x, y, w, h, data, primary, mobile)
	local p = box(parent, data[1], x, y, w, h, C.card)
	p.ClipsDescendants = true
	routeArt(p, w, h, data[1])
	local details = frame(p, "Details", 0, h - (mobile and 80 or 96), w, mobile and 80 or 96, C.card)
	frame(details, "Rule", 0, 0, w, 1, "34424B")
	frame(p, "Accent", 16, 20, 16, 2, primary and C.mint or "728491")
	meta(p, "Status", data[4], 40, 8, w - 56, 26, primary and C.mint or C.sub)
	label(details, "Destination", data[2], 16, 8, w - 78, 38, mobile and 25 or 34, nil, display)
	label(details, "Description", data[3], 16, 44, w - 80, 28, mobile and 15 or 17, C.sub)
	local arrow = frame(details, "ArrowChip", w - 56, 20, 40, 40, primary and C.green or "213138", 8)
	label(arrow, "Arrow", "→", 0, 0, 40, 40, 22, primary and C.dark or C.white, bold, center)
	button(p, "Open" .. data[1], "", 0, 0, w, h, data[6], false)
end

local hubTiles = {
	{"Field", "PLAY NOW", "Pick a playlist and hit the field.", "01 / Match Day", "18394B", "show:Playlist"},
	{"Park", "GRIDIRON PARK", "Meet up, warm up and run the next game.", "02 / Social Hub", "311E51", "show:ParkEntry"},
	{"Locker", "MYPLAYER", "Create a build or head to your locker.", "03 / Locker Room", "17272D", "open:MyPlayer"},
	{"Pass", "STORE & SEASON PASS", "Explore the drop and track your tier.", "04 / Season One", "30243E", "open:StoreSeasonPass"},
}

local function hub()
	local _, desktop, phone = screen("MainHub")
	for _, layout in ipairs({desktop, phone}) do
		local mobile = layout == phone
		topbar(layout, "Main Hub / Home", mobile)
		local content = mobile and scroller(layout, 64) or layout
		local intro = mobile and block(content, "Intro", 1, 117) or content
		title(intro, "Gridiron / Night Series", "GAME DAY", "Pick a playlist, head to the park, or work on your build.",
			mobile and 0 or 64, mobile and 3 or 117, mobile and 366 or 1792, mobile, true)
		for i, entry in ipairs(hubTiles) do
			if mobile then
				local tile = block(content, entry[1] .. "Section", i + 1, 162)
				hero(tile, 0, 0, 366, 162, entry, i == 1, true)
			else
				hero(content, 64 + (i - 1) % 2 * 548, 286 + math.floor((i - 1) / 2) * 340, 532, 324, entry, i == 1, false)
			end
		end
		if mobile then stage(block(content, "Roster", 6, 364), 0, 0, 366, 364, true, true)
		else stage(layout, 1172, 286, 684, 668, false, true) end
		local bar = footer(layout, mobile, "Night Series / Season 01")
		local bw = mobile and 112 or 134
		for i, key in ipairs({{"Updates", "Update Notes"}, {"Daily", "Daily Reward"}, {"Settings", "Settings"}}) do
			button(bar, key[1], key[2], i == 3 and dimensions[bar].w - bw or (i - 1) * (bw + 9),
				mobile and 9 or 30, bw, 48, "show:" .. key[1])
		end
		dialog(layout, "Playlist", "PICK A PLAYLIST", "Live matchmaking isn’t connected to this menu preview.", {{"Preview Broadcast HUD", "open:BroadcastMatchHUD"}}, mobile)
		dialog(layout, "ParkEntry", "GRIDIRON PARK", "The local menu preview does not spawn or move players.", {{"Return to Hub", "close:ParkEntry"}}, mobile)
		dialog(layout, "Updates", "NIGHT SERIES / 01", "The Gridiron 2K menu and Build Creator preview.", {}, mobile)
		dialog(layout, "Daily", "DAILY REWARD", "Daily rewards are not connected in this preview.", {}, mobile)
		dialog(layout, "Settings", "SETTINGS", "This preview uses instant transitions.", {}, mobile)
	end
end
hub()
root:SetAttribute("InstallStep", 6)
print("Gridiron UI 06: main hub complete.")

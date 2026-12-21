local run = game:GetService("RunService")
assert(run:IsStudio() and not run:IsRunning(), "Run in Studio edit mode.")
assert(game.PlaceId == 113912396823399, "Open Gridiron (113912396823399).")
local starter = game:GetService("StarterGui")
local root = starter:FindFirstChild("GridironUI")
assert(root and root:GetAttribute("InstallStep") == 11, "Run chunk 11 first, in order.")
local setup = assert(root:FindFirstChild("InstallHelpers"), "Missing InstallHelpers; restart at 01.")

local H = {root = root}
require(assert(setup:FindFirstChild("Primitives"), "Missing Primitives; restart at 01."))(H)
require(assert(setup:FindFirstChild("Layout"), "Missing Layout; restart at 01."))(H)
local C, bold, display, mono, color, screen = H.C, H.bold, H.display, H.mono, H.color, H.screen
local box, wordmark, meta, center, rightAlign, frame = H.box, H.wordmark, H.meta, H.center, H.rightAlign, H.frame
local label, meter, button = H.label, H.meter, H.button

if root:FindFirstChild("BroadcastMatchHUD") then root["BroadcastMatchHUD"]:Destroy() end

local function broadcast()
	local _, desktop, phone = screen("BroadcastMatchHUD", true)
	for _, layout in ipairs({desktop, phone}) do
		local mobile = layout == phone
		local w, h = mobile and 366 or 982, mobile and 149 or 193
		local bug = box(layout, "ScoreBug", mobile and 12 or 469, mobile and 9 or 48, w, h, "111924", "090E17")
		bug.Outline.Color = color("526578")
		if mobile then
			bug.Position = UDim2.new(12 / 390, 0, 0, 8)
			bug.Size = UDim2.new(w / 390, 0, 0, h)
		end
		wordmark(bug, 10, 4, mobile and 110 or 154, mobile and 23 or 28)
		meta(bug, "Venue", mobile and "GRIDIRON PARK" or "GRIDIRON PARK / PRIMETIME", w * .36, 3, w * .33, mobile and 28 or 36, C.sub, center)
		meta(bug, "PreviewFlag", "PREVIEW", w - 102, 4, 91, mobile and 25 or 32, C.alert, rightAlign)
		local clkW = mobile and 105 or 200
		local teamW, top, th = (w - clkW) / 2, mobile and 34 or 47, mobile and 65 or 99
		for i, team in ipairs({{"HBR", "Harbor", "14", "174F40", "122E2D", "49E2A1"}, {"RGE", "Ridge", "10", "28203A", "44315F", "C388FF"}}) do
			local p = frame(bug, i == 1 and "Home" or "Away", i == 1 and 0 or teamW + clkW, top, teamW, th, "FFFFFF")
			p.BackgroundColor3 = color(team[5])
			frame(p, "TeamAccent", i == 1 and 0 or teamW - 4, 0, 4, th, team[6])
			local side = i == 1 and 11 or teamW * .46
			label(p, "TeamCode", team[1], side, th * .14, teamW * .44, th * .44, mobile and 23 or 32, nil, display, i == 1 and nil or rightAlign)
			label(p, "TeamName", team[2], side, th * .58, teamW * .44, th * .25, 15, C.sub, nil, i == 1 and nil or rightAlign)
			label(p, "TeamScore", team[3], i == 1 and teamW * .55 or 7, 0, teamW * .38, th, mobile and 29 or 46, nil, mono, center)
		end
		meta(bug, "ClockLabel", "Q3 / GAME CLOCK", teamW + 4, top + 5, clkW - 8, 25, C.sub, center)
		label(bug, "GameClock", "04:38", teamW, top + 26, clkW, th - 28, mobile and 29 or 42, nil, mono, center)
		frame(bug, "MetaRule", 0, top + th, w, 1, "354254")
		for i, entry in ipairs({{"Possession", "HBR POSSESSION", C.white}, {"DownAndDistance", mobile and "2ND & 7" or "2ND & 7  /  HBR 38", C.mint}, {"PlayClock", "PLAY CLOCK :18", C.gold}}) do
			local cell = w / 3
			meta(bug, entry[1], entry[2], (i - 1) * cell + 4, top + th + 3, cell - 8, h - top - th - 7, entry[3], center)
			if i > 1 then frame(bug, "MetaDivider", (i - 1) * cell, top + th, 1, h - top - th, "354254") end
		end
		local pw, ph = mobile and 203 or 365, mobile and 94 or 118
		local controlled = box(layout, "ControlledPlayer", mobile and 12 or 64, mobile and 570 or 907, pw, ph, "142132", "090E17")
		if mobile then
			controlled.Position = UDim2.new(12 / 390, 0, 1, -214)
			controlled.Size = UDim2.new(pw / 390, 0, 0, ph)
		end
		local jersey = frame(controlled, "JerseyNumber", 10, 8, 42, 41, "174739", 8)
		label(jersey, "Number", "12", 0, 0, 42, 41, 24, C.mint, display, center)
		label(controlled, "PlayerName", "J. RIVERS", 61, 5, pw - 69, 26, 19, nil, bold)
		meta(controlled, "PlayerRole", "WR / CONTROLLED PLAYER", 61, 30, pw - 69, 22, C.sub)
		meta(controlled, "StaminaLabel", "STAMINA", 10, ph - 43, pw / 2, 26, C.sub)
		meta(controlled, "StaminaValue", "72%", pw / 2, ph - 43, pw / 2 - 10, 26, C.mint, rightAlign)
		meter(controlled, "Stamina", 10, ph - 15, pw - 20, 7, .72, "49E2A1")
		if not mobile then
			local drive = box(layout, "DriveTracker", 1568, 907, 288, 118, "142132", "090E17")
			meta(drive, "Title", "Drive Tracker", 15, 9, 258, 25)
			label(drive, "Summary", "5 plays · 38 yards", 15, 38, 258, 29, 18, C.white, bold)
			label(drive, "BallOn", "Ball on HBR 38", 15, 70, 258, 29, 17, C.sub)
		end
		local close = button(layout, "CloseHUD", "×  Exit HUD", mobile and 246 or 64, mobile and 165 or 51, mobile and 132 or 150, 44, "open:MainHub")
		if mobile then
			close.Position = UDim2.new(246 / 390, 0, 0, 165)
			close.Size = UDim2.new(132 / 390, 0, 0, 44)
		end
	end
end
broadcast()
root:SetAttribute("InstallStep", 12)
print("Gridiron UI 12: broadcast hud complete.")

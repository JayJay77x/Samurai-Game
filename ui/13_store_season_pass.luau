local run = game:GetService("RunService")
assert(run:IsStudio() and not run:IsRunning(), "Run in Studio edit mode.")
assert(game.PlaceId == 113912396823399, "Open Gridiron (113912396823399).")
local starter = game:GetService("StarterGui")
local root = starter:FindFirstChild("GridironUI")
assert(root and root:GetAttribute("InstallStep") == 12, "Run chunk 12 first, in order.")
local setup = assert(root:FindFirstChild("InstallHelpers"), "Missing InstallHelpers; restart at 01.")

local H = {root = root}
require(assert(setup:FindFirstChild("Primitives"), "Missing Primitives; restart at 01."))(H)
require(assert(setup:FindFirstChild("Layout"), "Missing Layout; restart at 01."))(H)
local C, bold, display, mono, color, center = H.C, H.bold, H.display, H.mono, H.color, H.center
local rightAlign, screen, topbar, scroller, block, title = H.rightAlign, H.screen, H.topbar, H.scroller, H.block, H.title
local footer, frame, box, meta, label, meter = H.footer, H.frame, H.box, H.meta, H.label, H.meter
local button, tabs = H.button, H.tabs

if root:FindFirstChild("StoreSeasonPass") then root["StoreSeasonPass"]:Destroy() end

local catalog = {
	{"Coins500", "01 / COIN PACK", "500 Coins", "A small top-up for the locker.", 49},
	{"Coins2500", "02 / COIN PACK", "2,500 Coins", "Stock up on locker currency.", 199},
	{"LockerGamePass", "03 / GAME PASS", "Locker Plus", "Additional cosmetic presets.", 249},
}

local function product(parent, entry, x, y, w, mobile, coins)
	local h = mobile and 148 or 200
	local card = box(parent, entry[1], x, y, w, h)
	frame(card, "Rule", 16, 40, w - 32, 1, "34424B")
	meta(card, "Edition", entry[2], 16, 10, w - 32, 24, coins and C.mint or C.gold)
	label(card, "Item", entry[3], 16, 48, w - 32, mobile and 30 or 46, mobile and 25 or 36, nil, display)
	label(card, "Details", entry[4], 16, mobile and 78 or 98, w - 32, 24, 17, C.sub)
	local name = coins and tostring(entry[5]) .. " Coins" or "\u{E002} " .. entry[5]
	local price = label(card, "Price", name, 16, h - 46, w - 152, 40, 21, C.gold, mono)
	local action = button(card, "Buy", "Preview", w - 128, h - 48, 112, 44, nil)
	if not coins then
		price:SetAttribute("ProductPrice", entry[1])
		action:SetAttribute("ProductButton", entry[1])
	end
end

local function track(parent, w, y, mobile)
	local rows = {
		{"01", "250 Coins", "Home Jersey", "Reached"},
		{"05", "Warmup Tee", "Night Gloves", "Locked"},
		{"10", "500 Coins", "Night Helmet", "Locked"},
		{"20", "Away Gloves", "Tunnel Jacket", "Locked"},
		{"40", "1,000 Coins", "Night Series Kit", "Locked"},
	}
	local grid = box(parent, "RewardTrack", 0, y, w, 292)
	local columns = mobile and {16, 68, 174, 294} or {24, w * .17, w * .51, w * .85}
	local headings = {"Tier", "Free", "Premium", "Status"}
	for i, x in ipairs(columns) do
		local right = columns[i + 1] or w
		meta(grid, headings[i], headings[i], x, 6, right - x - 6, 34, i == 3 and C.gold or C.sub)
	end
	for index, row in ipairs(rows) do
		local rowY = 42 + (index - 1) * 48
		frame(grid, "Divider" .. index, 16, rowY, w - 32, 1, "2B3543")
		for i, x in ipairs(columns) do
			local right = columns[i + 1] or w
			label(grid, "Row" .. index .. "_" .. i, row[i], x, rowY + 2, right - x - 8, 44,
				mobile and (i == 4 and 12 or 15) or 20, i == 4 and (index == 1 and C.mint or C.sub) or C.white,
				(i == 1 or i == 4) and mono or bold)
		end
	end
end

local _, desktop, phone = screen("StoreSeasonPass")
for _, layout in ipairs({desktop, phone}) do
	local mobile = layout == phone
	topbar(layout, "Night Series / 01", mobile)
	footer(layout, mobile, "Night Series / Season 01", "open:MainHub")
	local content = mobile and scroller(layout, 64) or layout
	local intro = mobile and block(content, "Intro", 1, 120) or content
	title(intro, "The locker / Season 01", "STORE & SEASON PASS", "Shop locker items and preview the Night Series rewards.",
		mobile and 0 or 64, mobile and 4 or 116, mobile and 366 or 1792, mobile, true)
	local w = mobile and 366 or 1792
	local pane = mobile and block(content, "SeasonPage", 2, 808) or frame(content, "SeasonPage", 64, 284, w, 656)
	tabs(pane, "StoreTabs", {"Store", "Season Pass"}, "Store", 0, 0, mobile and w or 448, 48, "StoreTab")
	local store = frame(pane, "StoreView", 0, 64, w, mobile and 744 or 592)
	local pass = frame(pane, "SeasonPassView", 0, 64, w, mobile and 744 or 592)
	for _, tab in ipairs({{store, "Store"}, {pass, "Season Pass"}}) do
		tab[1]:SetAttribute("TabGroup", "StoreTab")
		tab[1]:SetAttribute("TabValue", tab[2])
	end
	pass.Visible = false

	meta(store, "RobuxTitle", "01  /  ROBUX", 0, 0, w, 28, C.gold)
	for i, entry in ipairs(catalog) do
		local cw = mobile and w or (w - 48) / 3
		product(store, entry, mobile and 0 or (i - 1) * (cw + 24), mobile and 32 + (i - 1) * 156 or 32, cw, mobile, false)
	end
	local coinY = mobile and 504 or 256
	meta(store, "CoinsTitle", "02  /  COINS", 0, coinY, w, 28, C.mint)
	product(store, {"SidelineTape", "LOCKER COSMETIC", "Sideline Tape", "Coin redemption is not live.", "1,200"},
		0, coinY + 32, mobile and w or (w - 48) / 3, mobile, true)
	label(store, "Notice", "Example prices shown until products are configured. Purchases use Roblox checkout.",
		0, mobile and 688 or 500, w, 40, mobile and 14 or 17, C.sub, nil, nil, true)

	local banner = box(pass, "Progression", 0, 0, w, 156, "18252B")
	meta(banner, "Track", "NIGHT SERIES / 01", 16, 10, w - 32, 24, C.gold)
	label(banner, "Heading", "THE SEASON TRACK", 16, 36, w - 32, 40, mobile and 28 or 38, nil, display)
	meta(banner, "Tier", "TIER 04 / 40", 16, 84, w - 32, 24, C.gold)
	meter(banner, "Progress", 16, 116, w - 32, 8, .10, C.gold)
	local premium = box(pass, "Premium", 0, 172, w, 72)
	meta(premium, "Name", "PREMIUM TRACK", 16, 5, w - 156, 26, C.gold)
	label(premium, "Price", "\u{E002} 399", 16, 32, w - 156, 30, 20, C.white, mono):SetAttribute("ProductPrice", "PremiumPass")
	button(premium, "Buy", "Preview", w - 128, 14, 112, 44, nil):SetAttribute("ProductButton", "PremiumPass")
	track(pass, w, 260, mobile)
	label(pass, "Notice", "Example progression. Rewards and claims are not connected.",
		0, 552, w, 40, mobile and 14 or 16, C.sub, nil, nil, true)
end

root:SetAttribute("InstallStep", 13)
print("Gridiron UI 13: store season pass complete.")

-- f17_hub/03_nav_and_bottom_polish.luau
-- Idempotent patch on top of f16: fixes NavBar LayoutOrder & spacing below safe-area Header,
-- resizes Views host to fill full viewport, and polishes BottomBar & QueueBanner.

local StarterGui = game:GetService("StarterGui")
local root = StarterGui:WaitForChild("GridironUI"):WaitForChild("Root")

local function mk(cls: string, parent: Instance, props: { [string]: any }): any
	local inst = Instance.new(cls)
	for k, v in pairs(props) do (inst :: any)[k] = v end
	inst.Parent = parent
	return inst
end
local function corner(p: Instance, px: number) mk("UICorner", p, { CornerRadius = UDim.new(0, px) }) end
local function stroke(p: Instance, hex: string, t: number, tr: number?)
	mk("UIStroke", p, { Color = Color3.fromHex(hex), Thickness = t, Transparency = tr or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
end

local oldNav = root:FindFirstChild("NavBar")
if oldNav then oldNav:Destroy() end

local nav = mk("ScrollingFrame", root, {
	Name = "NavBar", Size = UDim2.new(1, -64, 0, 38), Position = UDim2.fromOffset(32, 134),
	BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0,
	ScrollingDirection = Enum.ScrollingDirection.X, CanvasSize = UDim2.fromOffset(0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.X, ClipsDescendants = true,
})
mk("UIListLayout", nav, { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder })

local tabs = {
	{ "HOME", "HOME", 86 },
	{ "MYPLAYER", "MYPLAYER", 112 },
	{ "PLAY", "PLAY", 82 },
	{ "STORE", "STORE", 88 },
	{ "SEASON", "SEASON PASS", 124 },
	{ "SETTINGS", "SETTINGS", 104 },
}
for i, t in ipairs(tabs) do
	local on = (i == 1)
	local b = mk("TextButton", nav, {
		Name = "Tab_" .. t[1], Size = UDim2.fromOffset(t[3], 34),
		BackgroundColor3 = Color3.fromHex(on and "#FFFFFF" or "#121824"), BackgroundTransparency = on and 0 or 0.14,
		Font = Enum.Font.GothamBlack, TextSize = 11, TextColor3 = Color3.fromHex(on and "#090D16" or "#E2E8F0"),
		Text = t[2], AutoButtonColor = false, LayoutOrder = i,
	})
	corner(b, 17); stroke(b, on and "#FFFFFF" or "#263145", 1.1, on and 0 or 0.18)
end

local views = root:FindFirstChild("Views") or mk("Frame", root, { Name = "Views", BackgroundTransparency = 1 })
;(views :: Frame).Position = UDim2.fromOffset(32, 184)
;(views :: Frame).Size = UDim2.new(1, -64, 1, -248)
;(views :: Frame).BackgroundTransparency = 1

local oldBot = root:FindFirstChild("BottomBar")
if oldBot then oldBot:Destroy() end

local bot = mk("Frame", root, { Name = "BottomBar", Size = UDim2.new(1, -64, 0, 40), Position = UDim2.new(0, 32, 1, -16), AnchorPoint = Vector2.new(0, 1), BackgroundTransparency = 1 })

local function botPill(name: string, label: string, bgHex: string, fgHex: string, bdHex: string, w: number, x: number, dotHex: string?)
	local b = mk("TextButton", bot, {
		Name = name, Size = UDim2.fromOffset(w, 36), Position = UDim2.new(0, x, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = Color3.fromHex(bgHex), BackgroundTransparency = (bgHex == "#121824") and 0.12 or 0,
		Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = Color3.fromHex(fgHex), Text = label, AutoButtonColor = false,
	})
	corner(b, 18); stroke(b, bdHex, 1.2, 0.15)
	if dotHex then
		local d = mk("Frame", b, { Size = UDim2.fromOffset(7, 7), Position = UDim2.new(0, 12, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), BackgroundColor3 = Color3.fromHex(dotHex), BorderSizePixel = 0 })
		corner(d, 4)
	end
end

botPill("UpdateLogsBtn", "   Update Logs", "#121824", "#E2E8F0", "#263145", 116, 0, "#22C55E")
botPill("DailyRewardsBtn", "Daily Rewards", "#FACC15", "#090D16", "#FEF08A", 118, 122, nil)
botPill("CodesBtn", "   Codes", "#121824", "#FACC15", "#FACC15", 86, 246, "#FACC15")

local backBtn = mk("TextButton", bot, {
	Name = "BackBtn", Size = UDim2.fromOffset(100, 36), Position = UDim2.new(1, 0, 0.5, 0), AnchorPoint = Vector2.new(1, 0.5),
	BackgroundColor3 = Color3.fromHex("#E11D48"), Font = Enum.Font.GothamBlack, TextSize = 12, TextColor3 = Color3.fromHex("#FFFFFF"),
	Text = "BACK", AutoButtonColor = false, Visible = false,
})
corner(backBtn, 18); stroke(backBtn, "#FDA4AF", 1.1, 0.25)

local qb = root:FindFirstChild("QueueBanner")
if qb and qb:IsA("Frame") then
	qb.Position = UDim2.new(0.5, 0, 1, -64)
	qb.AnchorPoint = Vector2.new(0.5, 1)
end

print("[f17_hub 03] Patched NavBar order, full-height Views, and BottomBar.")

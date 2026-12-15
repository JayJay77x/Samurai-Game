-- 12_season_view_ui.luau
-- Edit-mode idempotent chunk: rebuilds full-viewport 2-column Root.Views.SeasonView
-- (RepHero card + 8-tier reward grid + Season 01 Challenges sidebar).

local StarterGui = game:GetService("StarterGui")
local views = StarterGui:WaitForChild("GridironUI"):WaitForChild("Root"):WaitForChild("Views")
local old = views:FindFirstChild("SeasonView")
if old then old:Destroy() end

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

local sev = mk("Frame", views, { Name = "SeasonView", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false })
local hero = mk("Frame", sev, { Name = "RepHero", Size = UDim2.new(0.66, 0, 0, 124), BackgroundColor3 = Color3.fromHex("#090E18"), BackgroundTransparency = 0.08, ClipsDescendants = true })
corner(hero, 16); stroke(hero, "#3B82F6", 1.6, 0.12)
local hbg = mk("Frame", hero, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.25, BorderSizePixel = 0 })
mk("UIGradient", hbg, { Rotation = 135, Color = ColorSequence.new(Color3.fromHex("#1E3A8A"), Color3.fromHex("#090E18")) })
mk("TextLabel", hero, { Name = "TierTitle", Size = UDim2.new(1, -36, 0, 28), Position = UDim2.fromOffset(20, 14), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 24, RichText = true, Text = "<i>ROOKIE · TIER 1</i>", TextColor3 = Color3.new(1, 1, 1), TextXAlignment = Enum.TextXAlignment.Left })
mk("TextLabel", hero, { Name = "RepCount", Size = UDim2.new(1, -36, 0, 18), Position = UDim2.fromOffset(20, 46), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = Color3.fromHex("#FACC15"), Text = "0 REP · 0W-0L", TextXAlignment = Enum.TextXAlignment.Left })
local pbg = mk("Frame", hero, { Name = "ProgressBg", Size = UDim2.new(1, -40, 0, 10), Position = UDim2.fromOffset(20, 82), BackgroundColor3 = Color3.fromHex("#1E293B"), BorderSizePixel = 0 }); corner(pbg, 5)
local pfl = mk("Frame", pbg, { Name = "ProgressFill", Size = UDim2.new(0.08, 0, 1, 0), BackgroundColor3 = Color3.fromHex("#3B82F6"), BorderSizePixel = 0 }); corner(pfl, 5)
mk("TextLabel", hero, { Name = "NextTierHint", Size = UDim2.new(1, -40, 0, 14), Position = UDim2.fromOffset(20, 98), BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = Color3.fromHex("#94A3B8"), Text = "Play Park, Quick Match, 8v8 or Ranked to climb tiers", TextXAlignment = Enum.TextXAlignment.Left })

local tl = mk("ScrollingFrame", sev, { Name = "TierList", Size = UDim2.new(0.66, 0, 1, -136), Position = UDim2.fromOffset(0, 134), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.fromOffset(0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y })
mk("UIPadding", tl, { PaddingTop = UDim.new(0, 3), PaddingBottom = UDim.new(0, 6), PaddingLeft = UDim.new(0, 3), PaddingRight = UDim.new(0, 6) })
mk("UIGridLayout", tl, { CellSize = UDim2.new(0.236, 0, 0, 142), CellPadding = UDim2.new(0.018, 0, 0, 10), SortOrder = Enum.SortOrder.LayoutOrder })
for i, rw in ipairs({
	{ 1, "TIER 1", "GD Starter Tee", "#22C55E", true }, { 5, "TIER 5", "500 GD Coins", "#FACC15", false },
	{ 10, "TIER 10", "Night Turf Gloves", "#3B82F6", false }, { 15, "TIER 15", "750 GD Coins", "#FACC15", false },
	{ 20, "TIER 20", "Turf Cleats Pack", "#F97316", false }, { 25, "TIER 25", "Pro Visor Pack", "#A855F7", false },
	{ 35, "TIER 35", "1,500 GD Coins", "#FACC15", false }, { 50, "TIER 50", "All-Star Crown", "#F43F5E", false },
}) do
	local tc = mk("Frame", tl, { Name = "TierCard_" .. rw[1], BackgroundColor3 = Color3.fromHex("#0D1320"), BackgroundTransparency = 0.08, LayoutOrder = i })
	tc:SetAttribute("MinTier", rw[1])
	corner(tc, 14); stroke(tc, rw[4], 1.3, 0.2)
	mk("TextLabel", tc, { Size = UDim2.new(1, -20, 0, 16), Position = UDim2.fromOffset(12, 12), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 11, TextColor3 = Color3.fromHex(rw[4]), Text = rw[2], TextXAlignment = Enum.TextXAlignment.Left })
	mk("TextLabel", tc, { Size = UDim2.new(1, -20, 0, 48), Position = UDim2.fromOffset(12, 36), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 13, TextWrapped = true, TextColor3 = Color3.fromHex("#F8FAFC"), Text = rw[3], TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top })
	local stp = mk("TextButton", tc, { Name = "UnlockPill", Size = UDim2.new(1, -20, 0, 22), Position = UDim2.new(0, 10, 1, -10), AnchorPoint = Vector2.new(0, 1), BackgroundColor3 = Color3.fromHex(rw[5] and "#22C55E" or "#151D2E"), Font = Enum.Font.GothamBlack, TextSize = 9, TextColor3 = Color3.fromHex(rw[5] and "#052E16" or "#94A3B8"), Text = rw[5] and "CLAIM" or "LOCKED", AutoButtonColor = false })
	corner(stp, 11)
end

local sov = mk("Frame", sev, { Name = "SeasonOverviewCard", Size = UDim2.new(0.32, 0, 1, 0), Position = UDim2.new(0.68, 0, 0, 0), BackgroundColor3 = Color3.fromHex("#090E18"), BackgroundTransparency = 0.1 })
corner(sov, 16); stroke(sov, "#2A354D", 1.3, 0.12)
mk("TextLabel", sov, { Size = UDim2.new(1, -32, 0, 16), Position = UDim2.fromOffset(18, 16), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Color3.fromHex("#FACC15"), Text = "SEASON 01 · CHALLENGES", TextXAlignment = Enum.TextXAlignment.Left })
for idx, ch in ipairs({ { "Win 3 Park Games", "+250 REP", 0.25, "#22C55E" }, { "Score 5 Touchdowns", "+400 REP", 0.4, "#3B82F6" }, { "Complete 1 Main Match", "+300 REP", 0.1, "#A855F7" } }) do
	local cf = mk("Frame", sov, { Size = UDim2.new(1, -32, 0, 56), Position = UDim2.fromOffset(16, 42 + (idx - 1) * 66), BackgroundColor3 = Color3.fromHex("#111726"), BackgroundTransparency = 0.22 })
	corner(cf, 12)
	mk("TextLabel", cf, { Size = UDim2.new(0.68, 0, 0, 18), Position = UDim2.fromOffset(12, 8), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = Color3.fromHex("#F8FAFC"), Text = ch[1], TextXAlignment = Enum.TextXAlignment.Left })
	mk("TextLabel", cf, { Size = UDim2.new(0.3, 0, 0, 18), Position = UDim2.new(1, -12, 0, 8), AnchorPoint = Vector2.new(1, 0), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 10, TextColor3 = Color3.fromHex(ch[4]), Text = ch[2], TextXAlignment = Enum.TextXAlignment.Right })
	local bar = mk("Frame", cf, { Size = UDim2.new(1, -24, 0, 6), Position = UDim2.fromOffset(12, 36), BackgroundColor3 = Color3.fromHex("#1E293B"), BorderSizePixel = 0 }); corner(bar, 3)
	local fl = mk("Frame", bar, { Size = UDim2.new(ch[3], 0, 1, 0), BackgroundColor3 = Color3.fromHex(ch[4]), BorderSizePixel = 0 }); corner(fl, 3)
end

print("[f17_screens 12] Rebuilt SeasonView.")

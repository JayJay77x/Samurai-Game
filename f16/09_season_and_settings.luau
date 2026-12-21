-- 09_season_and_settings.luau
-- Edit-mode idempotent chunk: builds SeasonView (REP track) and SettingsView.

local StarterGui = game:GetService("StarterGui")
local views = StarterGui:WaitForChild("GridironUI"):WaitForChild("Root"):WaitForChild("Views")
for _, n in ipairs({ "SeasonView", "SettingsView" }) do
	local old = views:FindFirstChild(n)
	if old then old:Destroy() end
end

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
local hero = mk("Frame", sev, { Name = "RepHero", Size = UDim2.new(0.68, 0, 0, 128), BackgroundColor3 = Color3.fromHex("#0A0E17"), BackgroundTransparency = 0.12 })
corner(hero, 16); stroke(hero, "#3B82F6", 1.5, 0.15)
mk("TextLabel", hero, { Name = "TierTitle", Size = UDim2.new(1, -32, 0, 28), Position = UDim2.fromOffset(18, 16), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 24, RichText = true, Text = "<i>ROOKIE · TIER 1</i>", TextColor3 = Color3.fromHex("#FFFFFF"), TextXAlignment = Enum.TextXAlignment.Left })
mk("TextLabel", hero, { Name = "RepCount", Size = UDim2.new(1, -32, 0, 18), Position = UDim2.fromOffset(18, 48), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = Color3.fromHex("#FACC15"), Text = "0 REP · 0 WINS", TextXAlignment = Enum.TextXAlignment.Left })
local bg = mk("Frame", hero, { Name = "ProgressBg", Size = UDim2.new(1, -36, 0, 10), Position = UDim2.fromOffset(18, 84), BackgroundColor3 = Color3.fromHex("#1E293B"), BorderSizePixel = 0 })
corner(bg, 5)
local fl = mk("Frame", bg, { Name = "ProgressFill", Size = UDim2.new(0.12, 0, 1, 0), BackgroundColor3 = Color3.fromHex("#3B82F6"), BorderSizePixel = 0 })
corner(fl, 5)

local tl = mk("Frame", sev, { Name = "TierList", Size = UDim2.new(0.68, 0, 1, -142), Position = UDim2.fromOffset(0, 140), BackgroundTransparency = 1 })
mk("UIGridLayout", tl, { CellSize = UDim2.fromOffset(142, 140), CellPadding = UDim2.fromOffset(10, 10) })
for i, rw in ipairs({ { "TIER 1", "GD Starter Tee", "#22C55E" }, { "TIER 5", "500 GD Coins", "#FACC15" }, { "TIER 10", "Night Turf Gloves", "#3B82F6" }, { "TIER 25", "Pro Visor Pack", "#A855F7" }, { "TIER 50", "All-Star Crown", "#F43F5E" } }) do
	local tc = mk("Frame", tl, { BackgroundColor3 = Color3.fromHex("#0D121C"), BackgroundTransparency = 0.14, LayoutOrder = i })
	corner(tc, 14); stroke(tc, rw[3], 1.2, 0.25)
	mk("TextLabel", tc, { Size = UDim2.new(1, -16, 0, 16), Position = UDim2.fromOffset(10, 12), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 11, TextColor3 = Color3.fromHex(rw[3]), Text = rw[1], TextXAlignment = Enum.TextXAlignment.Left })
	mk("TextLabel", tc, { Size = UDim2.new(1, -16, 0, 52), Position = UDim2.fromOffset(10, 38), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 14, TextWrapped = true, TextColor3 = Color3.fromHex("#F8FAFC"), Text = rw[2], TextXAlignment = Enum.TextXAlignment.Left })
end

local setv = mk("Frame", views, { Name = "SettingsView", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false })
local sc = mk("Frame", setv, { Name = "SettingsCard", Size = UDim2.new(0.52, 0, 0, 286), BackgroundColor3 = Color3.fromHex("#0A0E17"), BackgroundTransparency = 0.12 })
corner(sc, 16); stroke(sc, "#293347", 1.2, 0.15)
mk("UIListLayout", sc, { Padding = UDim.new(0, 10) })
mk("UIPadding", sc, { PaddingTop = UDim.new(0, 16), PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 16) })

for i, opt in ipairs({ { "ShowFieldsHUD", "Show Park Fields List", true }, { "StadiumAudio", "Stadium Ambience & SFX", true }, { "AutoRotateStage", "Auto-Rotate Showcase Rig", false }, { "LowLatencyUI", "Reduced Motion UI", false } }) do
	local r = mk("Frame", sc, { Name = "Opt_" .. opt[1], Size = UDim2.new(1, 0, 0, 52), BackgroundColor3 = Color3.fromHex("#111726"), BackgroundTransparency = 0.25, LayoutOrder = i })
	corner(r, 12)
	mk("TextLabel", r, { Size = UDim2.new(1, -96, 1, 0), Position = UDim2.fromOffset(14, 0), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = Color3.fromHex("#F8FAFC"), Text = opt[2], TextXAlignment = Enum.TextXAlignment.Left })
	local tb = mk("TextButton", r, { Name = "ToggleBtn", Size = UDim2.fromOffset(64, 28), Position = UDim2.new(1, -12, 0.5, 0), AnchorPoint = Vector2.new(1, 0.5), BackgroundColor3 = Color3.fromHex(opt[3] and "#22C55E" or "#334155"), Font = Enum.Font.GothamBlack, TextSize = 11, TextColor3 = Color3.fromHex(opt[3] and "#052E16" or "#CBD5E1"), Text = opt[3] and "ON" or "OFF", AutoButtonColor = false })
	corner(tb, 14)
end

print("[GridironUI 09] Built SeasonView and SettingsView.")

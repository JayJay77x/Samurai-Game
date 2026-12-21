-- 04_hub_view.luau
-- Edit-mode idempotent chunk: builds HubView (2x2 clean editorial cards, zero blocky clones +
-- wide non-truncating ActiveBuildCard) transparently over Workspace.GridironShowcaseStage.

local StarterGui = game:GetService("StarterGui")
local views = StarterGui:WaitForChild("GridironUI"):WaitForChild("Root"):WaitForChild("Views")
local old = views:FindFirstChild("HubView")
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

local hub = mk("Frame", views, { Name = "HubView", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = true })
local grid = mk("Frame", hub, { Name = "CardGrid", Size = UDim2.new(0.53, 0, 1, 0), BackgroundTransparency = 1 })
mk("UIGridLayout", grid, { CellSize = UDim2.new(0.485, 0, 0.48, 0), CellPadding = UDim2.new(0.03, 0, 0.04, 0), SortOrder = Enum.SortOrder.LayoutOrder })

local cards = {
	{ "PlayNowCard", "#22C55E", "LIVE · PLAY NOW", "PLAY NOW", "Park 2v2, Quick Match, 8v8 & Ranked.", "#14532D", "#0A192F", "#FFFFFF", 2, "GD", "PLAY" },
	{ "MyPlayerCard", "#FACC15", "BUILD CREATOR", "MYPLAYER", "Make a build, tune ratings, or switch.", "#713F12", "#18130B", "#293347", 1.2, "99", nil },
	{ "StoreCard", "#F43F5E", "NEW TODAY", "STORE", "GD gear, jerseys, free drops & packs.", "#4C1D24", "#130F17", "#293347", 1.2, "24", nil },
	{ "SeasonPassCard", "#3B82F6", "TIER 1 / 50", "SEASON PASS", "Play games, earn REP, unlock rewards.", "#1E3A8A", "#0B1120", "#293347", 1.2, "01", nil },
}

for i, c in ipairs(cards) do
	local card = mk("TextButton", grid, {
		Name = c[1], BackgroundColor3 = Color3.fromHex("#0D121C"), BackgroundTransparency = 0.08,
		Text = "", AutoButtonColor = false, ClipsDescendants = true, LayoutOrder = i,
	})
	corner(card, 16); stroke(card, c[8], c[9], 0.05)

	local bg = mk("Frame", card, { Name = "Backdrop", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromHex("#FFFFFF"), BackgroundTransparency = 0.14, BorderSizePixel = 0, ZIndex = 1 })
	mk("UIGradient", bg, { Rotation = 135, Color = ColorSequence.new(Color3.fromHex(c[6]), Color3.fromHex(c[7])) })

	local scrim = mk("Frame", card, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromHex("#05080F"), BorderSizePixel = 0, ZIndex = 2 })
	mk("UIGradient", scrim, { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.72), NumberSequenceKeypoint.new(1, 0.12) }) })

	mk("TextLabel", card, { Size = UDim2.fromScale(1, 1), Position = UDim2.fromOffset(8, -8), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 104, RichText = true, Text = "<i>" .. c[10] .. "</i>", TextColor3 = Color3.fromHex("#FACC15"), TextTransparency = 0.86, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 2 })

	local pill = mk("Frame", card, { Name = "StatusPill", Size = UDim2.fromOffset(128, 22), Position = UDim2.fromOffset(14, 14), BackgroundColor3 = Color3.fromHex("#090D16"), BackgroundTransparency = 0.25, ZIndex = 4 })
	corner(pill, 11)
	local dot = mk("Frame", pill, { Size = UDim2.fromOffset(7, 7), Position = UDim2.new(0, 9, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), BackgroundColor3 = Color3.fromHex(c[2]), BorderSizePixel = 0 })
	corner(dot, 4)
	mk("TextLabel", pill, { Size = UDim2.new(1, -22, 1, 0), Position = UDim2.fromOffset(20, 0), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = Color3.fromHex("#E2E8F0"), Text = c[3], TextXAlignment = Enum.TextXAlignment.Left })

	mk("TextLabel", card, { Name = "Title", Size = UDim2.new(1, -104, 0, 28), Position = UDim2.new(0, 16, 1, -56), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 24, RichText = true, Text = "<i>" .. c[4] .. "</i>", TextColor3 = Color3.fromHex("#FFFFFF"), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4 })
	mk("TextLabel", card, { Name = "Subtitle", Size = UDim2.new(1, -104, 0, 18), Position = UDim2.new(0, 16, 1, -26), BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = Color3.fromHex("#CBD5E1"), Text = c[5], TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4 })

	if c[11] then
		local cta = mk("TextButton", card, { Name = "ActionBtn", Size = UDim2.fromOffset(82, 34), Position = UDim2.new(1, -14, 1, -14), AnchorPoint = Vector2.new(1, 1), BackgroundColor3 = Color3.fromHex("#22C55E"), Font = Enum.Font.GothamBlack, TextSize = 13, RichText = true, Text = "<i>" .. c[11] .. "</i>", TextColor3 = Color3.fromHex("#052E16"), AutoButtonColor = false, ZIndex = 5 })
		corner(cta, 17)
	end
end

-- Wide ActiveBuildCard (zero truncation on ROUTE RUNNER / TEAM CAPTAIN)
local ac = mk("Frame", hub, { Name = "ActiveBuildCard", Size = UDim2.new(0.43, 0, 0, 86), Position = UDim2.new(1, 0, 1, 0), AnchorPoint = Vector2.new(1, 1), BackgroundColor3 = Color3.fromHex("#0A0E17"), BackgroundTransparency = 0.14 })
corner(ac, 18); stroke(ac, "#2A3448", 1.2, 0.15)

local ring = mk("Frame", ac, { Name = "OVRCircle", Size = UDim2.fromOffset(56, 56), Position = UDim2.new(0, 14, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), BackgroundColor3 = Color3.fromHex("#FACC15") })
corner(ring, 28)
mk("TextLabel", ring, { Name = "OVRNum", Size = UDim2.new(1, 0, 0, 28), Position = UDim2.fromOffset(0, 8), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 22, TextColor3 = Color3.fromHex("#090D16"), Text = "79" })
mk("TextLabel", ring, { Size = UDim2.new(1, 0, 0, 12), Position = UDim2.fromOffset(0, 36), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 9, TextColor3 = Color3.fromHex("#1E293B"), Text = "OVR" })

mk("TextLabel", ac, { Size = UDim2.new(1, -172, 0, 14), Position = UDim2.fromOffset(82, 14), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = Color3.fromHex("#FACC15"), Text = "ACTIVE BUILD · SLOT 1", TextXAlignment = Enum.TextXAlignment.Left })
mk("TextLabel", ac, { Name = "BuildTitle", Size = UDim2.new(1, -172, 0, 24), Position = UDim2.fromOffset(82, 30), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 17, RichText = true, Text = "<i>TEAM CAPTAIN</i>", TextColor3 = Color3.fromHex("#FFFFFF"), TextXAlignment = Enum.TextXAlignment.Left })
mk("TextLabel", ac, { Name = "BuildMeta", Size = UDim2.new(1, -172, 0, 16), Position = UDim2.fromOffset(82, 54), BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = Color3.fromHex("#94A3B8"), Text = "QB · 6'0\" · 195 lbs", TextXAlignment = Enum.TextXAlignment.Left })

local sw = mk("TextButton", ac, { Name = "SwitchBtn", Size = UDim2.fromOffset(76, 34), Position = UDim2.new(1, -14, 0.5, 0), AnchorPoint = Vector2.new(1, 0.5), BackgroundColor3 = Color3.fromHex("#1E2534"), Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = Color3.fromHex("#F8FAFC"), Text = "Switch", AutoButtonColor = false })
corner(sw, 17); stroke(sw, "#3B4761", 1, 0.2)

print("[GridironUI 04] Built HubView.")

-- f17_hub/04_hub_cards_base.luau
-- Idempotent patch on top of f16: rebuilds HubView.CardGrid with 2x2 editorial sports cards,
-- top accent bars, diagonal spotlight beams, status pills, and crisp custom geometric icons.

local StarterGui = game:GetService("StarterGui")
local views = StarterGui:WaitForChild("GridironUI"):WaitForChild("Root"):WaitForChild("Views")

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

local hub = views:FindFirstChild("HubView")
if not hub then hub = mk("Frame", views, { Name = "HubView", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = true }) end
local oldGrid = hub:FindFirstChild("CardGrid")
if oldGrid then oldGrid:Destroy() end

local function addIconBadge(parent: Instance, kind: string, hex: string)
	local box = mk("Frame", parent, { Name = "IconBadge", Size = UDim2.fromOffset(30, 30), Position = UDim2.new(1, -14, 0, 14), AnchorPoint = Vector2.new(1, 0), BackgroundColor3 = Color3.fromHex("#090D16"), BackgroundTransparency = 0.2, ZIndex = 5 })
	corner(box, 9); stroke(box, hex, 1.3, 0.2)
	if kind == "PLAY" then
		corner(mk("Frame", box, { Size = UDim2.fromOffset(12, 12), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Rotation = 45, BackgroundColor3 = Color3.fromHex(hex), BorderSizePixel = 0 }), 3)
		mk("Frame", box, { Size = UDim2.fromOffset(10, 2), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.fromHex("#090D16"), BorderSizePixel = 0 })
	elseif kind == "PLAYER" then
		corner(mk("Frame", box, { Size = UDim2.fromOffset(8, 8), Position = UDim2.new(0.5, 0, 0, 6), AnchorPoint = Vector2.new(0.5, 0), BackgroundColor3 = Color3.fromHex(hex), BorderSizePixel = 0 }), 4)
		corner(mk("Frame", box, { Size = UDim2.fromOffset(14, 8), Position = UDim2.new(0.5, 0, 1, -6), AnchorPoint = Vector2.new(0.5, 1), BackgroundColor3 = Color3.fromHex(hex), BorderSizePixel = 0 }), 4)
	elseif kind == "STORE" then
		corner(mk("Frame", box, { Size = UDim2.fromOffset(14, 12), Position = UDim2.new(0.5, 0, 1, -6), AnchorPoint = Vector2.new(0.5, 1), BackgroundColor3 = Color3.fromHex(hex), BorderSizePixel = 0 }), 3)
		local h = mk("Frame", box, { Size = UDim2.fromOffset(8, 5), Position = UDim2.new(0.5, 0, 0, 7), AnchorPoint = Vector2.new(0.5, 0), BackgroundTransparency = 1 })
		corner(h, 3); stroke(h, hex, 1.8, 0)
	else
		local sh = mk("Frame", box, { Size = UDim2.fromOffset(14, 15), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.fromHex(hex), BorderSizePixel = 0 })
		corner(sh, 4)
		mk("Frame", sh, { Size = UDim2.new(0.7, 0, 0, 2), Position = UDim2.fromScale(0.5, 0.45), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.fromHex("#090D16"), BorderSizePixel = 0 })
	end
end

local grid = mk("Frame", hub, { Name = "CardGrid", Size = UDim2.new(0.54, 0, 1, 0), BackgroundTransparency = 1 })
mk("UIGridLayout", grid, { CellSize = UDim2.new(0.486, 0, 0.482, 0), CellPadding = UDim2.new(0.028, 0, 0.036, 0), SortOrder = Enum.SortOrder.LayoutOrder })

local cards = {
	{ "PlayNowCard", "#22C55E", "LIVE · PLAY NOW", "PLAY NOW", "Park 2v2, Quick Match, 8v8 & Ranked.", "#14532D", "#081426", "#22C55E", 1.8, "PLAY", "PLAY" },
	{ "MyPlayerCard", "#FACC15", "BUILD CREATOR", "MYPLAYER", "Make a build, tune ratings, or switch.", "#78350F", "#120F16", "#475569", 1.2, "PLAYER", nil },
	{ "StoreCard", "#F43F5E", "NEW TODAY", "STORE", "GD gear, jerseys, free drops & packs.", "#7F1D1D", "#120D19", "#475569", 1.2, "STORE", nil },
	{ "SeasonPassCard", "#3B82F6", "TIER 1 / 50", "SEASON PASS", "Play games, earn REP, unlock rewards.", "#1E3A8A", "#091022", "#475569", 1.2, "SEASON", nil },
}

for i, c in ipairs(cards) do
	local card = mk("TextButton", grid, { Name = c[1], BackgroundColor3 = Color3.fromHex("#0B101C"), BackgroundTransparency = 0.04, Text = "", AutoButtonColor = false, ClipsDescendants = true, LayoutOrder = i })
	corner(card, 16); stroke(card, c[8], c[9], 0.1)

	local bg = mk("Frame", card, { Name = "Backdrop", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromHex("#FFFFFF"), BackgroundTransparency = 0.08, BorderSizePixel = 0, ZIndex = 1 })
	corner(bg, 16)
	mk("UIGradient", bg, { Rotation = 135, Color = ColorSequence.new(Color3.fromHex(c[6]), Color3.fromHex(c[7])) })
	local accent = mk("Frame", card, { Name = "TopAccent", Size = UDim2.new(1, -36, 0, 3), Position = UDim2.new(0.5, 0, 0, 2), AnchorPoint = Vector2.new(0.5, 0), BackgroundColor3 = Color3.fromHex(c[2]), BorderSizePixel = 0, ZIndex = 6 })
	corner(accent, 2)

	local beam = mk("Frame", card, { Size = UDim2.new(0.45, 0, 1.5, 0), Position = UDim2.fromScale(0.62, -0.2), Rotation = 18, BackgroundColor3 = Color3.fromHex(c[2]), BackgroundTransparency = 0.9, BorderSizePixel = 0, ZIndex = 1 })
	mk("UIGradient", beam, { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(1, 1) }) })

	local scrim = mk("Frame", card, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromHex("#04070E"), BorderSizePixel = 0, ZIndex = 3 })
	mk("UIGradient", scrim, { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.85), NumberSequenceKeypoint.new(0.55, 0.45), NumberSequenceKeypoint.new(1, 0.06) }) })

	local pill = mk("Frame", card, { Name = "StatusPill", Size = UDim2.fromOffset(124, 24), Position = UDim2.fromOffset(14, 14), BackgroundColor3 = Color3.fromHex("#070B14"), BackgroundTransparency = 0.18, ZIndex = 5 })
	corner(pill, 12); stroke(pill, c[2], 1, 0.55)
	corner(mk("Frame", pill, { Size = UDim2.fromOffset(7, 7), Position = UDim2.new(0, 9, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), BackgroundColor3 = Color3.fromHex(c[2]), BorderSizePixel = 0 }), 4)
	mk("TextLabel", pill, { Size = UDim2.new(1, -22, 1, 0), Position = UDim2.fromOffset(20, 0), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 9, TextColor3 = Color3.fromHex("#F1F5F9"), Text = c[3], TextXAlignment = Enum.TextXAlignment.Left })
	addIconBadge(card, c[10], c[2])

	local tw = c[11] and -106 or -28
	mk("TextLabel", card, { Name = "Title", Size = UDim2.new(1, tw, 0, 28), Position = UDim2.new(0, 16, 1, -56), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 24, RichText = true, Text = "<i>" .. c[4] .. "</i>", TextColor3 = Color3.fromHex("#FFFFFF"), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5 })
	mk("TextLabel", card, { Name = "Subtitle", Size = UDim2.new(1, tw, 0, 18), Position = UDim2.new(0, 16, 1, -26), BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = Color3.fromHex("#CBD5E1"), Text = c[5], TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 5 })

	if c[11] then
		local cta = mk("TextButton", card, { Name = "ActionBtn", Size = UDim2.fromOffset(82, 34), Position = UDim2.new(1, -14, 1, -14), AnchorPoint = Vector2.new(1, 1), BackgroundColor3 = Color3.fromHex("#22C55E"), Font = Enum.Font.GothamBlack, TextSize = 13, RichText = true, Text = "<i>" .. c[11] .. "</i>", TextColor3 = Color3.fromHex("#052E16"), AutoButtonColor = false, ZIndex = 6 })
		corner(cta, 17); stroke(cta, "#86EFAC", 1.2, 0.2)
	end
end

print("[f17_hub 04] Built 2x2 editorial Hub cards & custom icons.")

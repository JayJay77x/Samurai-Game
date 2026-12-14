-- f17_hub/04_hub_cards_base.luau
-- Idempotent patch on top of f16: spotless 2x2 editorial Hub cards matching the reference layout —
-- zero stray top stripes, zero diagonal streaks, uniform clean rounded borders, sleek status pills,
-- smooth bottom legibility scrim, and crisp typography.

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

local grid = mk("Frame", hub, { Name = "CardGrid", Size = UDim2.new(0.54, 0, 1, 0), BackgroundTransparency = 1 })
mk("UIGridLayout", grid, { CellSize = UDim2.new(0.486, 0, 0.482, 0), CellPadding = UDim2.new(0.028, 0, 0.036, 0), SortOrder = Enum.SortOrder.LayoutOrder })

local cards = {
	-- { name, dotHex, pillText, title, sub, gradTop, gradBot, borderHex, borderThick, borderTrans, cta }
	{ "PlayNowCard", "#22C55E", "LIVE · PLAY NOW", "PLAY NOW", "Park 2v2, Quick Match, 8v8 & Ranked.", "#14532D", "#07131D", "#FFFFFF", 2.0, 0.05, "PLAY" },
	{ "MyPlayerCard", "#FACC15", "BUILD CREATOR", "MYPLAYER", "Make a build, tune ratings, or switch.", "#5C3D12", "#121014", "#FFFFFF", 1.1, 0.84, nil },
	{ "StoreCard", "#F43F5E", "NEW TODAY", "STORE", "GD gear, jerseys, free drops & packs.", "#5F1D2B", "#140D16", "#FFFFFF", 1.1, 0.84, nil },
	{ "SeasonPassCard", "#3B82F6", "TIER 1 / 50", "SEASON PASS", "Play games, earn REP, unlock rewards.", "#172E6E", "#090F20", "#FFFFFF", 1.1, 0.84, nil },
}

for i, c in ipairs(cards) do
	local card = mk("TextButton", grid, {
		Name = c[1], BackgroundColor3 = Color3.fromHex("#0B101C"), BackgroundTransparency = 0.06,
		Text = "", AutoButtonColor = false, ClipsDescendants = true, LayoutOrder = i,
	})
	corner(card, 16); stroke(card, c[8], c[9], c[10])

	local bg = mk("Frame", card, { Name = "Backdrop", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromHex("#FFFFFF"), BackgroundTransparency = 0.08, BorderSizePixel = 0, ZIndex = 1 })
	corner(bg, 16)
	mk("UIGradient", bg, { Rotation = 135, Color = ColorSequence.new(Color3.fromHex(c[6]), Color3.fromHex(c[7])) })

	local scrim = mk("Frame", card, { Name = "Scrim", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromHex("#050811"), BorderSizePixel = 0, ZIndex = 3 })
	corner(scrim, 16)
	mk("UIGradient", scrim, {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.45, 0.82),
			NumberSequenceKeypoint.new(0.8, 0.28),
			NumberSequenceKeypoint.new(1, 0.06),
		}),
	})

	local pill = mk("Frame", card, { Name = "StatusPill", Size = UDim2.fromOffset(124, 24), Position = UDim2.fromOffset(14, 14), BackgroundColor3 = Color3.fromHex("#070B14"), BackgroundTransparency = 0.28, ZIndex = 5 })
	corner(pill, 12)
	corner(mk("Frame", pill, { Size = UDim2.fromOffset(7, 7), Position = UDim2.new(0, 9, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), BackgroundColor3 = Color3.fromHex(c[2]), BorderSizePixel = 0 }), 4)
	mk("TextLabel", pill, { Size = UDim2.new(1, -22, 1, 0), Position = UDim2.fromOffset(20, 0), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 9, TextColor3 = Color3.fromHex("#F1F5F9"), Text = c[3], TextXAlignment = Enum.TextXAlignment.Left })

	local tw = c[11] and -106 or -28
	mk("TextLabel", card, { Name = "Title", Size = UDim2.new(1, tw, 0, 28), Position = UDim2.new(0, 16, 1, -54), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 24, RichText = true, Text = "<i>" .. c[4] .. "</i>", TextColor3 = Color3.fromHex("#FFFFFF"), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5 })
	mk("TextLabel", card, { Name = "Subtitle", Size = UDim2.new(1, tw, 0, 18), Position = UDim2.new(0, 16, 1, -24), BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = Color3.fromHex("#CBD5E1"), Text = c[5], TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 5 })

	if c[11] then
		local cta = mk("TextButton", card, { Name = "ActionBtn", Size = UDim2.fromOffset(82, 34), Position = UDim2.new(1, -14, 1, -14), AnchorPoint = Vector2.new(1, 1), BackgroundColor3 = Color3.fromHex("#22C55E"), Font = Enum.Font.GothamBlack, TextSize = 13, RichText = true, Text = "<i>" .. c[11] .. "</i>", TextColor3 = Color3.fromHex("#052E16"), AutoButtonColor = false, ZIndex = 6 })
		corner(cta, 17)
	end
end

print("[f17_hub 04] Built spotless 2x2 Hub cards (zero stray stripes/streaks, uniform clean borders).")

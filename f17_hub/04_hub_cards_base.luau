-- f17_hub/04_hub_cards_base.luau
-- Idempotent patch on top of f16: clean 2x2 Home Hub cards with wrapped non-truncating subtitles,
-- zero stray top stripes/streaks, and one deliberate white focus outline on PLAY NOW.

local StarterGui = game:GetService("StarterGui")
local hub = StarterGui:WaitForChild("GridironUI"):WaitForChild("Root"):WaitForChild("Views"):WaitForChild("HubView")

local oldGrid = hub:FindFirstChild("CardGrid")
if oldGrid then oldGrid:Destroy() end

local function mk(cls: string, parent: Instance, props: { [string]: any }): any
	local inst = Instance.new(cls)
	for k, v in pairs(props) do (inst :: any)[k] = v end
	inst.Parent = parent
	return inst
end
local function corner(p: Instance, px: number) mk("UICorner", p, { CornerRadius = UDim.new(0, px) }) end
local function stroke(p: Instance, hex: string, thick: number, tr: number?)
	return mk("UIStroke", p, { Color = Color3.fromHex(hex), Thickness = thick, Transparency = tr or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
end

local grid = mk("Frame", hub, { Name = "CardGrid", Size = UDim2.new(0.54, 0, 1, 0), BackgroundTransparency = 1, ClipsDescendants = false })
mk("UIPadding", grid, { PaddingTop = UDim.new(0, 3), PaddingBottom = UDim.new(0, 3), PaddingLeft = UDim.new(0, 3), PaddingRight = UDim.new(0, 3) })
mk("UIGridLayout", grid, { CellSize = UDim2.new(0.5, -9, 0.5, -9), CellPadding = UDim2.fromOffset(18, 18), SortOrder = Enum.SortOrder.LayoutOrder })

local cards = {
	{ "PlayNowCard", "#22C55E", "LIVE · PLAY NOW", "PLAY NOW", "Park 2v2, Quick Match & Ranked.", "#1D4E6B", "#0C2D28", "#FFFFFF", 2.0, 0.04, "PLAY" },
	{ "MyPlayerCard", "#FACC15", "BUILD CREATOR", "MYPLAYER", "Make a build or switch builds.", "#6B4514", "#1A120A", "#FFFFFF", 1.1, 0.84, nil },
	{ "StoreCard", "#F43F5E", "NEW TODAY", "STORE", "GD jerseys, cleats & free drops.", "#6D2332", "#1B0F17", "#FFFFFF", 1.1, 0.84, nil },
	{ "SeasonPassCard", "#3B82F6", "TIER 1 / 50", "SEASON PASS", "Earn REP and unlock tier gear.", "#1D3B8B", "#0B132B", "#FFFFFF", 1.1, 0.84, nil },
}

for idx, c in ipairs(cards) do
	local card = mk("TextButton", grid, {
		Name = c[1], BackgroundColor3 = Color3.fromHex(c[7]), BackgroundTransparency = 0.02,
		Text = "", AutoButtonColor = false, ClipsDescendants = true, LayoutOrder = idx,
	})
	corner(card, 18)
	local st = stroke(card, c[8], c[9], c[10]); st.Name = "CardStroke"
	card:SetAttribute("AccentHex", c[2])
	card:SetAttribute("IsPrimary", idx == 1)

	local bg = mk("Frame", card, { Name = "CardBackdrop", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromHex("#FFFFFF"), BorderSizePixel = 0, ZIndex = 1 })
	corner(bg, 18)
	mk("UIGradient", bg, { Rotation = 128, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromHex(c[6])), ColorSequenceKeypoint.new(1, Color3.fromHex(c[7])) }) })

	local scrim = mk("Frame", card, { Name = "BottomScrim", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromHex("#050811"), BorderSizePixel = 0, ZIndex = 4 })
	corner(scrim, 18)
	mk("UIGradient", scrim, {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.94),
			NumberSequenceKeypoint.new(0.48, 0.62),
			NumberSequenceKeypoint.new(1, 0.08),
		}),
	})

	local pill = mk("Frame", card, { Name = "StatusPill", Size = UDim2.fromOffset(118, 22), Position = UDim2.fromOffset(14, 14), BackgroundColor3 = Color3.fromHex("#090D16"), BackgroundTransparency = 0.2, ZIndex = 6 })
	corner(pill, 11); stroke(pill, c[2], 1.1, 0.3)
	local dot = mk("Frame", pill, { Size = UDim2.fromOffset(6, 6), Position = UDim2.new(0, 9, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), BackgroundColor3 = Color3.fromHex(c[2]), BorderSizePixel = 0, ZIndex = 7 })
	corner(dot, 3)
	mk("TextLabel", pill, { Size = UDim2.new(1, -22, 1, 0), Position = UDim2.fromOffset(20, 0), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 9, TextColor3 = Color3.fromHex("#F8FAFC"), Text = c[3], TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 7 })

	local hasCta = c[11] ~= nil
	mk("TextLabel", card, {
		Name = "Title", Size = UDim2.new(1, hasCta and -98 or -28, 0, 30),
		Position = UDim2.new(0, 16, 1, -68), BackgroundTransparency = 1,
		Font = Enum.Font.GothamBlack, TextSize = 23, TextScaled = false, RichText = true,
		Text = "<i>" .. c[4] .. "</i>", TextColor3 = Color3.fromHex("#FFFFFF"),
		TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6,
	})
	mk("TextLabel", card, {
		Name = "Sub", Size = UDim2.new(1, hasCta and -98 or -28, 0, 30),
		Position = UDim2.new(0, 16, 1, -38), BackgroundTransparency = 1,
		Font = Enum.Font.GothamMedium, TextSize = 11, TextWrapped = true,
		Text = c[5], TextColor3 = Color3.fromHex("#CBD5E1"),
		TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 6,
	})

	if hasCta then
		local cta = mk("TextButton", card, {
			Name = "ActionBtn", Size = UDim2.fromOffset(72, 32), Position = UDim2.new(1, -14, 1, -14), AnchorPoint = Vector2.new(1, 1),
			BackgroundColor3 = Color3.fromHex("#22C55E"), Font = Enum.Font.GothamBlack, TextSize = 12,
			TextColor3 = Color3.fromHex("#052E16"), Text = c[11], AutoButtonColor = false, ZIndex = 7,
		})
		corner(cta, 16)
	end
end

print("[f17_hub 04] Rebuilt Home cards (wrapped non-truncating subtitles, single white focus outline).")

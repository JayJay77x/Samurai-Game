-- f17_hub/04_hub_cards_base.luau
-- AAA 2x2 Home Hub cards: layered 3-stop lighting gradients, top glass rim, hover scale,
-- crisp 4-stop contrast scrim, wrapped non-truncating subtitles, and single white PLAY NOW focus border.

local hub = game:GetService("StarterGui"):WaitForChild("GridironUI"):WaitForChild("Root"):WaitForChild("Views"):WaitForChild("HubView")
local oldGrid = hub:FindFirstChild("CardGrid"); if oldGrid then oldGrid:Destroy() end

local C3, U2, UO, V2 = Color3.fromHex, UDim2.new, UDim2.fromOffset, Vector2.new
local function mk(cls: string, p: Instance, pr: { [string]: any }): any
	local i = Instance.new(cls); for k, v in pairs(pr) do (i :: any)[k] = v end; i.Parent = p; return i
end
local function corner(p: Instance, px: number) mk("UICorner", p, { CornerRadius = UDim.new(0, px) }) end
local function stroke(p: Instance, hex: string, t: number, tr: number?)
	return mk("UIStroke", p, { Color = C3(hex), Thickness = t, Transparency = tr or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
end

local grid = mk("Frame", hub, { Name = "CardGrid", Size = U2(0.54, 0, 1, 0), BackgroundTransparency = 1, ClipsDescendants = false })
mk("UIPadding", grid, { PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4), PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4) })
mk("UIGridLayout", grid, { Name = "GridLayout", CellSize = U2(0.5, -9, 0.5, -9), CellPadding = UO(18, 18), SortOrder = Enum.SortOrder.LayoutOrder })

local cards = {
	{ "PlayNowCard", "#22C55E", "LIVE · PLAY NOW", "PLAY NOW", "Park 2v2, Quick Match & Ranked.", "#14532D", "#0F291E", "#070A10", "#FFFFFF", 2.0, 0.04, "PLAY" },
	{ "MyPlayerCard", "#FACC15", "BUILD CREATOR", "MYPLAYER", "Make a build or switch builds.", "#713F12", "#2D1C0B", "#0B0F17", "#334155", 1.15, 0.25, nil },
	{ "StoreCard", "#FACC15", "NEW TODAY", "STORE", "GD jerseys, cleats & free drops.", "#3F1D2B", "#1F131B", "#0B0F17", "#334155", 1.15, 0.25, nil },
	{ "SeasonPassCard", "#22C55E", "TIER 1 / 50", "SEASON PASS", "Earn REP and unlock tier gear.", "#172554", "#111A30", "#0B0F17", "#334155", 1.15, 0.25, nil },
}

for idx, c in ipairs(cards) do
	local card = mk("TextButton", grid, {
		Name = c[1], BackgroundColor3 = C3(c[8]), BackgroundTransparency = 0.02,
		Text = "", AutoButtonColor = false, ClipsDescendants = true, LayoutOrder = idx,
	})
	corner(card, 18)
	local st = stroke(card, c[9], c[10], c[11]); st.Name = "CardStroke"
	mk("UIScale", card, { Name = "HoverScale", Scale = 1 })
	card:SetAttribute("AccentHex", c[2])
	card:SetAttribute("IsPrimary", idx == 1)

	local bg = mk("Frame", card, { Name = "CardBackdrop", Size = UDim2.fromScale(1, 1), BackgroundColor3 = C3("#FFFFFF"), BorderSizePixel = 0, ZIndex = 1 })
	corner(bg, 18)
	mk("UIGradient", bg, {
		Rotation = 132,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, C3(c[6])),
			ColorSequenceKeypoint.new(0.45, C3(c[7])),
			ColorSequenceKeypoint.new(1, C3(c[8])),
		}),
	})

	local sheen = mk("Frame", card, { Name = "TopSheen", Size = U2(1, 0, 0.42, 0), BackgroundColor3 = C3("#FFFFFF"), BorderSizePixel = 0, ZIndex = 4 })
	corner(sheen, 18)
	mk("UIGradient", sheen, {
		Rotation = 90,
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.88), NumberSequenceKeypoint.new(1, 1) }),
	})

	local scrim = mk("Frame", card, { Name = "BottomScrim", Size = UDim2.fromScale(1, 1), BackgroundColor3 = C3("#050811"), BorderSizePixel = 0, ZIndex = 5 })
	corner(scrim, 18)
	mk("UIGradient", scrim, {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.96),
			NumberSequenceKeypoint.new(0.42, 0.78),
			NumberSequenceKeypoint.new(0.72, 0.34),
			NumberSequenceKeypoint.new(1, 0.04),
		}),
	})

	local pill = mk("Frame", card, { Name = "StatusPill", Size = UO(116, 22), Position = UO(12, 12), BackgroundColor3 = C3("#090D16"), BackgroundTransparency = 0.16, ZIndex = 7 })
	corner(pill, 11); stroke(pill, c[2], 1.15, 0.25)
	local dot = mk("Frame", pill, { Size = UO(6, 6), Position = U2(0, 9, 0.5, 0), AnchorPoint = V2(0, 0.5), BackgroundColor3 = C3(c[2]), BorderSizePixel = 0, ZIndex = 8 })
	corner(dot, 3)
	mk("TextLabel", pill, { Size = U2(1, -22, 1, 0), Position = UO(20, 0), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 9, TextColor3 = C3("#F8FAFC"), Text = c[3], TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 8 })

	local hasCta = c[12] ~= nil
	mk("TextLabel", card, {
		Name = "Title", Size = U2(1, hasCta and -94 or -28, 0, 28), Position = U2(0, 14, 1, -66),
		BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 23, RichText = true,
		Text = "<i>" .. c[4] .. "</i>", TextColor3 = C3("#FFFFFF"),
		TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 7,
	})
	mk("TextLabel", card, {
		Name = "Sub", Size = U2(1, hasCta and -94 or -28, 0, 30), Position = U2(0, 14, 1, -37),
		BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, TextSize = 11, TextWrapped = true,
		Text = c[5], TextColor3 = C3("#94A3B8"),
		TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 7,
	})

	if hasCta then
		local cta = mk("TextButton", card, {
			Name = "ActionBtn", Size = UO(70, 32), Position = U2(1, -12, 1, -12), AnchorPoint = V2(1, 1),
			BackgroundColor3 = C3("#22C55E"), Font = Enum.Font.GothamBlack, TextSize = 12,
			TextColor3 = C3("#052E16"), Text = c[12], AutoButtonColor = false, ZIndex = 8,
		})
		corner(cta, 16); stroke(cta, "#BBF7D0", 1.1, 0.35)
		mk("UIGradient", cta, { Rotation = 90, Color = ColorSequence.new(C3("#4ADE80"), C3("#16A34A")) })
	end
end

print("[f17_hub 04] OK")

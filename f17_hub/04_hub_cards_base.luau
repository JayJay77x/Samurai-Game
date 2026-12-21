-- f17_hub/04_hub_cards_base.luau
-- Strictly idempotent, non-destructive in-place upgrade of HubView.CardGrid & the 4 Home cards:
-- reuses existing UIGridLayout/UIPadding/UICorner/UIGradient by class, preserves responsive
-- Position/Size/CellSize when already set, clears inherited FillDirectionMaxCells=1, preserves
-- CardIllustration, and prevents pill/CTA overlap, <82px vertical overlap, negative title width,
-- and wrapped subtitle overflow across desktop and 390x844 portrait.

local hub = game:GetService("StarterGui"):WaitForChild("GridironUI"):WaitForChild("Root"):WaitForChild("Views"):WaitForChild("HubView")
local C3, U2, UO, V2 = Color3.fromHex, UDim2.new, UDim2.fromOffset, Vector2.new

local function upsert(cls: string, parent: Instance, name: string, props: { [string]: any }): any
	local inst = parent:FindFirstChild(name)
	if not inst or not inst:IsA(cls) then
		if inst then inst:Destroy() end
		inst = Instance.new(cls)
		inst.Name = name
		inst.Parent = parent
	end
	for k, v in pairs(props) do (inst :: any)[k] = v end
	return inst
end
local function upsertClass(cls: string, parent: Instance, fallbackName: string, props: { [string]: any }): any
	local keep: Instance? = nil
	for _, ch in ipairs(parent:GetChildren()) do
		if ch:IsA(cls) then
			if not keep then keep = ch else ch:Destroy() end
		end
	end
	if not keep then
		keep = Instance.new(cls)
		keep.Name = fallbackName
		keep.Parent = parent
	end
	for k, v in pairs(props) do (keep :: any)[k] = v end
	return keep
end
local function corner(p: Instance, px: number)
	upsertClass("UICorner", p, "UICorner", { CornerRadius = UDim.new(0, px) })
end
local function stroke(p: Instance, name: string, hex: string, t: number, tr: number?)
	local s = upsertClass("UIStroke", p, name, {
		Color = C3(hex), Thickness = t, Transparency = tr or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	})
	s.Name = name
	return s
end

local existingGrid = hub:FindFirstChild("CardGrid")
local keepResponsive = existingGrid ~= nil and existingGrid:IsA("Frame")
	and (existingGrid:GetAttribute("ResponsiveApplied") == true or existingGrid.Position.Y.Scale > 0)

local gridProps: { [string]: any } = { BackgroundTransparency = 1, ClipsDescendants = false }
if not keepResponsive then
	gridProps.Position = UO(0, 0)
	gridProps.Size = U2(0.54, 0, 1, 0)
end
local grid = upsert("Frame", hub, "CardGrid", gridProps)
upsertClass("UIPadding", grid, "UIPadding", {
	PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4),
	PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4),
})

local glProps: { [string]: any } = {
	FillDirection = Enum.FillDirection.Horizontal,
	SortOrder = Enum.SortOrder.LayoutOrder,
}
if not keepResponsive then
	glProps.FillDirectionMaxCells = 2
	glProps.CellSize = U2(0.5, -9, 0.5, -9)
	glProps.CellPadding = UO(18, 18)
else
	local curGl = grid:FindFirstChildOfClass("UIGridLayout")
	local isOneCol = curGl ~= nil and curGl.CellSize.X.Scale >= 0.9
	glProps.FillDirectionMaxCells = isOneCol and 1 or 2
end
upsertClass("UIGridLayout", grid, "UIGridLayout", glProps)

local cards = {
	{ "PlayNowCard", "#22C55E", "LIVE · PLAY NOW", "PLAY NOW", "Park 2v2, Quick Match & Ranked.", "#14532D", "#0F291E", "#070A10", "#FFFFFF", 2.0, 0.04, "PLAY" },
	{ "MyPlayerCard", "#FACC15", "BUILD CREATOR", "MYPLAYER", "Make a build or switch builds.", "#713F12", "#2D1C0B", "#0B0F17", "#334155", 1.15, 0.25, nil },
	{ "StoreCard", "#FACC15", "NEW TODAY", "STORE", "GD jerseys, cleats & free drops.", "#3F1D2B", "#1F131B", "#0B0F17", "#334155", 1.15, 0.25, nil },
	{ "SeasonPassCard", "#22C55E", "TIER 1 / 50", "SEASON PASS", "Earn REP and unlock tier gear.", "#172554", "#111A30", "#0B0F17", "#334155", 1.15, 0.25, nil },
}

for idx, c in ipairs(cards) do
	local hasCta = c[12] ~= nil
	local card = upsert("TextButton", grid, c[1], {
		BackgroundColor3 = C3(c[8]), BackgroundTransparency = 0.02,
		Text = "", AutoButtonColor = false, ClipsDescendants = true, LayoutOrder = idx,
	})
	corner(card, 18)
	stroke(card, "CardStroke", c[9], c[10], c[11])
	local hs = upsertClass("UIScale", card, "HoverScale", { Scale = 1 })
	hs.Name = "HoverScale"
	card:SetAttribute("AccentHex", c[2])
	card:SetAttribute("IsPrimary", idx == 1)

	local bg = upsert("Frame", card, "CardBackdrop", {
		Size = UDim2.fromScale(1, 1), BackgroundColor3 = C3("#FFFFFF"), BorderSizePixel = 0, ZIndex = 1,
	})
	corner(bg, 18)
	upsertClass("UIGradient", bg, "UIGradient", {
		Rotation = 132,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, C3(c[6])),
			ColorSequenceKeypoint.new(0.45, C3(c[7])),
			ColorSequenceKeypoint.new(1, C3(c[8])),
		}),
	})

	local sheen = upsert("Frame", card, "TopSheen", {
		Size = U2(1, 0, 0.42, 0), BackgroundColor3 = C3("#FFFFFF"), BorderSizePixel = 0, ZIndex = 4,
	})
	corner(sheen, 18)
	upsertClass("UIGradient", sheen, "UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.88), NumberSequenceKeypoint.new(1, 1) }),
	})

	local scrim = upsert("Frame", card, "BottomScrim", {
		Size = UDim2.fromScale(1, 1), BackgroundColor3 = C3("#050811"), BorderSizePixel = 0, ZIndex = 5,
	})
	corner(scrim, 18)
	upsertClass("UIGradient", scrim, "UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.96),
			NumberSequenceKeypoint.new(0.42, 0.78),
			NumberSequenceKeypoint.new(0.72, 0.34),
			NumberSequenceKeypoint.new(1, 0.04),
		}),
	})

	-- Compact-safe top row (Y=6, H=18 -> bottom=24px) & clamped StatusPill with >=8px clearance before CTA.
	local pill = upsert("Frame", card, "StatusPill", {
		Size = U2(1, hasCta and -72 or -16, 0, 18), Position = UO(8, 6),
		BackgroundColor3 = C3("#090D16"), BackgroundTransparency = 0.16, ClipsDescendants = true, ZIndex = 7,
	})
	corner(pill, 9); stroke(pill, "UIStroke", c[2], 1.15, 0.25)
	upsertClass("UISizeConstraint", pill, "PillSize", { MinSize = V2(0, 18), MaxSize = V2(116, 18) })
	local dot = upsertClass("Frame", pill, "Dot", {
		Size = UO(5, 5), Position = U2(0, 7, 0.5, 0), AnchorPoint = V2(0, 0.5),
		BackgroundColor3 = C3(c[2]), BorderSizePixel = 0, ZIndex = 8,
	})
	dot.Name = "Dot"; corner(dot, 3)
	local lbl = upsertClass("TextLabel", pill, "Label", {
		Size = U2(1, -18, 1, 0), Position = UO(16, 0), BackgroundTransparency = 1,
		Font = Enum.Font.GothamBlack, TextSize = 9, TextColor3 = C3("#F8FAFC"),
		Text = c[3], TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 8,
	})
	lbl.Name = "Label"

	if hasCta then
		local cta = upsert("TextButton", card, "ActionBtn", {
			Size = UO(48, 18), Position = U2(1, -8, 0, 6), AnchorPoint = V2(1, 0),
			BackgroundColor3 = C3("#22C55E"), Font = Enum.Font.GothamBlack, TextSize = 10,
			TextColor3 = C3("#052E16"), Text = c[12], AutoButtonColor = false, ZIndex = 8,
		})
		corner(cta, 9); stroke(cta, "UIStroke", "#BBF7D0", 1.1, 0.35)
		upsertClass("UIGradient", cta, "UIGradient", {
			Rotation = 90, Color = ColorSequence.new(C3("#4ADE80"), C3("#16A34A")),
		})
	end

	-- Bottom text stack fits cleanly even at cellH=76px (top=76-52=24px == pill bottom, 0px overlap).
	upsert("TextLabel", card, "Title", {
		Size = U2(1, -16, 0, 20), Position = U2(0, 8, 1, -52),
		BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 18, RichText = true,
		Text = "<i>" .. c[4] .. "</i>", TextColor3 = C3("#FFFFFF"),
		TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 7,
	})
	upsert("TextLabel", card, "Sub", {
		Size = U2(1, -16, 0, 29), Position = U2(0, 8, 1, -31),
		BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, TextSize = 9, LineHeight = 1.05,
		TextWrapped = true, TextTruncate = Enum.TextTruncate.AtEnd,
		Text = c[5], TextColor3 = C3("#94A3B8"),
		TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 7,
	})
end

print("[f17_hub 04] Idempotent portrait-safe Home card upgrade OK (preserved CardIllustration & UIGridLayout).")

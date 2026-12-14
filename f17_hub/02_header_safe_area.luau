-- f17_hub/02_header_safe_area.luau
-- Idempotent patch on top of f16: rebuilds SeasonTag & Header with proper top safe-area clearance
-- below Roblox CoreGui topbar, GD crest + unclipped GRIDIRON wordmark, and glassmorphic RightCluster.

local StarterGui = game:GetService("StarterGui")
local root = StarterGui:WaitForChild("GridironUI"):WaitForChild("Root") :: Frame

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

for _, n in ipairs({ "SeasonTag", "Header", "HeaderDivider" }) do
	local old = root:FindFirstChild(n)
	if old then old:Destroy() end
end

local sTag = mk("TextLabel", root, {
	Name = "SeasonTag", Size = UDim2.fromOffset(220, 18), Position = UDim2.new(0.5, 0, 0, 14), AnchorPoint = Vector2.new(0.5, 0),
	BackgroundColor3 = Color3.fromHex("#0B111E"), BackgroundTransparency = 0.25,
	Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = Color3.fromHex("#FACC15"), Text = "GRIDIRON · SEASON 01",
})
corner(sTag, 9); stroke(sTag, "#29354B", 1, 0.35)

local hdr = mk("Frame", root, { Name = "Header", Size = UDim2.new(1, -64, 0, 56), Position = UDim2.fromOffset(32, 64), BackgroundTransparency = 1 })

local brand = mk("Frame", hdr, { Name = "BrandBlock", Size = UDim2.fromOffset(192, 52), Position = UDim2.fromOffset(0, 2), BackgroundTransparency = 1 })
local crest = mk("Frame", brand, { Name = "GDCrest", Size = UDim2.fromOffset(38, 38), Position = UDim2.fromOffset(0, 6), BackgroundColor3 = Color3.fromHex("#FACC15") })
corner(crest, 10); stroke(crest, "#FEF08A", 1.2, 0.2)
mk("UIGradient", crest, { Rotation = 135, Color = ColorSequence.new(Color3.fromHex("#FDE047"), Color3.fromHex("#D97706")) })
mk("TextLabel", crest, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 16, RichText = true, Text = "<i>GD</i>", TextColor3 = Color3.fromHex("#090D16") })

mk("TextLabel", brand, { Name = "Wordmark", Size = UDim2.fromOffset(146, 26), Position = UDim2.fromOffset(48, 4), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 23, RichText = true, Text = "<i>GRIDIRON</i>", TextColor3 = Color3.fromHex("#FFFFFF"), TextXAlignment = Enum.TextXAlignment.Left })
mk("TextLabel", brand, { Name = "SubBrand", Size = UDim2.fromOffset(146, 14), Position = UDim2.fromOffset(49, 30), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 9, TextColor3 = Color3.fromHex("#FACC15"), Text = "NIGHT SERIES · PARK", TextXAlignment = Enum.TextXAlignment.Left })

mk("Frame", hdr, { Size = UDim2.fromOffset(1, 36), Position = UDim2.fromOffset(202, 10), BackgroundColor3 = Color3.fromHex("#334155"), BackgroundTransparency = 0.25, BorderSizePixel = 0 })

mk("TextLabel", hdr, { Name = "PageTitle", Size = UDim2.new(1, -616, 0, 28), Position = UDim2.fromOffset(218, 4), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 22, RichText = true, Text = "<i>WHAT ARE WE PLAYING?</i>", TextColor3 = Color3.fromHex("#FFFFFF"), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd })
mk("TextLabel", hdr, { Name = "PageSubtitle", Size = UDim2.new(1, -616, 0, 16), Position = UDim2.fromOffset(218, 32), BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = Color3.fromHex("#94A3B8"), Text = "Pick one. Your build and your squad come with you.", TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd })

local rc = mk("Frame", hdr, { Name = "RightCluster", Size = UDim2.fromOffset(392, 48), Position = UDim2.new(1, 0, 0.5, 0), AnchorPoint = Vector2.new(1, 0.5), BackgroundTransparency = 1 })
mk("UIListLayout", rc, { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder })

local function statPill(name: string, badgeHex: string, sym: string, val: string, order: number, w: number)
	local p = mk("Frame", rc, { Name = name, Size = UDim2.fromOffset(w, 34), BackgroundColor3 = Color3.fromHex("#0B101C"), BackgroundTransparency = 0.12, LayoutOrder = order })
	corner(p, 17); stroke(p, "#2B374E", 1.1, 0.15)
	local dot = mk("TextLabel", p, { Size = UDim2.fromOffset(22, 22), Position = UDim2.new(0, 6, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), BackgroundColor3 = Color3.fromHex(badgeHex), Font = Enum.Font.GothamBlack, TextSize = 11, TextColor3 = Color3.fromHex("#090D16"), Text = sym })
	corner(dot, 11)
	mk("TextLabel", p, { Name = "Value", Size = UDim2.new(1, -36, 1, 0), Position = UDim2.fromOffset(32, 0), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 13, TextColor3 = Color3.fromHex("#F8FAFC"), Text = val, TextXAlignment = Enum.TextXAlignment.Left })
end

statPill("CoinsPill", "#FACC15", "C", "1,750", 1, 98)
statPill("RepPill", "#A855F7", "R", "0", 2, 74)

local chip = mk("TextButton", rc, { Name = "ProfileChip", Size = UDim2.fromOffset(198, 42), BackgroundColor3 = Color3.fromHex("#0B101C"), BackgroundTransparency = 0.12, Text = "", AutoButtonColor = false, LayoutOrder = 3 })
corner(chip, 21); stroke(chip, "#334155", 1.2, 0.1)
mk("TextLabel", chip, { Name = "PlayerName", Size = UDim2.new(1, -54, 0, 16), Position = UDim2.fromOffset(12, 6), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 12, TextColor3 = Color3.fromHex("#FFFFFF"), Text = "PLAYER", TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd })
mk("TextLabel", chip, { Name = "RepMeta", Size = UDim2.new(1, -54, 0, 14), Position = UDim2.fromOffset(12, 22), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = Color3.fromHex("#FACC15"), Text = "ROOKIE · 0 REP", TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd })
local av = mk("ImageLabel", chip, { Name = "Avatar", Size = UDim2.fromOffset(32, 32), Position = UDim2.new(1, -5, 0.5, 0), AnchorPoint = Vector2.new(1, 0.5), BackgroundColor3 = Color3.fromHex("#1E293B"), Image = "" })
corner(av, 16); stroke(av, "#FACC15", 1.5, 0.05)

mk("Frame", root, { Name = "HeaderDivider", Size = UDim2.new(1, -64, 0, 1), Position = UDim2.fromOffset(32, 124), BackgroundColor3 = Color3.fromHex("#334155"), BackgroundTransparency = 0.45, BorderSizePixel = 0 })

print("[f17_hub 02] Patched safe-area Header & RightCluster.")

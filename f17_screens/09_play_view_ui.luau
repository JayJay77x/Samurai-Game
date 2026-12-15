-- 09_play_view_ui.luau
-- Idempotent chunk: rebuilds Root.Views.PlayView (2x2 mode cards with icon slots + QueuePanel & Live Fields).

local views = game:GetService("StarterGui"):WaitForChild("GridironUI"):WaitForChild("Root"):WaitForChild("Views")
local old = views:FindFirstChild("PlayView"); if old then old:Destroy() end

local H, U, UO, US, V2 = Color3.fromHex, UDim2.new, UDim2.fromOffset, UDim2.fromScale, Vector2.new
local FB, FBL, FR, XL, XR = Enum.Font.GothamBold, Enum.Font.GothamBlack, Enum.Font.Gotham, Enum.TextXAlignment.Left, Enum.TextXAlignment.Right
local function mk(c: string, p: Instance, pr: { [string]: any }): any local i = Instance.new(c); for k, v in pairs(pr) do (i :: any)[k] = v end; i.Parent = p; return i end
local function cr(p: Instance, n: number) mk("UICorner", p, { CornerRadius = UDim.new(0, n) }) end
local function st(p: Instance, h: string, t: number, tr: number?) mk("UIStroke", p, { Color = H(h), Thickness = t, Transparency = tr or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }) end
local function lb(p: Instance, pr: { [string]: any }) pr.BackgroundTransparency = 1; pr.TextColor3 = pr.TextColor3 or Color3.new(1, 1, 1); return mk("TextLabel", p, pr) end

local pv = mk("Frame", views, { Name = "PlayView", Size = US(1, 1), BackgroundTransparency = 1, Visible = false })
local mg = mk("Frame", pv, { Name = "ModeGrid", Size = U(0.635, 0, 1, 0), BackgroundTransparency = 1 })
mk("UIPadding", mg, { PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 2), PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 2) })
mk("UIGridLayout", mg, { CellSize = U(0.486, 0, 0.48, 0), CellPadding = U(0.028, 0, 0.04, 0), SortOrder = Enum.SortOrder.LayoutOrder })

local modes = {
	{ id = "Park", tag = "FREE ROAM · 2v2 / 3v3", dot = "#22C55E", title = "THE PARK", desc = "Walk the boardwalk plaza, shop GD drops, and hop on open courts.", top = "#14532D", bot = "#081422", cta = "ENTER PARK", bg = "#22C55E", wm = "2v2" },
	{ id = "QuickMatch", tag = "FAST QUEUE · 3v3 / 5v5", dot = "#3B82F6", title = "QUICK MATCH", desc = "Instant matchmaking into stadium turf action with your saved build.", top = "#1E3A8A", bot = "#081020", cta = "QUEUE NOW", bg = "#3B82F6", wm = "5v5" },
	{ id = "MainMatch", tag = "FULL FIELD · 8v8", dot = "#F59E0B", title = "MAIN MATCH", desc = "Full-squad 8v8 stadium games. Pick your position on the turf.", top = "#78350F", bot = "#10121B", cta = "PLAY 8v8", bg = "#FACC15", wm = "8v8" },
	{ id = "Ranked", tag = "COMPETITIVE · REP", dot = "#A855F7", title = "RANKED", desc = "Competitive 1v1 & squad play. Climb divisions and build your record.", top = "#4C1D95", bot = "#0D0F1A", cta = "QUEUE RANKED", bg = "#A855F7", wm = "REP" },
}

for i, m in ipairs(modes) do
	local c = mk("Frame", mg, { Name = "Mode_" .. m.id, BackgroundColor3 = H("#0C111C"), BackgroundTransparency = 0.06, ClipsDescendants = true, LayoutOrder = i })
	cr(c, 16); st(c, i == 1 and "#FFFFFF" or "#29344A", i == 1 and 2 or 1.2, 0.08)
	local bg = mk("Frame", c, { Size = US(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.16, BorderSizePixel = 0, ZIndex = 1 })
	mk("UIGradient", bg, { Rotation = 135, Color = ColorSequence.new(H(m.top), H(m.bot)) })
	local sc = mk("Frame", c, { Size = US(1, 1), BackgroundColor3 = H("#05080F"), BorderSizePixel = 0, ZIndex = 2 })
	mk("UIGradient", sc, { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.65), NumberSequenceKeypoint.new(1, 0.14) }) })
	lb(c, { Size = US(1, 1), Position = UO(-10, -8), Font = FBL, TextSize = 84, RichText = true, Text = "<i>" .. m.wm .. "</i>", TextColor3 = H(m.dot), TextTransparency = 0.87, TextXAlignment = XR, ZIndex = 2 })
	local pill = mk("Frame", c, { Size = UO(172, 22), Position = UO(14, 14), BackgroundColor3 = H("#090D16"), BackgroundTransparency = 0.2, ZIndex = 4 }); cr(pill, 11)
	cr(mk("Frame", pill, { Size = UO(7, 7), Position = U(0, 9, 0.5, 0), AnchorPoint = V2(0, 0.5), BackgroundColor3 = H(m.dot), BorderSizePixel = 0 }), 4)
	lb(pill, { Size = U(1, -22, 1, 0), Position = UO(20, 0), Font = FB, TextSize = 10, TextColor3 = H("#E2E8F0"), Text = m.tag, TextXAlignment = XL })
	local slot = mk("Frame", c, { Name = "IconSlot", Size = UO(38, 38), Position = U(1, -14, 0, 14), AnchorPoint = V2(1, 0), BackgroundTransparency = 1, ZIndex = 4 })
	slot:SetAttribute("IconKind", m.id); slot:SetAttribute("AccentHex", m.dot)
	lb(c, { Size = U(1, -28, 0, 28), Position = U(0, 14, 1, -104), Font = FBL, TextSize = 23, RichText = true, Text = "<i>" .. m.title .. "</i>", TextXAlignment = XL, ZIndex = 4 })
	lb(c, { Size = U(1, -28, 0, 36), Position = U(0, 14, 1, -74), Font = FR, TextSize = 11, TextWrapped = true, TextColor3 = H("#CBD5E1"), Text = m.desc, TextXAlignment = XL, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 4 })
	cr(mk("TextButton", c, { Name = "QueueBtn", Size = U(1, -28, 0, 36), Position = U(0, 14, 1, -14), AnchorPoint = V2(0, 1), BackgroundColor3 = H(m.bg), Font = FBL, TextSize = 12, RichText = true, Text = "<i>" .. m.cta .. "</i>", TextColor3 = (m.bg == "#22C55E" or m.bg == "#FACC15") and H("#090D16") or Color3.new(1, 1, 1), AutoButtonColor = false, ZIndex = 5 }), 18)
end

local right = mk("Frame", pv, { Name = "RightCol", Size = U(0.345, 0, 1, 0), Position = U(0.655, 0, 0, 0), BackgroundTransparency = 1 })
local qp = mk("Frame", right, { Name = "QueuePanel", Size = U(1, 0, 0.5, -6), BackgroundColor3 = H("#090E18"), BackgroundTransparency = 0.1 }); cr(qp, 16); st(qp, "#2A354D", 1.3, 0.12)
lb(qp, { Size = U(1, -32, 0, 16), Position = UO(18, 16), Font = FB, TextSize = 11, TextColor3 = H("#FACC15"), Text = "MATCHMAKING STATUS", TextXAlignment = XL })
lb(qp, { Name = "QueueState", Size = U(1, -32, 0, 28), Position = UO(18, 36), Font = FBL, TextSize = 22, RichText = true, Text = "<i>READY TO PLAY</i>", TextXAlignment = XL })
lb(qp, { Name = "QueueTimer", Size = UO(72, 22), Position = U(1, -18, 0, 38), AnchorPoint = V2(1, 0), Font = FBL, TextSize = 14, TextColor3 = H("#22C55E"), Text = "", TextXAlignment = XR })
lb(qp, { Name = "QueueInfo", Size = U(1, -36, 0, 64), Position = UO(18, 70), Font = FR, TextSize = 12, TextWrapped = true, TextColor3 = H("#94A3B8"), Text = "Select any mode to enter The Park or queue live matchmaking.", TextXAlignment = XL, TextYAlignment = Enum.TextYAlignment.Top })
cr(mk("TextButton", qp, { Name = "LeaveBtn", Size = U(1, -36, 0, 36), Position = U(0, 18, 1, -16), AnchorPoint = V2(0, 1), BackgroundColor3 = H("#E11D48"), Font = FB, TextSize = 12, TextColor3 = Color3.new(1, 1, 1), Text = "LEAVE QUEUE", Visible = false, AutoButtonColor = false }), 18)

local intel = mk("Frame", right, { Name = "ModeIntelCard", Size = U(1, 0, 0.5, -6), Position = U(0, 0, 0.5, 6), BackgroundColor3 = H("#090E18"), BackgroundTransparency = 0.1 }); cr(intel, 16); st(intel, "#2A354D", 1.3, 0.12)
lb(intel, { Size = U(1, -32, 0, 16), Position = UO(18, 14), Font = FB, TextSize = 11, TextColor3 = H("#22C55E"), Text = "LIVE FIELDS & COURTS", TextXAlignment = XL })
for idx, fr in ipairs({ { "PIER FIELD", "2v2 · OPEN", "#22C55E" }, { "FLOODLIGHT YARD", "2v2 · OPEN", "#22C55E" }, { "BOWL COURT", "3v3 · OPEN", "#3B82F6" }, { "MAIN STADIUM", "8v8 · LIVE", "#FACC15" } }) do
	local row = mk("Frame", intel, { Size = U(1, -32, 0, 30), Position = UO(16, 38 + (idx - 1) * 35), BackgroundColor3 = H("#111726"), BackgroundTransparency = 0.25 }); cr(row, 8)
	cr(mk("Frame", row, { Size = UO(7, 7), Position = U(0, 10, 0.5, 0), AnchorPoint = V2(0, 0.5), BackgroundColor3 = H(fr[3]), BorderSizePixel = 0 }), 4)
	lb(row, { Size = U(0.6, 0, 1, 0), Position = UO(24, 0), Font = FB, TextSize = 11, TextColor3 = H("#F8FAFC"), Text = fr[1], TextXAlignment = XL })
	lb(row, { Size = U(0.36, 0, 1, 0), Position = U(1, -10, 0, 0), AnchorPoint = V2(1, 0), Font = FB, TextSize = 10, TextColor3 = H(fr[3]), Text = fr[2], TextXAlignment = XR })
end
print("[f17_screens 09] OK")

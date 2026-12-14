-- 06_play_view.luau
-- Edit-mode idempotent chunk: builds PlayView (4 mode cards + live QueuePanel).

local StarterGui = game:GetService("StarterGui")
local views = StarterGui:WaitForChild("GridironUI"):WaitForChild("Root"):WaitForChild("Views")

local old = views:FindFirstChild("PlayView")
if old then old:Destroy() end

local function corner(p: Instance, px: number)
	local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, px); c.Parent = p
end
local function stroke(p: Instance, hex: string, t: number, tr: number?)
	local s = Instance.new("UIStroke"); s.Color = Color3.fromHex(hex); s.Thickness = t; s.Transparency = tr or 0; s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; s.Parent = p
end

local pv = Instance.new("Frame")
pv.Name = "PlayView"
pv.Size = UDim2.fromScale(1, 1)
pv.BackgroundTransparency = 1
pv.Visible = false
pv.Parent = views

local mg = Instance.new("Frame")
mg.Name = "ModeGrid"
mg.Size = UDim2.new(0.62, 0, 1, 0)
mg.BackgroundTransparency = 1
mg.Parent = pv

local gl = Instance.new("UIGridLayout")
gl.CellSize = UDim2.new(0.485, 0, 0.475, 0)
gl.CellPadding = UDim2.new(0.03, 0, 0.05, 0)
gl.SortOrder = Enum.SortOrder.LayoutOrder
gl.Parent = mg

local modes = {
	{ id = "Park", tag = "FREE ROAM · 2v2 COURTS", dot = "#22C55E", title = "THE PARK", desc = "Walk the plaza, visit GD shops, and hop on 2v2 / 3v3 courts.", top = "#14532D", bot = "#0A1424", cta = "ENTER PARK", bg = "#22C55E" },
	{ id = "QuickMatch", tag = "FAST QUEUE · 3v3 / 5v5", dot = "#3B82F6", title = "QUICK MATCH", desc = "Instant matchmaking into stadium turf action with your build.", top = "#1E3A8A", bot = "#0A1222", cta = "QUEUE NOW", bg = "#3B82F6" },
	{ id = "MainMatch", tag = "FULL FIELD · 8v8", dot = "#F59E0B", title = "MAIN MATCH", desc = "Full-squad 8v8 stadium games. Pick your position on the field.", top = "#78350F", bot = "#11131C", cta = "PLAY 8v8", bg = "#FACC15" },
	{ id = "Ranked", tag = "UNRANKED · PLACEMENTS", dot = "#A855F7", title = "RANKED", desc = "Competitive 1v1 & squad play. Climb divisions and earn REP.", top = "#4C1D95", bot = "#0E101A", cta = "QUEUE RANKED", bg = "#A855F7" },
}

for i, m in ipairs(modes) do
	local card = Instance.new("Frame")
	card.Name = "Mode_" .. m.id
	card.BackgroundColor3 = Color3.fromHex("#0D121C")
	card.BackgroundTransparency = 0.08
	card.ClipsDescendants = true
	card.LayoutOrder = i
	card.Parent = mg
	corner(card, 16)
	stroke(card, (i == 1) and "#FFFFFF" or "#293347", (i == 1) and 1.8 or 1.2, 0.1)

	local bg = Instance.new("Frame"); bg.Size = UDim2.fromScale(1, 1); bg.BackgroundColor3 = Color3.fromHex("#FFFFFF"); bg.BackgroundTransparency = 0.22; bg.BorderSizePixel = 0; bg.Parent = card
	local g = Instance.new("UIGradient"); g.Rotation = 135; g.Color = ColorSequence.new(Color3.fromHex(m.top), Color3.fromHex(m.bot)); g.Parent = bg

	local pill = Instance.new("Frame"); pill.Size = UDim2.fromOffset(178, 22); pill.Position = UDim2.fromOffset(14, 14); pill.BackgroundColor3 = Color3.fromHex("#090D16"); pill.BackgroundTransparency = 0.2; pill.Parent = card; corner(pill, 11)
	local dot = Instance.new("Frame"); dot.Size = UDim2.fromOffset(7, 7); dot.Position = UDim2.new(0, 9, 0.5, 0); dot.AnchorPoint = Vector2.new(0, 0.5); dot.BackgroundColor3 = Color3.fromHex(m.dot); dot.BorderSizePixel = 0; dot.Parent = pill; corner(dot, 4)
	local tl = Instance.new("TextLabel"); tl.Size = UDim2.new(1, -22, 1, 0); tl.Position = UDim2.fromOffset(20, 0); tl.BackgroundTransparency = 1; tl.Font = Enum.Font.GothamBold; tl.TextSize = 10; tl.TextColor3 = Color3.fromHex("#E2E8F0"); tl.Text = m.tag; tl.TextXAlignment = Enum.TextXAlignment.Left; tl.Parent = pill

	local tt = Instance.new("TextLabel"); tt.Size = UDim2.new(1, -28, 0, 28); tt.Position = UDim2.fromOffset(14, 48); tt.BackgroundTransparency = 1; tt.Font = Enum.Font.GothamBlack; tt.TextSize = 22; tt.RichText = true; tt.Text = "<i>" .. m.title .. "</i>"; tt.TextColor3 = Color3.fromHex("#FFFFFF"); tt.TextXAlignment = Enum.TextXAlignment.Left; tt.Parent = card
	local dd = Instance.new("TextLabel"); dd.Size = UDim2.new(1, -28, 0, 40); dd.Position = UDim2.fromOffset(14, 80); dd.BackgroundTransparency = 1; dd.Font = Enum.Font.Gotham; dd.TextSize = 11; dd.TextWrapped = true; dd.TextColor3 = Color3.fromHex("#CBD5E1"); dd.Text = m.desc; dd.TextXAlignment = Enum.TextXAlignment.Left; dd.TextYAlignment = Enum.TextYAlignment.Top; dd.Parent = card

	local btn = Instance.new("TextButton"); btn.Name = "QueueBtn"; btn.Size = UDim2.new(1, -28, 0, 36); btn.Position = UDim2.new(0, 14, 1, -14); btn.AnchorPoint = Vector2.new(0, 1)
	btn.BackgroundColor3 = Color3.fromHex(m.bg); btn.Font = Enum.Font.GothamBlack; btn.TextSize = 12; btn.RichText = true; btn.Text = "<i>" .. m.cta .. "</i>"
	btn.TextColor3 = (m.bg == "#22C55E" or m.bg == "#FACC15") and Color3.fromHex("#090D16") or Color3.fromHex("#FFFFFF"); btn.AutoButtonColor = false; btn.Parent = card; corner(btn, 18)
end

-- Right Queue Status Panel
local qp = Instance.new("Frame"); qp.Name = "QueuePanel"; qp.Size = UDim2.new(0.35, 0, 0.56, 0); qp.Position = UDim2.new(0.65, 0, 0, 0)
qp.BackgroundColor3 = Color3.fromHex("#0A0E17"); qp.BackgroundTransparency = 0.14; qp.Parent = pv; corner(qp, 16); stroke(qp, "#293347", 1.2, 0.15)

local qh = Instance.new("TextLabel"); qh.Size = UDim2.new(1, -32, 0, 16); qh.Position = UDim2.fromOffset(16, 16); qh.BackgroundTransparency = 1; qh.Font = Enum.Font.GothamBold; qh.TextSize = 11; qh.TextColor3 = Color3.fromHex("#FACC15"); qh.Text = "MATCHMAKING STATUS"; qh.TextXAlignment = Enum.TextXAlignment.Left; qh.Parent = qp
local qs = Instance.new("TextLabel"); qs.Name = "QueueState"; qs.Size = UDim2.new(1, -32, 0, 26); qs.Position = UDim2.fromOffset(16, 36); qs.BackgroundTransparency = 1; qs.Font = Enum.Font.GothamBlack; qs.TextSize = 21; qs.RichText = true; qs.Text = "<i>READY TO PLAY</i>"; qs.TextColor3 = Color3.fromHex("#FFFFFF"); qs.TextXAlignment = Enum.TextXAlignment.Left; qs.Parent = qp
local qi = Instance.new("TextLabel"); qi.Name = "QueueInfo"; qi.Size = UDim2.new(1, -32, 0, 72); qi.Position = UDim2.fromOffset(16, 68); qi.BackgroundTransparency = 1; qi.Font = Enum.Font.Gotham; qi.TextSize = 12; qi.TextWrapped = true; qi.TextColor3 = Color3.fromHex("#94A3B8"); qi.Text = "Select any mode on the left to enter the Park or queue live server matchmaking."; qi.TextXAlignment = Enum.TextXAlignment.Left; qi.TextYAlignment = Enum.TextYAlignment.Top; qi.Parent = qp

local lb = Instance.new("TextButton"); lb.Name = "LeaveBtn"; lb.Size = UDim2.new(1, -32, 0, 36); lb.Position = UDim2.new(0, 16, 1, -16); lb.AnchorPoint = Vector2.new(0, 1)
lb.BackgroundColor3 = Color3.fromHex("#E11D48"); lb.Font = Enum.Font.GothamBold; lb.TextSize = 12; lb.TextColor3 = Color3.fromHex("#FFFFFF"); lb.Text = "LEAVE QUEUE"; lb.Visible = false; lb.AutoButtonColor = false; lb.Parent = qp; corner(lb, 18)

print("[GridironUI 06] Built PlayView.")

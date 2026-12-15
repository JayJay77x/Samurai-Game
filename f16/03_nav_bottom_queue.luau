-- 03_nav_bottom_queue.luau
-- Edit-mode idempotent chunk: adds NavBar pills, transparent Views host, BottomBar, QueueBanner, ToastHost.

local StarterGui = game:GetService("StarterGui")
local gui = StarterGui:WaitForChild("GridironUI")
local root = gui:WaitForChild("Root")

for _, name in ipairs({ "NavBar", "Views", "BottomBar", "QueueBanner" }) do
	local old = root:FindFirstChild(name)
	if old then old:Destroy() end
end
local oldToast = gui:FindFirstChild("ToastHost")
if oldToast then oldToast:Destroy() end

local function corner(p: Instance, px: number)
	local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, px); c.Parent = p
end
local function stroke(p: Instance, hex: string, t: number, tr: number?)
	local s = Instance.new("UIStroke"); s.Color = Color3.fromHex(hex); s.Thickness = t; s.Transparency = tr or 0; s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; s.Parent = p
end

-- TOP NAV PILL BAR
local navBar = Instance.new("Frame")
navBar.Name = "NavBar"
navBar.Size = UDim2.fromOffset(660, 36)
navBar.Position = UDim2.new(0, 40, 0, 94)
navBar.BackgroundTransparency = 1
navBar.ZIndex = 10
navBar.Parent = root

local nl = Instance.new("UIListLayout")
nl.FillDirection = Enum.FillDirection.Horizontal
nl.Padding = UDim.new(0, 8)
nl.VerticalAlignment = Enum.VerticalAlignment.Center
nl.Parent = navBar

local tabs = {
	{ id = "HOME", label = "HOME", w = 78 },
	{ id = "MYPLAYER", label = "MYPLAYER", w = 106 },
	{ id = "PLAY", label = "PLAY", w = 72 },
	{ id = "STORE", label = "STORE", w = 82 },
	{ id = "SEASON", label = "SEASON PASS", w = 120 },
	{ id = "SETTINGS", label = "SETTINGS", w = 96 },
}
for i, t in ipairs(tabs) do
	local b = Instance.new("TextButton")
	b.Name = "Tab_" .. t.id
	b.Size = UDim2.fromOffset(t.w, 34)
	b.BackgroundColor3 = (i == 1) and Color3.fromHex("#FFFFFF") or Color3.fromHex("#121722")
	b.BackgroundTransparency = (i == 1) and 0 or 0.18
	b.Font = Enum.Font.GothamBold
	b.TextSize = 12
	b.TextColor3 = (i == 1) and Color3.fromHex("#090D16") or Color3.fromHex("#CBD5E1")
	b.Text = t.label
	b.AutoButtonColor = false
	b.LayoutOrder = i
	b.Parent = navBar
	corner(b, 17)
	stroke(b, (i == 1) and "#FFFFFF" or "#293347", 1, (i == 1) and 0 or 0.25)
end

-- TRANSPARENT VIEWS HOST
local views = Instance.new("Frame")
views.Name = "Views"
views.Size = UDim2.new(1, -80, 1, -206)
views.Position = UDim2.new(0, 40, 0, 140)
views.BackgroundTransparency = 1
views.ZIndex = 8
views.Parent = root

-- BOTTOM BAR
local bottom = Instance.new("Frame")
bottom.Name = "BottomBar"
bottom.Size = UDim2.new(1, -80, 0, 42)
bottom.Position = UDim2.new(0, 40, 1, -54)
bottom.BackgroundTransparency = 1
bottom.ZIndex = 12
bottom.Parent = root

local function pill(name: string, text: string, bg: string, fg: string, pos: UDim2, anchor: Vector2, w: number, borderHex: string)
	local b = Instance.new("TextButton")
	b.Name = name
	b.Size = UDim2.fromOffset(w, 38)
	b.Position = pos
	b.AnchorPoint = anchor
	b.BackgroundColor3 = Color3.fromHex(bg)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 13
	b.TextColor3 = Color3.fromHex(fg)
	b.Text = text
	b.AutoButtonColor = false
	b.Parent = bottom
	corner(b, 19)
	stroke(b, borderHex, 1.2, 0.15)
	return b
end

pill("UpdateLogsBtn", "Update Logs", "#121722", "#E2E8F0", UDim2.fromOffset(0, 2), Vector2.new(0, 0), 120, "#2B3447")
pill("DailyRewardsBtn", "Daily Rewards", "#FACC15", "#090D16", UDim2.fromOffset(130, 2), Vector2.new(0, 0), 132, "#FDE047")
pill("CodesBtn", "Codes", "#121722", "#FACC15", UDim2.fromOffset(272, 2), Vector2.new(0, 0), 84, "#FACC15")

local backBtn = pill("BackBtn", "Back", "#E11D48", "#FFFFFF", UDim2.new(0.5, 0, 0, 2), Vector2.new(0.5, 0), 148, "#FB7185")
backBtn.Visible = false

-- QUEUE BANNER
local qb = Instance.new("Frame")
qb.Name = "QueueBanner"
qb.Size = UDim2.fromOffset(400, 40)
qb.Position = UDim2.new(0.5, 0, 0, 92)
qb.AnchorPoint = Vector2.new(0.5, 0)
qb.BackgroundColor3 = Color3.fromHex("#0B111D")
qb.BackgroundTransparency = 0.08
qb.Visible = false
qb.ZIndex = 30
qb.Parent = root
corner(qb, 20)
stroke(qb, "#22C55E", 1.5, 0)

local ql = Instance.new("TextLabel")
ql.Name = "StatusText"
ql.Size = UDim2.new(1, -118, 1, 0)
ql.Position = UDim2.fromOffset(16, 0)
ql.BackgroundTransparency = 1
ql.Font = Enum.Font.GothamBold
ql.TextSize = 12
ql.TextColor3 = Color3.fromHex("#F8FAFC")
ql.Text = "SEARCHING..."
ql.TextXAlignment = Enum.TextXAlignment.Left
ql.Parent = qb

local lq = Instance.new("TextButton")
lq.Name = "LeaveQueueBtn"
lq.Size = UDim2.fromOffset(90, 26)
lq.Position = UDim2.new(1, -8, 0.5, 0)
lq.AnchorPoint = Vector2.new(1, 0.5)
lq.BackgroundColor3 = Color3.fromHex("#E11D48")
lq.Font = Enum.Font.GothamBold
lq.TextSize = 11
lq.TextColor3 = Color3.fromHex("#FFFFFF")
lq.Text = "CANCEL"
lq.AutoButtonColor = false
lq.Parent = qb
corner(lq, 13)

-- TOAST HOST
local th = Instance.new("Frame")
th.Name = "ToastHost"
th.Size = UDim2.fromOffset(440, 120)
th.Position = UDim2.new(0.5, 0, 0, 140)
th.AnchorPoint = Vector2.new(0.5, 0)
th.BackgroundTransparency = 1
th.ZIndex = 50
th.Parent = gui
local tl = Instance.new("UIListLayout")
tl.HorizontalAlignment = Enum.HorizontalAlignment.Center
tl.Padding = UDim.new(0, 6)
tl.Parent = th

print("[GridironUI 03] Built NavBar, Views host, BottomBar, QueueBanner, ToastHost.")

-- 07_park_hud.luau
-- Edit-mode idempotent chunk: builds compact in-world ParkHUD (MyProfileCard, FieldsPanel, Hub [M] toggle).

local StarterGui = game:GetService("StarterGui")
local gui = StarterGui:WaitForChild("GridironUI")

local old = gui:FindFirstChild("ParkHUD")
if old then old:Destroy() end

local function corner(p: Instance, px: number)
	local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, px); c.Parent = p
end
local function stroke(p: Instance, hex: string, t: number, tr: number?)
	local s = Instance.new("UIStroke"); s.Color = Color3.fromHex(hex); s.Thickness = t; s.Transparency = tr or 0; s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; s.Parent = p
end

local hud = Instance.new("Frame")
hud.Name = "ParkHUD"
hud.Size = UDim2.fromScale(1, 1)
hud.BackgroundTransparency = 1
hud.Visible = false
hud.ZIndex = 6
hud.Parent = gui

-- Top-left MY PROFILE card
local pc = Instance.new("TextButton")
pc.Name = "MyProfileCard"
pc.Size = UDim2.fromOffset(232, 82)
pc.Position = UDim2.fromOffset(20, 74)
pc.BackgroundColor3 = Color3.fromHex("#090D16")
pc.BackgroundTransparency = 0.16
pc.Text = ""
pc.AutoButtonColor = false
pc.Parent = hud
corner(pc, 12)
stroke(pc, "#2A3448", 1.2, 0.1)

local tg = Instance.new("TextLabel"); tg.Size = UDim2.new(1, -20, 0, 13); tg.Position = UDim2.fromOffset(12, 8); tg.BackgroundTransparency = 1
tg.Font = Enum.Font.GothamBold; tg.TextSize = 9; tg.TextColor3 = Color3.fromHex("#94A3B8"); tg.Text = "THE PARK · MY PROFILE"; tg.TextXAlignment = Enum.TextXAlignment.Left; tg.Parent = pc

local nm = Instance.new("TextLabel"); nm.Name = "NameLabel"; nm.Size = UDim2.new(1, -20, 0, 22); nm.Position = UDim2.fromOffset(12, 22); nm.BackgroundTransparency = 1
nm.Font = Enum.Font.GothamBlack; nm.TextSize = 17; nm.RichText = true; nm.Text = "<i>PLAYER</i>"; nm.TextColor3 = Color3.fromHex("#FFFFFF"); nm.TextXAlignment = Enum.TextXAlignment.Left; nm.Parent = pc

local st = Instance.new("TextLabel"); st.Name = "StatsLabel"; st.Size = UDim2.new(1, -20, 0, 15); st.Position = UDim2.fromOffset(12, 45); st.BackgroundTransparency = 1
st.Font = Enum.Font.GothamBold; st.TextSize = 11; st.TextColor3 = Color3.fromHex("#FACC15"); st.Text = "ROOKIE · 0 REP"; st.TextXAlignment = Enum.TextXAlignment.Left; st.Parent = pc

local rc = Instance.new("TextLabel"); rc.Name = "RecordLabel"; rc.Size = UDim2.new(1, -20, 0, 14); rc.Position = UDim2.fromOffset(12, 62); rc.BackgroundTransparency = 1
rc.Font = Enum.Font.Gotham; rc.TextSize = 10; rc.TextColor3 = Color3.fromHex("#94A3B8"); rc.Text = "0-0 · 0% · STREAK 0"; rc.TextXAlignment = Enum.TextXAlignment.Left; rc.Parent = pc

-- Bottom-left FIELDS list
local fp = Instance.new("Frame")
fp.Name = "FieldsPanel"
fp.Size = UDim2.fromOffset(232, 162)
fp.Position = UDim2.new(0, 20, 1, -22)
fp.AnchorPoint = Vector2.new(0, 1)
fp.BackgroundColor3 = Color3.fromHex("#090D16")
fp.BackgroundTransparency = 0.2
fp.Parent = hud
corner(fp, 12)
stroke(fp, "#2A3448", 1, 0.2)

local fh = Instance.new("TextLabel"); fh.Size = UDim2.new(1, -20, 0, 20); fh.Position = UDim2.fromOffset(12, 6); fh.BackgroundTransparency = 1
fh.Font = Enum.Font.GothamBlack; fh.TextSize = 12; fh.RichText = true; fh.Text = "<i>FIELDS</i>"; fh.TextColor3 = Color3.fromHex("#FFFFFF"); fh.TextXAlignment = Enum.TextXAlignment.Left; fh.Parent = fp

local rows = {
	{ "PIER FIELD", "2v2", "OPEN", "#22C55E" },
	{ "FLOODLIGHT YARD", "2v2", "OPEN", "#22C55E" },
	{ "BOWL COURT", "3v3", "OPEN", "#22C55E" },
	{ "MAIN STADIUM", "8v8", "LIVE", "#FACC15" },
}
for i, fr in ipairs(rows) do
	local row = Instance.new("Frame"); row.Size = UDim2.new(1, -16, 0, 28); row.Position = UDim2.fromOffset(8, 28 + (i - 1) * 32)
	row.BackgroundColor3 = Color3.fromHex("#111726"); row.BackgroundTransparency = 0.35; row.Parent = fp; corner(row, 6)
	local dot = Instance.new("Frame"); dot.Size = UDim2.fromOffset(7, 7); dot.Position = UDim2.new(0, 8, 0.5, 0); dot.AnchorPoint = Vector2.new(0, 0.5); dot.BackgroundColor3 = Color3.fromHex(fr[4]); dot.BorderSizePixel = 0; dot.Parent = row; corner(dot, 4)
	local nl = Instance.new("TextLabel"); nl.Size = UDim2.new(1, -60, 0, 14); nl.Position = UDim2.fromOffset(22, 2); nl.BackgroundTransparency = 1; nl.Font = Enum.Font.GothamBold; nl.TextSize = 10; nl.TextColor3 = Color3.fromHex("#F8FAFC"); nl.Text = fr[1]; nl.TextXAlignment = Enum.TextXAlignment.Left; nl.Parent = row
	local sl = Instance.new("TextLabel"); sl.Size = UDim2.new(1, -60, 0, 11); sl.Position = UDim2.fromOffset(22, 15); sl.BackgroundTransparency = 1; sl.Font = Enum.Font.Gotham; sl.TextSize = 9; sl.TextColor3 = Color3.fromHex("#94A3B8"); sl.Text = fr[3]; sl.TextXAlignment = Enum.TextXAlignment.Left; sl.Parent = row
	local ml = Instance.new("TextLabel"); ml.Size = UDim2.fromOffset(34, 28); ml.Position = UDim2.new(1, -40, 0, 0); ml.BackgroundTransparency = 1; ml.Font = Enum.Font.GothamBlack; ml.TextSize = 11; ml.TextColor3 = Color3.fromHex("#E2E8F0"); ml.Text = fr[2]; ml.TextXAlignment = Enum.TextXAlignment.Right; ml.Parent = row
end

-- Top-right HUB [M] Pill
local hb = Instance.new("TextButton")
hb.Name = "HubToggleBtn"
hb.Size = UDim2.fromOffset(108, 34)
hb.Position = UDim2.new(1, -20, 0, 74)
hb.AnchorPoint = Vector2.new(1, 0)
hb.BackgroundColor3 = Color3.fromHex("#090D16")
hb.BackgroundTransparency = 0.14
hb.Font = Enum.Font.GothamBlack
hb.TextSize = 12
hb.TextColor3 = Color3.fromHex("#FACC15")
hb.Text = "HUB  [M]"
hb.AutoButtonColor = false
hb.Parent = hud
corner(hb, 17)
stroke(hb, "#FACC15", 1.2, 0.2)

print("[GridironUI 07] Built ParkHUD.")

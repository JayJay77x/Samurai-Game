-- 02_shell_and_header.luau
-- Edit-mode idempotent chunk: transparent Root over live Workspace.GridironShowcaseStage,
-- ResponsiveScale UIScale, subtle left StageVignette, and zero-truncation Header.

local StarterGui = game:GetService("StarterGui")
local gui = StarterGui:FindFirstChild("GridironUI") or Instance.new("ScreenGui")
gui.Name = "GridironUI"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder = 10
gui.Parent = StarterGui

local oldRoot = gui:FindFirstChild("Root")
if oldRoot then oldRoot:Destroy() end

local function corner(p: Instance, px: number)
	local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, px); c.Parent = p
end
local function stroke(p: Instance, hex: string, t: number, tr: number?)
	local s = Instance.new("UIStroke"); s.Color = Color3.fromHex(hex); s.Thickness = t; s.Transparency = tr or 0; s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; s.Parent = p
end

local root = Instance.new("Frame")
root.Name = "Root"
root.Size = UDim2.fromScale(1, 1)
root.BackgroundTransparency = 1
root.BorderSizePixel = 0
root.Parent = gui

local uiScale = Instance.new("UIScale")
uiScale.Name = "ResponsiveScale"
uiScale.Scale = 1
uiScale.Parent = root

-- Subtle left gradient vignette so cards read cleanly while night stadium turf shines through
local vig = Instance.new("Frame")
vig.Name = "StageVignette"
vig.Size = UDim2.fromScale(1, 1)
vig.BackgroundColor3 = Color3.fromHex("#05080F")
vig.BorderSizePixel = 0
vig.ZIndex = 1
vig.Parent = root
local vg = Instance.new("UIGradient")
vg.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.22),
	NumberSequenceKeypoint.new(0.45, 0.58),
	NumberSequenceKeypoint.new(0.68, 0.92),
	NumberSequenceKeypoint.new(1, 0.90),
})
vg.Parent = vig

local topShade = Instance.new("Frame")
topShade.Name = "TopShade"
topShade.Size = UDim2.new(1, 0, 0, 128)
topShade.BackgroundColor3 = Color3.fromHex("#05080F")
topShade.BorderSizePixel = 0
topShade.ZIndex = 2
topShade.Parent = root
local tg = Instance.new("UIGradient")
tg.Rotation = 90
tg.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(1, 1) })
tg.Parent = topShade

local tag = Instance.new("TextLabel")
tag.Name = "SeasonTag"
tag.Size = UDim2.fromOffset(220, 16)
tag.Position = UDim2.new(0.5, 0, 0, 10)
tag.AnchorPoint = Vector2.new(0.5, 0)
tag.BackgroundTransparency = 1
tag.Font = Enum.Font.GothamMedium
tag.TextSize = 11
tag.TextColor3 = Color3.fromHex("#94A3B8")
tag.Text = "GRIDIRON · SEASON 01"
tag.ZIndex = 10
tag.Parent = root

-- HEADER BAR
local header = Instance.new("Frame")
header.Name = "Header"
header.Size = UDim2.new(1, -80, 0, 58)
header.Position = UDim2.new(0, 40, 0, 28)
header.BackgroundTransparency = 1
header.ZIndex = 10
header.Parent = root

-- Brand (wide fixed box so GRIDIRON never truncates to GRIDI...)
local brand = Instance.new("Frame")
brand.Name = "Brand"
brand.Size = UDim2.fromOffset(148, 50)
brand.Position = UDim2.fromOffset(0, 4)
brand.BackgroundTransparency = 1
brand.Parent = header

local wm = Instance.new("TextLabel")
wm.Name = "Wordmark"
wm.Size = UDim2.fromOffset(148, 28)
wm.BackgroundTransparency = 1
wm.Font = Enum.Font.GothamBlack
wm.TextSize = 23
wm.RichText = true
wm.Text = "<i>GRIDIRON</i>"
wm.TextColor3 = Color3.fromHex("#F8FAFC")
wm.TextXAlignment = Enum.TextXAlignment.Left
wm.Parent = brand

local sm = Instance.new("TextLabel")
sm.Name = "Submark"
sm.Size = UDim2.fromOffset(148, 14)
sm.Position = UDim2.fromOffset(2, 26)
sm.BackgroundTransparency = 1
sm.Font = Enum.Font.GothamBold
sm.TextSize = 10
sm.RichText = true
sm.Text = "<i>FOOTBALL</i>"
sm.TextColor3 = Color3.fromHex("#FACC15")
sm.TextXAlignment = Enum.TextXAlignment.Left
sm.Parent = brand

local div = Instance.new("Frame")
div.Name = "Divider"
div.Size = UDim2.fromOffset(1, 34)
div.Position = UDim2.fromOffset(154, 10)
div.BackgroundColor3 = Color3.fromHex("#334155")
div.BorderSizePixel = 0
div.Parent = header

local pt = Instance.new("TextLabel")
pt.Name = "PageTitle"
pt.Size = UDim2.new(1, -560, 0, 28)
pt.Position = UDim2.fromOffset(168, 4)
pt.BackgroundTransparency = 1
pt.Font = Enum.Font.GothamBlack
pt.TextSize = 23
pt.RichText = true
pt.Text = "<i>WHAT ARE WE PLAYING?</i>"
pt.TextColor3 = Color3.fromHex("#FFFFFF")
pt.TextXAlignment = Enum.TextXAlignment.Left
pt.Parent = header

local ps = Instance.new("TextLabel")
ps.Name = "PageSubtitle"
ps.Size = UDim2.new(1, -560, 0, 16)
ps.Position = UDim2.fromOffset(168, 34)
ps.BackgroundTransparency = 1
ps.Font = Enum.Font.Gotham
ps.TextSize = 12
ps.Text = "Pick one. Your build and your squad come with you."
ps.TextColor3 = Color3.fromHex("#94A3B8")
ps.TextXAlignment = Enum.TextXAlignment.Left
ps.Parent = header

-- Right Currency & Profile Cluster
local rc = Instance.new("Frame")
rc.Name = "RightCluster"
rc.Size = UDim2.fromOffset(386, 50)
rc.Position = UDim2.new(1, 0, 0, 4)
rc.AnchorPoint = Vector2.new(1, 0)
rc.BackgroundTransparency = 1
rc.Parent = header

local rl = Instance.new("UIListLayout")
rl.FillDirection = Enum.FillDirection.Horizontal
rl.HorizontalAlignment = Enum.HorizontalAlignment.Right
rl.VerticalAlignment = Enum.VerticalAlignment.Center
rl.Padding = UDim.new(0, 10)
rl.Parent = rc

local function statPill(name: string, badge: string, bgHex: string, valText: string, order: number, w: number)
	local f = Instance.new("Frame"); f.Name = name; f.Size = UDim2.fromOffset(w, 30); f.BackgroundTransparency = 1; f.LayoutOrder = order; f.Parent = rc
	local ic = Instance.new("TextLabel"); ic.Size = UDim2.fromOffset(20, 20); ic.Position = UDim2.new(0, 0, 0.5, 0); ic.AnchorPoint = Vector2.new(0, 0.5)
	ic.BackgroundColor3 = Color3.fromHex(bgHex); ic.Font = Enum.Font.GothamBlack; ic.TextSize = 9; ic.TextColor3 = Color3.fromHex("#090D16"); ic.Text = badge; ic.Parent = f; corner(ic, 10)
	local vl = Instance.new("TextLabel"); vl.Name = "Value"; vl.Size = UDim2.new(1, -24, 1, 0); vl.Position = UDim2.fromOffset(24, 0); vl.BackgroundTransparency = 1
	vl.Font = Enum.Font.GothamBold; vl.TextSize = 13; vl.TextColor3 = Color3.fromHex("#F8FAFC"); vl.Text = valText; vl.TextXAlignment = Enum.TextXAlignment.Left; vl.Parent = f
end

statPill("CoinsPill", "GD", "#FACC15", "1,750", 1, 82)
statPill("APPill", "AP", "#EAB308", "30", 2, 54)
statPill("RepPill", "RP", "#A855F7", "0", 3, 58)

local pc = Instance.new("TextButton")
pc.Name = "ProfileChip"
pc.Size = UDim2.fromOffset(156, 44)
pc.BackgroundTransparency = 1
pc.Text = ""
pc.AutoButtonColor = false
pc.LayoutOrder = 4
pc.Parent = rc

local pn = Instance.new("TextLabel"); pn.Name = "PlayerName"; pn.Size = UDim2.new(1, -48, 0, 18); pn.Position = UDim2.fromOffset(0, 4); pn.BackgroundTransparency = 1
pn.Font = Enum.Font.GothamBold; pn.TextSize = 12; pn.TextColor3 = Color3.fromHex("#F8FAFC"); pn.Text = "PLAYER"; pn.TextXAlignment = Enum.TextXAlignment.Right; pn.Parent = pc

local pm = Instance.new("TextLabel"); pm.Name = "RepMeta"; pm.Size = UDim2.new(1, -48, 0, 14); pm.Position = UDim2.fromOffset(0, 22); pm.BackgroundTransparency = 1
pm.Font = Enum.Font.GothamBold; pm.TextSize = 10; pm.TextColor3 = Color3.fromHex("#FACC15"); pm.Text = "ROOKIE · 0 REP"; pm.TextXAlignment = Enum.TextXAlignment.Right; pm.Parent = pc

local av = Instance.new("ImageLabel"); av.Name = "Avatar"; av.Size = UDim2.fromOffset(40, 40); av.Position = UDim2.new(1, -40, 0.5, 0); av.AnchorPoint = Vector2.new(0, 0.5)
av.BackgroundColor3 = Color3.fromHex("#111827"); av.Image = ""; av.Parent = pc; corner(av, 20); stroke(av, "#FACC15", 2, 0)

print("[GridironUI 02] Built Root, ResponsiveScale, StageVignette, and Header.")

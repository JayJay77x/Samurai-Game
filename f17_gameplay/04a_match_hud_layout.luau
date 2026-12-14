-- f17_gameplay/04a_match_hud_layout.luau
-- Edit-mode idempotent chunk (<8KB): builds real editable StarterGui.GridironMatchHUD
-- (Broadcast TopScoreboard, Clean Bottom KeybindBar, and MobileControls touch buttons).

local StarterGui = game:GetService("StarterGui")
local old = StarterGui:FindFirstChild("GridironMatchHUD")
if old then old:Destroy() end

local function corner(p: Instance, r: number)
	local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, r); c.Parent = p
end
local function stroke(p: Instance, col: Color3, t: number, tr: number?)
	local s = Instance.new("UIStroke"); s.Color = col; s.Thickness = t; s.Transparency = tr or 0; s.Parent = p
end
local function lbl(parent: Instance, name: string, sz: UDim2, pos: UDim2, txt: string, ts: number, hex: string, fnt: Enum.Font?, xa: Enum.TextXAlignment?): TextLabel
	local l = Instance.new("TextLabel")
	l.Name = name; l.Size = sz; l.Position = pos; l.BackgroundTransparency = 1
	l.Font = fnt or Enum.Font.GothamBlack; l.TextSize = ts; l.TextColor3 = Color3.fromHex(hex)
	l.Text = txt; if xa then l.TextXAlignment = xa end; l.Parent = parent; return l
end

local gui = Instance.new("ScreenGui")
gui.Name = "GridironMatchHUD"; gui.Enabled = false; gui.ResetOnSpawn = false; gui.IgnoreGuiInset = true
gui.DisplayOrder = 12; gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; gui.Parent = StarterGui

local sb = Instance.new("Frame")
sb.Name = "TopScoreboard"; sb.Size = UDim2.fromOffset(664, 68); sb.Position = UDim2.new(0.5, 0, 0, 12)
sb.AnchorPoint = Vector2.new(0.5, 0); sb.BackgroundTransparency = 1; sb.Visible = false; sb.Parent = gui
local sbScale = Instance.new("UIScale"); sbScale.Name = "ResponsiveScale"; sbScale.Parent = sb

local function wing(name: string, L: boolean, team: string, hex: string)
	local w = Instance.new("Frame")
	w.Name = name; w.Size = UDim2.fromOffset(252, 58); w.Position = UDim2.fromOffset(L and 0 or 412, 5)
	w.BackgroundColor3 = Color3.fromHex("#081524"); w.BackgroundTransparency = 0.06; w.BorderSizePixel = 0; w.Parent = sb
	corner(w, 6); stroke(w, Color3.fromHex("#1E324A"), 1.2, 0.15)
	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(0, 4, 1, 0); bar.Position = L and UDim2.fromOffset(0, 0) or UDim2.new(1, -4, 0, 0)
	bar.BackgroundColor3 = Color3.fromHex(hex); bar.BorderSizePixel = 0; bar.Parent = w
	local al = L and Enum.TextXAlignment.Left or Enum.TextXAlignment.Right
	lbl(w, "TeamName", UDim2.fromOffset(156, 20), UDim2.fromOffset(L and 12 or 84, 6), team, 13, "#FFFFFF", nil, al)
	lbl(w, "Record", UDim2.fromOffset(90, 18), UDim2.fromOffset(L and 12 or 150, 30), "0-0", 13, "#94A3B8", Enum.Font.GothamBold, al)
	for i = 1, 3 do
		local to = Instance.new("Frame")
		to.Name = "TO_" .. i; to.Size = UDim2.fromOffset(14, 4); to.Position = UDim2.fromOffset(L and 172 or 66, 16 + (i - 1) * 10)
		to.BackgroundColor3 = Color3.fromHex("#FFFFFF"); to.BorderSizePixel = 0; to.Parent = w
	end
	lbl(w, "Score", UDim2.fromOffset(56, 54), UDim2.fromOffset(L and 192 or 6, 2), "0", 36, "#FFFFFF")
end
wing("HomeWing", true, "GRIDIRON HARBOR", "#22C55E")
wing("AwayWing", false, "RIDGE TITANS", "#EF4444")

local cb = Instance.new("Frame")
cb.Name = "CenterBox"; cb.Size = UDim2.fromOffset(156, 68); cb.Position = UDim2.fromOffset(254, 0)
cb.BackgroundColor3 = Color3.fromHex("#1C212A"); cb.BorderSizePixel = 0; cb.ZIndex = 3; cb.Parent = sb
corner(cb, 7); stroke(cb, Color3.fromHex("#334155"), 1.3, 0.1)

local clkBg = Instance.new("Frame")
clkBg.Name = "ClockBg"; clkBg.Size = UDim2.fromOffset(138, 26); clkBg.Position = UDim2.fromOffset(9, 5)
clkBg.BackgroundColor3 = Color3.fromHex("#0F1218"); clkBg.BorderSizePixel = 0; clkBg.Parent = cb; corner(clkBg, 4)
lbl(clkBg, "GameClock", UDim2.fromScale(1, 1), UDim2.new(), "02:00", 18, "#EF4444")
lbl(cb, "QuarterLabel", UDim2.new(1, 0, 0, 14), UDim2.fromOffset(0, 34), "1ST QUARTER", 10, "#CBD5E1", Enum.Font.GothamBold)
lbl(cb, "DownLabel", UDim2.fromOffset(96, 16), UDim2.fromOffset(10, 49), "1st & 10", 12, "#FFFFFF", nil, Enum.TextXAlignment.Left)
lbl(cb, "PlayClock", UDim2.fromOffset(40, 16), UDim2.fromOffset(106, 49), ":25", 12, "#94A3B8", Enum.Font.GothamBold, Enum.TextXAlignment.Right)

local kb = Instance.new("Frame")
kb.Name = "KeybindBar"; kb.Size = UDim2.fromOffset(580, 34); kb.Position = UDim2.new(0.5, 0, 1, -18)
kb.AnchorPoint = Vector2.new(0.5, 1); kb.BackgroundTransparency = 1; kb.Parent = gui
local kl = Instance.new("UIListLayout")
kl.FillDirection = Enum.FillDirection.Horizontal; kl.HorizontalAlignment = Enum.HorizontalAlignment.Center
kl.VerticalAlignment = Enum.VerticalAlignment.Center; kl.Padding = UDim.new(0, 16); kl.Parent = kb

local function addKey(name: string, keyText: string, actionText: string, isMouse: boolean?)
	local item = Instance.new("Frame")
	item.Name = name; item.AutomaticSize = Enum.AutomaticSize.X; item.Size = UDim2.fromOffset(0, 30)
	item.BackgroundTransparency = 1; item.Parent = kb
	local il = Instance.new("UIListLayout")
	il.FillDirection = Enum.FillDirection.Horizontal; il.VerticalAlignment = Enum.VerticalAlignment.Center
	il.Padding = UDim.new(0, 6); il.Parent = item
	if isMouse then
		local m = Instance.new("Frame"); m.Size = UDim2.fromOffset(22, 28); m.BackgroundColor3 = Color3.fromHex("#F8FAFC")
		m.BorderSizePixel = 0; m.Parent = item; corner(m, 9); stroke(m, Color3.fromRGB(20, 24, 30), 1.4, 0.2)
		local lmb = Instance.new("Frame"); lmb.Size = UDim2.fromOffset(10, 13); lmb.Position = UDim2.fromOffset(1, 1)
		lmb.BackgroundColor3 = Color3.fromHex("#DC2626"); lmb.BorderSizePixel = 0; lmb.Parent = m; corner(lmb, 6)
	else
		local cap = lbl(item, "KeyCap", UDim2.fromOffset(math.max(28, #keyText * 10 + 12), 28), UDim2.new(), keyText, 13, "#334155")
		cap.BackgroundTransparency = 0; cap.BackgroundColor3 = Color3.fromHex("#F8FAFC")
		corner(cap, 6); stroke(cap, Color3.fromRGB(15, 23, 42), 1.2, 0.35)
	end
	local al = lbl(item, "ActionLbl", UDim2.fromOffset(0, 28), UDim2.new(), actionText, 14, "#FFFFFF")
	al.AutomaticSize = Enum.AutomaticSize.X; stroke(al, Color3.fromRGB(0, 0, 0), 1.8, 0.1)
end

addKey("BindMenu", "TAB", "Menu"); addKey("BindSprint", "Q", "Sprint")
addKey("BindCatch", "", "Catch", true); addKey("BindEmote", "L-ALT", "Emote")
addKey("BindCamLock", "L-SHIFT", "Cam Lock")

local mob = Instance.new("Frame")
mob.Name = "MobileControls"; mob.Size = UDim2.fromOffset(168, 130); mob.Position = UDim2.new(1, -18, 1, -18)
mob.AnchorPoint = Vector2.new(1, 1); mob.BackgroundTransparency = 1; mob.Visible = false; mob.Parent = gui

for _, d in ipairs({ { "SprintBtn", "SPRINT", 0, 68, "#00BCF5" }, { "CatchBtn", "CATCH", 86, 68, "#22C55E" }, { "CamBtn", "CAM", 0, 4, "#94A3B8" }, { "MenuBtn", "MENU", 86, 4, "#FACC15" } }) do
	local b = Instance.new("TextButton")
	b.Name = d[1]; b.Size = UDim2.fromOffset(76, 56); b.Position = UDim2.fromOffset(d[3], d[4])
	b.BackgroundColor3 = Color3.fromHex("#090D16"); b.BackgroundTransparency = 0.18
	b.Font = Enum.Font.GothamBlack; b.TextSize = 12; b.TextColor3 = Color3.fromHex("#FFFFFF")
	b.Text = d[2]; b.AutoButtonColor = false; b.Parent = mob
	corner(b, 14); stroke(b, Color3.fromHex(d[5]), 1.6, 0.1)
end

print("[f17_gameplay 04a] Built StarterGui.GridironMatchHUD layout.")

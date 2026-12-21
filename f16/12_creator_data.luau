-- 12_creator_data.luau
-- Edit-mode idempotent chunk: installs GridironUIModules.CreatorData (positions, styles, bar helpers).

local StarterGui = game:GetService("StarterGui")
local mods = StarterGui:WaitForChild("GridironUI"):WaitForChild("GridironUIModules")
local old = mods:FindFirstChild("CreatorData")
if old then old:Destroy() end

local src = [=[
local M = {}

M.POS = {
	{ id = "QB", name = "Quarterback", role = "Throws the ball", desc = "Throws the ball to teammates. On defense, you still tackle and guard.", top = "#2563EB", bot = "#1E3A8A" },
	{ id = "WR", name = "Wide Receiver", role = "Gets open and catches", desc = "Creates separation on crisp routes and hauls in contested passes.", top = "#16A34A", bot = "#14532D" },
	{ id = "RB", name = "Running Back", role = "Runs with the ball", desc = "Breaks tackles with burst, jukes, and ball security.", top = "#B45309", bot = "#451A03" },
	{ id = "CB", name = "Cornerback", role = "Guards receivers", desc = "Locks down receivers in man coverage and jumps routes.", top = "#B91C1C", bot = "#450A0A" },
	{ id = "S", name = "Safety", role = "Stops long passes", desc = "Patrols deep zones, delivers big hits, and shuts down deep plays.", top = "#7C3AED", bot = "#2E1065" },
	{ id = "DL", name = "D-Lineman", role = "Tackles QB & runner", desc = "Collapses the pocket, sheds blocks, and blows up runs.", top = "#A16207", bot = "#422006" },
}

M.STYLES = {
	{ name = "ROUTE RUNNER", desc = "Best at getting open · 99 Short · 99 Deep", bars = { 85, 42, 94, 79, 62 } },
	{ name = "DEEP THREAT", desc = "Super fast, catches long passes · 98 Tracking", bars = { 94, 48, 89, 76, 58 } },
	{ name = "PLAYMAKER", desc = "Shifty after the catch & improviser · 96 Agility", bars = { 90, 82, 85, 91, 60 } },
	{ name = "LOCKDOWN", desc = "Physical, wins jump balls & tackles · 96 Press", bars = { 86, 40, 74, 72, 95 } },
}

M.BARS = {
	{ "ATHLETICS", "#A855F7" },
	{ "PASSING", "#3B82F6" },
	{ "RECEIVING", "#22C55E" },
	{ "BALL CARRIER", "#F97316" },
	{ "DEFENSE", "#EF4444" },
}

function M.corner(p: Instance, px: number)
	local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, px); c.Parent = p
end

function M.stroke(p: Instance, hex: string, t: number)
	local s = Instance.new("UIStroke"); s.Color = Color3.fromHex(hex); s.Thickness = t; s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; s.Parent = p
end

function M.clear(c: Instance)
	for _, ch in ipairs(c:GetChildren()) do
		if not ch:IsA("UIListLayout") and not ch:IsA("UIGridLayout") and not ch:IsA("UIPadding") then ch:Destroy() end
	end
end

function M.showBars(dBody: Instance, vals: { number })
	M.clear(dBody)
	for i, bm in ipairs(M.BARS) do
		local r = Instance.new("Frame"); r.Size = UDim2.new(1, 0, 0, 30); r.BackgroundTransparency = 1; r.LayoutOrder = i; r.Parent = dBody
		local l = Instance.new("TextLabel"); l.Size = UDim2.new(0.7, 0, 0, 14); l.BackgroundTransparency = 1; l.Font = Enum.Font.GothamBold; l.TextSize = 11; l.TextColor3 = Color3.fromHex("#CBD5E1"); l.Text = bm[1]; l.TextXAlignment = Enum.TextXAlignment.Left; l.Parent = r
		local v = Instance.new("TextLabel"); v.Size = UDim2.new(0.3, 0, 0, 14); v.Position = UDim2.new(0.7, 0, 0, 0); v.BackgroundTransparency = 1; v.Font = Enum.Font.GothamBlack; v.TextSize = 13; v.TextColor3 = Color3.fromHex("#FFFFFF"); v.Text = tostring(vals[i] or 70); v.TextXAlignment = Enum.TextXAlignment.Right; v.Parent = r
		local tr = Instance.new("Frame"); tr.Size = UDim2.new(1, 0, 0, 6); tr.Position = UDim2.fromOffset(0, 20); tr.BackgroundColor3 = Color3.fromHex("#1E293B"); tr.BorderSizePixel = 0; tr.Parent = r; M.corner(tr, 3)
		local fl = Instance.new("Frame"); fl.Size = UDim2.new(math.clamp((vals[i] or 70) / 99, 0.08, 1), 0, 1, 0); fl.BackgroundColor3 = Color3.fromHex(bm[2]); fl.BorderSizePixel = 0; fl.Parent = tr; M.corner(fl, 3)
	end
end

return M
]=]

local m = Instance.new("ModuleScript"); m.Name = "CreatorData"; m.Source = src; m.Parent = mods
print("[GridironUI 12] Installed CreatorData.")

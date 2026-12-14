-- 03a_creator_data.luau
-- Idempotent chunk: installs GridironUIModules.CreatorData (catalog tables + UI helpers).

local mods = game:GetService("StarterGui"):WaitForChild("GridironUI"):WaitForChild("GridironUIModules")
local old = mods:FindFirstChild("CreatorData"); if old then old:Destroy() end

local src = [=[
local RGB, H = Color3.fromRGB, Color3.fromHex
local M = {}

M.POS = {
	{ id = "QB", name = "Quarterback", role = "Throws the ball", desc = "Throws the ball to teammates. On defense, you still tackle and guard.", top = "#2563EB", bot = "#172554" },
	{ id = "WR", name = "Wide Receiver", role = "Gets open and catches", desc = "Wins with route running and hands, creating separation at the break.", top = "#15803D", bot = "#052E16" },
	{ id = "RB", name = "Running Back", role = "Runs with the ball", desc = "Explodes through lanes with burst, jukes, and ball security.", top = "#B45309", bot = "#431407" },
	{ id = "CB", name = "Cornerback", role = "Guards receivers", desc = "Locks down receivers in man coverage and jumps throwing lanes.", top = "#991B1B", bot = "#450A0A" },
	{ id = "S", name = "Safety", role = "Stops long passes", desc = "Patrols deep zones, delivers big hits, and stops big plays.", top = "#6D28D9", bot = "#2E1065" },
	{ id = "DL", name = "D-Lineman", role = "Tackles QB & runner", desc = "Collapses the pocket, sheds blockers, and blows up run plays.", top = "#854D0E", bot = "#3B1D06" },
}
M.STYLES = {
	{ key = "RouteRunner", name = "ROUTE RUNNER", desc = "Best at getting open", pills = { { "99", "Route Running" }, { "99", "Catching" }, { "96", "Speed" } }, bars = { 85, 42, 94, 79, 62 }, weak = "63 Tackling" },
	{ key = "DeepThreat", name = "DEEP THREAT", desc = "Super fast, catches long passes", pills = { { "98", "Catch in Traffic" }, { "97", "Acceleration" }, { "96", "Speed" } }, bars = { 94, 48, 89, 76, 58 }, weak = "64 Strength" },
	{ key = "Possession", name = "POSSESSION", desc = "Best hands, rarely drops in traffic", pills = { { "99", "Catching" }, { "98", "Catch in Traffic" }, { "95", "Awareness" } }, bars = { 81, 52, 96, 82, 65 }, weak = "62 Press" },
	{ key = "PhysicalReceiver", name = "PHYSICAL", desc = "Strong, wins jump balls & contact", pills = { { "98", "Catch in Traffic" }, { "92", "Break Tackle" }, { "90", "Strength" } }, bars = { 86, 44, 92, 85, 76 }, weak = "68 Agility" },
}
M.BODY_TYPES = { "Slim", "Athletic", "Muscular", "Heavy" }
M.BARS = { { "ATHLETICS", "#A855F7" }, { "PASSING", "#38BDF8" }, { "RECEIVING", "#22C55E" }, { "BALL CARRIER", "#F59E0B" }, { "DEFENSE", "#EF4444" } }
M.SKINS = {
	{ n = "WHITE", c = RGB(246, 214, 192) }, { n = "FAIR", c = RGB(234, 192, 162) }, { n = "WARM LIGHT", c = RGB(218, 168, 132) },
	{ n = "TAN", c = RGB(198, 146, 110) }, { n = "BRONZE", c = RGB(174, 118, 80) }, { n = "CARAMEL", c = RGB(148, 94, 58) },
	{ n = "CHESTNUT", c = RGB(120, 72, 44) }, { n = "BROWN", c = RGB(92, 54, 34) }, { n = "DARK BROWN", c = RGB(68, 40, 26) }, { n = "BLACK", c = RGB(46, 28, 20) },
}
M.HAIR_COLORS = { RGB(20, 18, 18), RGB(54, 36, 24), RGB(94, 62, 36), RGB(196, 162, 92), RGB(158, 74, 38), RGB(220, 222, 228) }
M.BROWS = { { name = "Jet Black", col = RGB(22, 18, 18) }, { name = "Dark Espresso", col = RGB(34, 24, 20) }, { name = "Charcoal", col = RGB(44, 42, 46) }, { name = "Deep Brown", col = RGB(62, 40, 28) } }

M.SKILL_CATS = {
	{ id = "PASSING", bKey = "Passing", col = "#38BDF8", bg = "#09182B", items = {
		{ k = "ShortAccuracy", lbl = "Short Acc" }, { k = "MediumAccuracy", lbl = "Med Acc" },
		{ k = "DeepAccuracy", lbl = "Deep Acc" }, { k = "ThrowPower", lbl = "Throw Power" }, { k = "ThrowOnRun", lbl = "Throw on Run" },
	} },
	{ id = "RECEIVING", bKey = "Receiving", col = "#22C55E", bg = "#092117", items = {
		{ k = "Catching", lbl = "Catching" }, { k = "CatchInTraffic", lbl = "Catch in Traffic" },
		{ k = "RouteRunning", lbl = "Route Running" }, { k = "Release", lbl = "Release" },
	} },
	{ id = "BALL CARRIER", bKey = "Ball Carrier", col = "#F59E0B", bg = "#21190A", items = {
		{ k = "Carrying", lbl = "Carrying" }, { k = "ChangeOfDirection", lbl = "Change of Dir" }, { k = "BreakTackle", lbl = "Break Tackle" },
	} },
	{ id = "DEFENSE", bKey = "Defense", col = "#EF4444", bg = "#230D13", items = {
		{ k = "ManCoverage", lbl = "Man Coverage" }, { k = "ZoneCoverage", lbl = "Zone Coverage" },
		{ k = "Press", lbl = "Press" }, { k = "Tackling", lbl = "Tackling" }, { k = "HitPower", lbl = "Hit Power" },
	} },
}
M.PHYSICALS = {
	{ k = "Speed", lbl = "Speed" }, { k = "Acceleration", lbl = "Accel" }, { k = "Agility", lbl = "Agility" },
	{ k = "Strength", lbl = "Strength" }, { k = "Jumping", lbl = "Jumping" }, { k = "Stamina", lbl = "Stamina" }, { k = "Awareness", lbl = "Awareness" },
}

function M.mk(cls: string, p: Instance, pr: { [string]: any }): any local i = Instance.new(cls); for k, v in pairs(pr) do (i :: any)[k] = v end; i.Parent = p; return i end
function M.corner(p: Instance, px: number) M.mk("UICorner", p, { CornerRadius = UDim.new(0, px) }) end
function M.stroke(p: Instance, hex: string, t: number, tr: number?) M.mk("UIStroke", p, { Color = H(hex), Thickness = t, Transparency = tr or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }) end
function M.clear(c: Instance) for _, ch in ipairs(c:GetChildren()) do if not ch:IsA("UIListLayout") and not ch:IsA("UIGridLayout") and not ch:IsA("UIPadding") then ch:Destroy() end end end
function M.showBars(dBody: Instance, vals: { number }, weakText: string?)
	M.clear(dBody)
	for i, bm in ipairs(M.BARS) do
		local r = M.mk("Frame", dBody, { Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1, LayoutOrder = i })
		M.mk("TextLabel", r, { Size = UDim2.new(0.7, 0, 0, 14), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = H("#CBD5E1"), Text = bm[1], TextXAlignment = Enum.TextXAlignment.Left })
		M.mk("TextLabel", r, { Size = UDim2.new(0.3, 0, 0, 14), Position = UDim2.new(0.7, 0, 0, 0), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 14, TextColor3 = Color3.new(1, 1, 1), Text = tostring(vals[i] or 70), TextXAlignment = Enum.TextXAlignment.Right })
		local tr = M.mk("Frame", r, { Size = UDim2.new(1, 0, 0, 6), Position = UDim2.fromOffset(0, 20), BackgroundColor3 = H("#1E293B"), BorderSizePixel = 0 }); M.corner(tr, 3)
		M.corner(M.mk("Frame", tr, { Size = UDim2.new(math.clamp((vals[i] or 70) / 99, 0.08, 1), 0, 1, 0), BackgroundColor3 = H(bm[2]), BorderSizePixel = 0 }), 3)
	end
	if weakText then M.mk("TextLabel", dBody, { Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = H("#94A3B8"), Text = "Weak spot: " .. weakText, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 10 }) end
end

return M
]=]

local m = Instance.new("ModuleScript"); m.Name = "CreatorData"; m.Source = src; m.Parent = mods
print("[f17_screens 03a] OK")

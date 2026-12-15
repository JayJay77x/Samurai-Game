-- 13_creator_steps.luau
-- Edit-mode idempotent chunk: installs GridironUIModules.CreatorSteps (Steps 1-3: Position, Play Style, Body).

local StarterGui = game:GetService("StarterGui")
local mods = StarterGui:WaitForChild("GridironUI"):WaitForChild("GridironUIModules")
local old = mods:FindFirstChild("CreatorSteps")
if old then old:Destroy() end

local src = [=[
local Data = require(script.Parent:WaitForChild("CreatorData"))
local M = {}

function M.renderStep1(host: ScrollingFrame, st: any, det: any, emit: () -> (), rerender: () -> ())
	local gl = Instance.new("UIGridLayout"); gl.CellSize = UDim2.new(0.48, 0, 0, 114); gl.CellPadding = UDim2.new(0.03, 0, 0, 10); gl.Parent = host
	for i, pos in ipairs(Data.POS) do
		local on = (st.pos.id == pos.id)
		local c = Instance.new("TextButton"); c.BackgroundColor3 = Color3.fromHex(pos.top); c.Text = ""; c.AutoButtonColor = false; c.LayoutOrder = i; c.Parent = host
		Data.corner(c, 14); Data.stroke(c, on and "#FFFFFF" or "#334155", on and 2 or 1)
		local g = Instance.new("UIGradient"); g.Rotation = 135; g.Color = ColorSequence.new(Color3.fromHex(pos.top), Color3.fromHex(pos.bot)); g.Parent = c
		local a = Instance.new("TextLabel"); a.Size = UDim2.new(1, -24, 0, 32); a.Position = UDim2.fromOffset(12, 10); a.BackgroundTransparency = 1; a.Font = Enum.Font.GothamBlack; a.TextSize = 28; a.RichText = true; a.Text = "<i>" .. pos.id .. "</i>"; a.TextColor3 = Color3.fromHex("#FFFFFF"); a.TextXAlignment = Enum.TextXAlignment.Left; a.Parent = c
		local n = Instance.new("TextLabel"); n.Size = UDim2.new(1, -24, 0, 16); n.Position = UDim2.fromOffset(12, 58); n.BackgroundTransparency = 1; n.Font = Enum.Font.GothamBold; n.TextSize = 12; n.Text = string.upper(pos.name); n.TextColor3 = Color3.fromHex("#FFFFFF"); n.TextXAlignment = Enum.TextXAlignment.Left; n.Parent = c
		local r = Instance.new("TextLabel"); r.Size = UDim2.new(1, -24, 0, 15); r.Position = UDim2.fromOffset(12, 76); r.BackgroundTransparency = 1; r.Font = Enum.Font.Gotham; r.TextSize = 11; r.Text = pos.role; r.TextColor3 = Color3.fromHex("#E2E8F0"); r.TextXAlignment = Enum.TextXAlignment.Left; r.Parent = c
		c.MouseButton1Click:Connect(function() st.pos = pos; emit(); rerender() end)
	end
	det.cat.Text = "YOUR POSITION"; det.tit.Text = "<i>" .. st.pos.name .. "</i>"; det.desc.Text = st.pos.desc; Data.clear(det.body)
end

function M.renderStep2(host: ScrollingFrame, st: any, det: any, emit: () -> (), rerender: () -> ())
	local ll = Instance.new("UIListLayout"); ll.Padding = UDim.new(0, 8); ll.Parent = host
	for i, s in ipairs(Data.STYLES) do
		local on = (st.style.name == s.name)
		local c = Instance.new("TextButton"); c.Size = UDim2.new(1, -4, 0, 74); c.BackgroundColor3 = on and Color3.fromHex("#123524") or Color3.fromHex("#0D121C"); c.Text = ""; c.AutoButtonColor = false; c.LayoutOrder = i; c.Parent = host
		Data.corner(c, 14); Data.stroke(c, on and "#FFFFFF" or "#293347", on and 1.8 or 1)
		local t = Instance.new("TextLabel"); t.Size = UDim2.new(1, -24, 0, 22); t.Position = UDim2.fromOffset(14, 10); t.BackgroundTransparency = 1; t.Font = Enum.Font.GothamBlack; t.TextSize = 15; t.RichText = true; t.Text = "<i>" .. s.name .. "</i>"; t.TextColor3 = Color3.fromHex("#FFFFFF"); t.TextXAlignment = Enum.TextXAlignment.Left; t.Parent = c
		local d = Instance.new("TextLabel"); d.Size = UDim2.new(1, -24, 0, 16); d.Position = UDim2.fromOffset(14, 34); d.BackgroundTransparency = 1; d.Font = Enum.Font.Gotham; d.TextSize = 11; d.Text = s.desc; d.TextColor3 = Color3.fromHex("#CBD5E1"); d.TextXAlignment = Enum.TextXAlignment.Left; d.Parent = c
		c.MouseButton1Click:Connect(function() st.style = s; emit(); rerender() end)
	end
	det.cat.Text = string.upper(st.pos.name); det.tit.Text = "<i>" .. st.style.name .. "</i>"; det.desc.Text = st.style.desc; Data.showBars(det.body, st.style.bars)
end

function M.renderStep3(host: ScrollingFrame, st: any, det: any, emit: () -> (), rerender: () -> ())
	local ll = Instance.new("UIListLayout"); ll.Padding = UDim.new(0, 8); ll.Parent = host
	local function row(lbl: string, val: string, dec: () -> (), inc: () -> ())
		local r = Instance.new("Frame"); r.Size = UDim2.new(1, -4, 0, 62); r.BackgroundColor3 = Color3.fromHex("#0D121C"); r.Parent = host; Data.corner(r, 14); Data.stroke(r, "#293347", 1)
		local l = Instance.new("TextLabel"); l.Size = UDim2.fromOffset(140, 14); l.Position = UDim2.fromOffset(14, 8); l.BackgroundTransparency = 1; l.Font = Enum.Font.GothamBold; l.TextSize = 10; l.TextColor3 = Color3.fromHex("#94A3B8"); l.Text = lbl; l.TextXAlignment = Enum.TextXAlignment.Left; l.Parent = r
		local v = Instance.new("TextLabel"); v.Size = UDim2.fromOffset(140, 24); v.Position = UDim2.fromOffset(14, 24); v.BackgroundTransparency = 1; v.Font = Enum.Font.GothamBlack; v.TextSize = 19; v.RichText = true; v.Text = "<i>" .. val .. "</i>"; v.TextColor3 = Color3.fromHex("#FFFFFF"); v.TextXAlignment = Enum.TextXAlignment.Left; v.Parent = r
		local b1 = Instance.new("TextButton"); b1.Size = UDim2.fromOffset(30, 30); b1.Position = UDim2.new(1, -80, 0.5, 0); b1.AnchorPoint = Vector2.new(0, 0.5); b1.BackgroundColor3 = Color3.fromHex("#1E293B"); b1.Font = Enum.Font.GothamBlack; b1.TextSize = 17; b1.TextColor3 = Color3.fromHex("#FFFFFF"); b1.Text = "-"; b1.Parent = r; Data.corner(b1, 15)
		local b2 = Instance.new("TextButton"); b2.Size = UDim2.fromOffset(30, 30); b2.Position = UDim2.new(1, -40, 0.5, 0); b2.AnchorPoint = Vector2.new(0, 0.5); b2.BackgroundColor3 = Color3.fromHex("#1E293B"); b2.Font = Enum.Font.GothamBlack; b2.TextSize = 17; b2.TextColor3 = Color3.fromHex("#FFFFFF"); b2.Text = "+"; b2.Parent = r; Data.corner(b2, 15)
		b1.MouseButton1Click:Connect(function() dec(); emit(); rerender() end)
		b2.MouseButton1Click:Connect(function() inc(); emit(); rerender() end)
	end
	row("HEIGHT", string.format("%d'%d\"", math.floor(st.h / 12), st.h % 12), function() st.h = math.max(68, st.h - 1) end, function() st.h = math.min(78, st.h + 1) end)
	row("WEIGHT", tostring(st.w) .. " LBS", function() st.w = math.max(170, st.w - 5) end, function() st.w = math.min(265, st.w + 5) end)
	row("HANDED", st.hand, function() st.hand = "LEFT" end, function() st.hand = "RIGHT" end)
	det.cat.Text = st.pos.name .. " · " .. st.style.name; det.tit.Text = "<i>YOUR FRAME</i>"; det.desc.Text = string.format("%d'%d\" · %d LBS · %s HANDED", math.floor(st.h / 12), st.h % 12, st.w, st.hand); Data.showBars(det.body, st.style.bars)
end

return M
]=]

local m = Instance.new("ModuleScript"); m.Name = "CreatorSteps"; m.Source = src; m.Parent = mods
print("[GridironUI 13] Installed CreatorSteps.")

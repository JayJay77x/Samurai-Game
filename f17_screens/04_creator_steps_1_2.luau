-- 04_creator_steps_1_2.luau
-- Edit-mode idempotent chunk: installs GridironUIModules.CreatorSteps12 (Steps 1 & 2).

local StarterGui = game:GetService("StarterGui")
local mods = StarterGui:WaitForChild("GridironUI"):WaitForChild("GridironUIModules")
local old = mods:FindFirstChild("CreatorSteps12")
if old then old:Destroy() end

local src = [=[
local D = require(script.Parent:WaitForChild("CreatorData"))
local M = {}

function M.renderStep1(host: ScrollingFrame, st: any, det: any, emit: () -> (), rerender: () -> ())
	D.mk("UIGridLayout", host, { CellSize = UDim2.new(0.482, 0, 0, 124), CellPadding = UDim2.new(0.032, 0, 0, 10), SortOrder = Enum.SortOrder.LayoutOrder })
	for i, pos in ipairs(D.POS) do
		local on = (st.pos.id == pos.id)
		local c = D.mk("TextButton", host, { BackgroundColor3 = Color3.fromHex(pos.top), Text = "", AutoButtonColor = false, LayoutOrder = i })
		D.corner(c, 14); D.stroke(c, on and "#FFFFFF" or "#334155", on and 2.2 or 1.1, on and 0 or 0.25)
		D.mk("UIGradient", c, { Rotation = 135, Color = ColorSequence.new(Color3.fromHex(pos.top), Color3.fromHex(pos.bot)) })
		D.mk("TextLabel", c, { Size = UDim2.new(1, -24, 0, 36), Position = UDim2.fromOffset(14, 12), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 30, RichText = true, Text = "<i>" .. pos.id .. "</i>", TextColor3 = Color3.new(1, 1, 1), TextXAlignment = Enum.TextXAlignment.Left })
		D.mk("TextLabel", c, { Size = UDim2.new(1, -24, 0, 16), Position = UDim2.fromOffset(14, 66), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 12, RichText = true, Text = "<i>" .. string.upper(pos.name) .. "</i>", TextColor3 = Color3.new(1, 1, 1), TextXAlignment = Enum.TextXAlignment.Left })
		D.mk("TextLabel", c, { Size = UDim2.new(1, -24, 0, 16), Position = UDim2.fromOffset(14, 86), BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 11, Text = pos.role, TextColor3 = Color3.fromHex("#E2E8F0"), TextXAlignment = Enum.TextXAlignment.Left })
		c.MouseButton1Click:Connect(function() st.pos = pos; emit(); rerender() end)
	end
	det.cat.Text = "YOUR POSITION"; det.tit.Text = "<i>" .. st.pos.name .. "</i>"; det.desc.Text = st.pos.desc; D.clear(det.body)
	D.mk("TextLabel", det.body, { Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = Color3.fromHex("#94A3B8"), Text = "Next: pick how you play " .. st.pos.name .. ".", TextXAlignment = Enum.TextXAlignment.Left })
end

function M.renderStep2(host: ScrollingFrame, st: any, det: any, emit: () -> (), rerender: () -> ())
	D.mk("UIListLayout", host, { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder })
	for i, s in ipairs(D.STYLES) do
		local on = (st.style.name == s.name)
		local c = D.mk("TextButton", host, { Size = UDim2.new(1, -4, 0, 84), BackgroundColor3 = on and Color3.fromHex("#0F2D1E") or Color3.fromHex("#0D121C"), Text = "", AutoButtonColor = false, LayoutOrder = i })
		D.corner(c, 14); D.stroke(c, on and "#FFFFFF" or "#293347", on and 2 or 1.1)
		D.mk("TextLabel", c, { Size = UDim2.new(1, -24, 0, 20), Position = UDim2.fromOffset(14, 10), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 15, RichText = true, Text = "<i>" .. s.name .. "</i>", TextColor3 = Color3.new(1, 1, 1), TextXAlignment = Enum.TextXAlignment.Left })
		D.mk("TextLabel", c, { Size = UDim2.new(1, -24, 0, 15), Position = UDim2.fromOffset(14, 30), BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 11, Text = s.desc, TextColor3 = Color3.fromHex("#CBD5E1"), TextXAlignment = Enum.TextXAlignment.Left })
		local row = D.mk("Frame", c, { Size = UDim2.new(1, -24, 0, 24), Position = UDim2.fromOffset(14, 50), BackgroundTransparency = 1 })
		D.mk("UIListLayout", row, { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6) })
		for _, pl in ipairs(s.pills) do
			local pf = D.mk("Frame", row, { Size = UDim2.fromOffset(104, 22), BackgroundColor3 = Color3.fromHex("#090D16"), BackgroundTransparency = 0.25 }); D.corner(pf, 11)
			D.mk("TextLabel", pf, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 10, RichText = true, Text = '<font color="#FACC15">' .. pl[1] .. "</font> " .. pl[2], TextColor3 = Color3.fromHex("#E2E8F0") })
		end
		c.MouseButton1Click:Connect(function() st.style = s; emit(); rerender() end)
	end
	local sp = D.mk("Frame", host, { Size = UDim2.new(1, -4, 0, 42), BackgroundTransparency = 1, LayoutOrder = 10 })
	D.mk("TextLabel", sp, { Size = UDim2.fromOffset(122, 30), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Color3.fromHex("#CBD5E1"), Text = "SECOND POSITION", TextXAlignment = Enum.TextXAlignment.Left })
	local pb = D.mk("Frame", sp, { Size = UDim2.new(1, -126, 0, 30), Position = UDim2.fromOffset(126, 0), BackgroundTransparency = 1 })
	D.mk("UIListLayout", pb, { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6) })
	for _, code in ipairs({ "RB", "CB", "S", "DL" }) do
		local on = (st.secPos == code)
		local b = D.mk("TextButton", pb, { Size = UDim2.fromOffset(48, 28), BackgroundColor3 = on and Color3.new(1, 1, 1) or Color3.fromHex("#111722"), Font = Enum.Font.GothamBlack, TextSize = 11, TextColor3 = on and Color3.fromHex("#090D16") or Color3.fromHex("#CBD5E1"), Text = code, AutoButtonColor = false })
		D.corner(b, 14); D.stroke(b, on and "#FFFFFF" or "#293347", 1)
		b.MouseButton1Click:Connect(function() st.secPos = code; emit(); rerender() end)
	end
	det.cat.Text = string.upper(st.pos.name); det.tit.Text = "<i>" .. st.style.name .. "</i>"; det.desc.Text = st.style.desc; D.showBars(det.body, st.style.bars, st.style.weak)
end

return M
]=]

local m = Instance.new("ModuleScript"); m.Name = "CreatorSteps12"; m.Source = src; m.Parent = mods
print("[f17_screens 04] Installed CreatorSteps12.")

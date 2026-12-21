-- 05a_creator_step3_body.luau
-- Idempotent chunk: installs GridironUIModules.CreatorStep3 (Step 3 Height/Wingspan/Weight/BodyType live cap tradeoffs).

local mods = game:GetService("StarterGui"):WaitForChild("GridironUI"):WaitForChild("GridironUIModules")
local old = mods:FindFirstChild("CreatorStep3"); if old then old:Destroy() end

local src = [=[
local D = require(script.Parent:WaitForChild("CreatorData"))
local R = require(script.Parent:WaitForChild("CreatorRules"))
local H, U, UO, V2 = Color3.fromHex, UDim2.new, UDim2.fromOffset, Vector2.new
local FB, FBL, FR, XL = Enum.Font.GothamBold, Enum.Font.GothamBlack, Enum.Font.Gotham, Enum.TextXAlignment.Left
local M = {}

local function ftIn(inches: number): string return string.format("%d'%d\"", math.floor(inches / 12), inches % 12) end

function M.renderStep3(host: ScrollingFrame, st: any, det: any, emit: () -> (), rerender: () -> ())
	D.mk("UIListLayout", host, { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder })
	local Pos = R.positions()
	local phys = Pos and Pos.GetPhysical and Pos.GetPhysical(st.pos.id)
	local hMin, hMax = (phys and phys.height[1]) or 68, (phys and phys.height[2]) or 78
	local wMin, wMax = (phys and phys.weight[1]) or 170, (phys and phys.weight[2]) or 265
	st.h = math.clamp(st.h, hMin, hMax)
	local wsR = R.wingspanRange(st.pos.id, st.h)
	st.ws = math.clamp(st.ws, wsR.min, wsR.max)
	st.w = math.clamp(st.w, wMin, wMax)

	local function slider(ord: number, lbl: string, valTxt: string, sub: string, frac: number, dec: () -> (), inc: () -> ())
		local r = D.mk("Frame", host, { Size = U(1, -4, 0, 68), BackgroundColor3 = H("#0D121C"), LayoutOrder = ord }); D.corner(r, 14); D.stroke(r, "#293347", 1.1)
		D.mk("TextLabel", r, { Size = UO(130, 14), Position = UO(14, 7), BackgroundTransparency = 1, Font = FB, TextSize = 10, TextColor3 = H("#94A3B8"), Text = lbl, TextXAlignment = XL })
		D.mk("TextLabel", r, { Size = UO(130, 22), Position = UO(14, 21), BackgroundTransparency = 1, Font = FBL, TextSize = 19, RichText = true, Text = "<i>" .. valTxt .. "</i>", TextColor3 = Color3.new(1, 1, 1), TextXAlignment = XL })
		D.mk("TextLabel", r, { Size = UO(190, 14), Position = UO(14, 48), BackgroundTransparency = 1, Font = FR, TextSize = 10, TextColor3 = H("#94A3B8"), Text = sub, TextXAlignment = XL })
		local b1 = D.mk("TextButton", r, { Size = UO(26, 26), Position = U(1, -158, 0.5, 0), AnchorPoint = V2(0, 0.5), BackgroundColor3 = H("#1E293B"), Font = FBL, TextSize = 15, TextColor3 = Color3.new(1, 1, 1), Text = "-" }); D.corner(b1, 13)
		local tr = D.mk("Frame", r, { Size = UO(80, 6), Position = U(1, -124, 0.5, 0), AnchorPoint = V2(0, 0.5), BackgroundColor3 = H("#1E293B"), BorderSizePixel = 0 }); D.corner(tr, 3)
		D.corner(D.mk("Frame", tr, { Size = U(math.clamp(frac, 0.05, 1), 0, 1, 0), BackgroundColor3 = H("#FACC15"), BorderSizePixel = 0 }), 3)
		local b2 = D.mk("TextButton", r, { Size = UO(26, 26), Position = U(1, -36, 0.5, 0), AnchorPoint = V2(0, 0.5), BackgroundColor3 = H("#1E293B"), Font = FBL, TextSize = 15, TextColor3 = Color3.new(1, 1, 1), Text = "+" }); D.corner(b2, 13)
		b1.MouseButton1Click:Connect(function() dec(); emit(); rerender() end); b2.MouseButton1Click:Connect(function() inc(); emit(); rerender() end)
	end
	local function pills(ord: number, lbl: string, cur: string, opts: { string }, pick: (string) -> ())
		local r = D.mk("Frame", host, { Size = U(1, -4, 0, 58), BackgroundColor3 = H("#0D121C"), LayoutOrder = ord }); D.corner(r, 14); D.stroke(r, "#293347", 1.1)
		D.mk("TextLabel", r, { Size = UO(104, 14), Position = UO(14, 9), BackgroundTransparency = 1, Font = FB, TextSize = 10, TextColor3 = H("#94A3B8"), Text = lbl, TextXAlignment = XL })
		D.mk("TextLabel", r, { Size = UO(104, 22), Position = UO(14, 23), BackgroundTransparency = 1, Font = FBL, TextSize = 14, RichText = true, Text = "<i>" .. string.upper(cur) .. "</i>", TextColor3 = Color3.new(1, 1, 1), TextXAlignment = XL })
		local grp = D.mk("Frame", r, { Size = U(1, -122, 0, 28), Position = U(1, -10, 0.5, 0), AnchorPoint = V2(1, 0.5), BackgroundTransparency = 1 })
		D.mk("UIListLayout", grp, { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right, Padding = UDim.new(0, 4) })
		for _, o in ipairs(opts) do
			local on = (cur == o)
			local b = D.mk("TextButton", grp, { Size = UO(#opts >= 4 and 64 or 68, 26), BackgroundColor3 = on and Color3.new(1, 1, 1) or H("#111722"), Font = FB, TextSize = 9, TextColor3 = on and H("#090D16") or H("#CBD5E1"), Text = string.upper(o), AutoButtonColor = false }); D.corner(b, 13); D.stroke(b, on and "#FFFFFF" or "#293347", 1)
			b.MouseButton1Click:Connect(function() pick(o); emit(); rerender() end)
		end
	end

	slider(1, "HEIGHT", ftIn(st.h), "Taller = better jumping & catch radius", (st.h - hMin) / math.max(1, hMax - hMin), function() st.h = math.max(hMin, st.h - 1) end, function() st.h = math.min(hMax, st.h + 1) end)
	slider(2, "WINGSPAN", ftIn(st.ws), "Longer = higher catch, press & coverage caps", (st.ws - wsR.min) / math.max(1, wsR.max - wsR.min), function() st.ws = math.max(wsR.min, st.ws - 1) end, function() st.ws = math.min(wsR.max, st.ws + 1) end)
	slider(3, "WEIGHT", st.w .. " LBS", "Heavier = stronger, slightly less speed", (st.w - wMin) / math.max(1, wMax - wMin), function() st.w = math.max(wMin, st.w - 5) end, function() st.w = math.min(wMax, st.w + 5) end)
	pills(4, "BODY TYPE", st.bodyType, D.BODY_TYPES, function(v) st.bodyType = v end)
	pills(5, "HANDED", st.hand, { "RIGHT", "LEFT" }, function(v) st.hand = v end)

	local caps = R.getCaps(st)
	local baseCaps = R.getCaps({ pos = st.pos, h = (phys and phys.height[3]) or 72, w = (phys and phys.weight[3]) or 195, ws = ((phys and phys.height[3]) or 72) + 2, bodyType = "Athletic" })
	det.cat.Text = "LIVE CAP TRADEOFFS"; det.tit.Text = string.format("<i>%s · %d lbs · %s WS</i>", ftIn(st.h), st.w, ftIn(st.ws))
	det.desc.Text = st.bodyType .. " build (" .. st.hand .. "-handed). Live cap shifts from BuilderRules:"; D.clear(det.body)
	for i, k in ipairs({ { "Speed", "SPEED CAP" }, { "Agility", "AGILITY CAP" }, { "Strength", "STRENGTH CAP" }, { "Jumping", "JUMPING CAP" }, { "Catching", "CATCHING CAP" }, { "Tackling", "TACKLING CAP" } }) do
		local cVal, diff = caps[k[1]] or 80, (caps[k[1]] or 80) - (baseCaps[k[1]] or 80)
		local row = D.mk("Frame", det.body, { Size = U(1, 0, 0, 24), BackgroundColor3 = H("#111726"), LayoutOrder = i }); D.corner(row, 7)
		D.mk("TextLabel", row, { Size = U(0.58, 0, 1, 0), Position = UO(10, 0), BackgroundTransparency = 1, Font = FB, TextSize = 10, TextColor3 = H("#CBD5E1"), Text = k[2], TextXAlignment = XL })
		D.mk("TextLabel", row, { Size = U(0.38, 0, 1, 0), Position = U(1, -10, 0, 0), AnchorPoint = V2(1, 0), BackgroundTransparency = 1, Font = FBL, TextSize = 11, TextColor3 = H(diff > 0 and "#22C55E" or (diff < 0 and "#F43F5E" or "#F8FAFC")), Text = tostring(cVal) .. (diff ~= 0 and string.format(" (%+d)", diff) or ""), TextXAlignment = Enum.TextXAlignment.Right })
	end
end

return M
]=]

local m = Instance.new("ModuleScript"); m.Name = "CreatorStep3"; m.Source = src; m.Parent = mods
print("[f17_screens 05a] OK")

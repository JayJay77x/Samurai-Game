-- 14_creator_logic.luau
-- Edit-mode idempotent chunk: installs GridironUIModules.CreatorLogic (Steps 4-6 & Creator mount).

local StarterGui = game:GetService("StarterGui")
local mods = StarterGui:WaitForChild("GridironUI"):WaitForChild("GridironUIModules")
local old = mods:FindFirstChild("CreatorLogic")
if old then old:Destroy() end

local src = [=[
local Data = require(script.Parent:WaitForChild("CreatorData"))
local Steps = require(script.Parent:WaitForChild("CreatorSteps"))
local M = {}

function M.mount(cv: Frame, onChange: (any) -> (), onDone: (any) -> ())
	local st = { step = 1, pos = Data.POS[1], style = Data.STYLES[1], h = 72, w = 195, hand = "RIGHT", pts = 1100, stats = { Speed = 75, Catching = 72, Throw = 78, Agility = 74, Defense = 68 } }
	local sb = cv:WaitForChild("StepBar")
	local body = cv:WaitForChild("Body")
	local host = body:WaitForChild("StepHost") :: ScrollingFrame
	local dc = body:WaitForChild("DetailCard")
	local det = { cat = dc:WaitForChild("CategoryTag") :: TextLabel, tit = dc:WaitForChild("DetailTitle") :: TextLabel, desc = dc:WaitForChild("DetailDesc") :: TextLabel, body = dc:WaitForChild("DetailBody") :: ScrollingFrame }
	local ft = cv:WaitForChild("CreatorFooter")
	local autoBtn, resetBtn, backBtn, nextBtn = ft:WaitForChild("AutoSpendBtn") :: TextButton, ft:WaitForChild("ResetBtn") :: TextButton, ft:WaitForChild("StepBackBtn") :: TextButton, ft:WaitForChild("StepNextBtn") :: TextButton
	local ptsHint = ft:WaitForChild("PointsHint") :: TextLabel

	local function ovr(): number
		local s, n = 0, 0
		for _, v in pairs(st.stats) do s += v; n += 1 end
		return math.clamp(math.floor(s / math.max(n, 1) + 5), 65, 99)
	end
	local function emit() onChange({ pos = st.pos.id, style = st.style.name, height = st.h, weight = st.w, ovr = ovr() }) end

	local render: () -> ()
	render = function()
		for i = 1, 6 do
			local p = sb:FindFirstChild("Step_" .. i)
			if p and p:IsA("TextButton") then
				local on = (i == st.step)
				p.BackgroundColor3 = on and Color3.fromHex("#FFFFFF") or Color3.fromHex("#121722")
				p.BackgroundTransparency = on and 0 or 0.18
				local b, l = p:FindFirstChild("Badge") :: TextLabel?, p:FindFirstChild("Label") :: TextLabel?
				if b then b.BackgroundColor3 = on and Color3.fromHex("#090D16") or ((i < st.step) and Color3.fromHex("#22C55E") or Color3.fromHex("#1F2937")) end
				if l then l.TextColor3 = on and Color3.fromHex("#090D16") or Color3.fromHex("#CBD5E1") end
			end
		end
		Data.clear(host)
		for _, ch in ipairs(host:GetChildren()) do if ch:IsA("UIGridLayout") or ch:IsA("UIListLayout") then ch:Destroy() end end
		autoBtn.Visible = (st.step == 5); resetBtn.Visible = (st.step == 5)
		ptsHint.Text = (st.step == 5) and (tostring(st.pts) .. " pts left") or ""
		nextBtn.Text = (st.step == 6) and "Save Build" or "Next"

		if st.step == 1 then Steps.renderStep1(host, st, det, emit, render)
		elseif st.step == 2 then Steps.renderStep2(host, st, det, emit, render)
		elseif st.step == 3 then Steps.renderStep3(host, st, det, emit, render)
		elseif st.step == 4 then
			local ll = Instance.new("UIListLayout"); ll.Padding = UDim.new(0, 8); ll.Parent = host
			local box = Instance.new("TextLabel"); box.Size = UDim2.new(1, -4, 0, 92); box.BackgroundColor3 = Color3.fromHex("#0D121C"); box.Font = Enum.Font.GothamBold; box.TextSize = 13; box.TextWrapped = true; box.TextColor3 = Color3.fromHex("#E2E8F0"); box.Text = "StarterCharacter preview is live in center! Drag to rotate. Equip GD clothes & gear in Store / Locker."; box.Parent = host; Data.corner(box, 14); Data.stroke(box, "#293347", 1)
			det.cat.Text = "GOOD TO KNOW"; det.tit.Text = "<i>CLOTHES & GEAR</i>"; det.desc.Text = "Shirts, shorts, and cleats go on in Store / Locker without changing your ratings."; Data.clear(det.body)
		elseif st.step == 5 then
			local ll = Instance.new("UIListLayout"); ll.Padding = UDim.new(0, 8); ll.Parent = host
			for _, k in ipairs({ "Speed", "Catching", "Throw", "Agility", "Defense" }) do
				local r = Instance.new("Frame"); r.Size = UDim2.new(1, -4, 0, 50); r.BackgroundColor3 = Color3.fromHex("#0D121C"); r.Parent = host; Data.corner(r, 12); Data.stroke(r, "#293347", 1)
				local l = Instance.new("TextLabel"); l.Size = UDim2.fromOffset(110, 50); l.Position = UDim2.fromOffset(14, 0); l.BackgroundTransparency = 1; l.Font = Enum.Font.GothamBold; l.TextSize = 13; l.TextColor3 = Color3.fromHex("#F8FAFC"); l.Text = string.upper(k); l.TextXAlignment = Enum.TextXAlignment.Left; l.Parent = r
				local v = Instance.new("TextLabel"); v.Size = UDim2.fromOffset(44, 50); v.Position = UDim2.new(1, -134, 0, 0); v.BackgroundTransparency = 1; v.Font = Enum.Font.GothamBlack; v.TextSize = 19; v.TextColor3 = Color3.fromHex("#FACC15"); v.Text = tostring(st.stats[k]); v.Parent = r
				local b1 = Instance.new("TextButton"); b1.Size = UDim2.fromOffset(28, 28); b1.Position = UDim2.new(1, -74, 0.5, 0); b1.AnchorPoint = Vector2.new(0, 0.5); b1.BackgroundColor3 = Color3.fromHex("#1E293B"); b1.Font = Enum.Font.GothamBlack; b1.TextSize = 15; b1.TextColor3 = Color3.fromHex("#FFFFFF"); b1.Text = "-"; b1.Parent = r; Data.corner(b1, 14)
				local b2 = Instance.new("TextButton"); b2.Size = UDim2.fromOffset(28, 28); b2.Position = UDim2.new(1, -38, 0.5, 0); b2.AnchorPoint = Vector2.new(0, 0.5); b2.BackgroundColor3 = Color3.fromHex("#22C55E"); b2.Font = Enum.Font.GothamBlack; b2.TextSize = 15; b2.TextColor3 = Color3.fromHex("#052E16"); b2.Text = "+"; b2.Parent = r; Data.corner(b2, 14)
				b1.MouseButton1Click:Connect(function() if st.stats[k] > 50 then st.stats[k] -= 2; st.pts += 20; emit(); render() end end)
				b2.MouseButton1Click:Connect(function() if st.stats[k] < 99 and st.pts >= 20 then st.stats[k] += 2; st.pts -= 20; emit(); render() end end)
			end
			det.cat.Text = "RATINGS · " .. tostring(ovr()) .. " OVR"; det.tit.Text = "<i>SPEND YOUR POINTS</i>"; det.desc.Text = "Boost your attributes or tap Auto Spend."; Data.showBars(det.body, { st.stats.Speed, st.stats.Throw, st.stats.Catching, st.stats.Agility, st.stats.Defense })
		else
			local ll = Instance.new("UIListLayout"); ll.Padding = UDim.new(0, 8); ll.Parent = host
			local c = Instance.new("TextLabel"); c.Size = UDim2.new(1, -4, 0, 120); c.BackgroundColor3 = Color3.fromHex("#0D121C"); c.Font = Enum.Font.GothamBold; c.TextSize = 14; c.TextWrapped = true; c.TextColor3 = Color3.fromHex("#FFFFFF")
			c.Text = string.format("%s · %s\n%d OVR · %d'%d\" · %d LBS\nReady for Gridiron Park!", st.pos.id, st.style.name, ovr(), math.floor(st.h / 12), st.h % 12, st.w); c.Parent = host; Data.corner(c, 14); Data.stroke(c, "#22C55E", 1.5)
			det.cat.Text = "BUILD COMPLETE"; det.tit.Text = "<i>" .. st.style.name .. "</i>"; det.desc.Text = "Click Save Build to lock in this slot."; Data.showBars(det.body, { st.stats.Speed, st.stats.Throw, st.stats.Catching, st.stats.Agility, st.stats.Defense })
		end
	end

	for i = 1, 6 do
		local p = sb:FindFirstChild("Step_" .. i)
		if p and p:IsA("TextButton") then p.MouseButton1Click:Connect(function() st.step = i; render() end) end
	end
	autoBtn.MouseButton1Click:Connect(function() for k in pairs(st.stats) do st.stats[k] = 90 end; st.pts = 100; emit(); render() end)
	resetBtn.MouseButton1Click:Connect(function() st.stats = { Speed = 75, Catching = 72, Throw = 78, Agility = 74, Defense = 68 }; st.pts = 1100; emit(); render() end)
	backBtn.MouseButton1Click:Connect(function() if st.step > 1 then st.step -= 1; render() else onDone(nil) end end)
	nextBtn.MouseButton1Click:Connect(function() if st.step < 6 then st.step += 1; render() else onDone({ pos = st.pos.id, style = st.style.name, height = st.h, weight = st.w, ovr = ovr() }) end end)

	render(); emit()
end

return M
]=]

local m = Instance.new("ModuleScript"); m.Name = "CreatorLogic"; m.Source = src; m.Parent = mods
print("[GridironUI 14] Installed CreatorLogic.")

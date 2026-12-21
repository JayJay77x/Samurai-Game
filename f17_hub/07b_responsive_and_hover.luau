-- f17_hub/07b_responsive_and_hover.luau
-- Installs GridironUIModules.ResponsiveAndHover: full 390x844 portrait + desktop responsive layout
-- for Header, NavBar, BottomBar, CardGrid, and ActiveBuildCard, plus smooth TweenService card hover glow.

local mods = game:GetService("StarterGui"):WaitForChild("GridironUI"):WaitForChild("GridironUIModules")
local o = mods:FindFirstChild("ResponsiveAndHover"); if o then o:Destroy() end

local src = [=[
local GS, TS = game:GetService("GuiService"), game:GetService("TweenService")
local U2, UO = UDim2.new, UDim2.fromOffset
local M = {}

local TAB_W = {
	Tab_HOME = { 64, 86 }, Tab_MYPLAYER = { 92, 112 }, Tab_PLAY = { 60, 82 },
	Tab_STORE = { 68, 88 }, Tab_SEASON = { 104, 124 }, Tab_SETTINGS = { 86, 104 },
}

function M.fitViewport(root: Frame, sc: UIScale, hdr: Frame, hDiv: Frame?, nav: GuiObject, views: Frame, grid: Frame, ac: Frame)
	local cam = workspace.CurrentCamera
	if not cam then return end
	local vp = cam.ViewportSize
	local mob = vp.X < vp.Y
	local s = mob and math.clamp(vp.X / 540, 0.42, 0.92) or math.clamp(math.min(vp.X / 1280, vp.Y / 720), 0.56, 1.12)
	sc.Scale = s; root.Size = UDim2.fromScale(1 / s, 1 / s)
	local pad, sy = mob and 16 or 32, math.max(60, math.ceil((GS:GetGuiInset().Y + 10) / s))

	hdr.Position = UO(pad, sy); hdr.Size = U2(1, -pad * 2, 0, mob and 52 or 56)
	for _, n in ipairs({ "BrandDivider", "PageTitle", "PageSubtitle" }) do
		local el = hdr:FindFirstChild(n)
		if el and el:IsA("GuiObject") then el.Visible = not mob end
	end
	local rc = hdr:FindFirstChild("RightCluster")
	if rc and rc:IsA("Frame") then
		rc.Size = UO(mob and 286 or 316, 48)
		local ll = rc:FindFirstChildOfClass("UIListLayout")
		if ll then ll.Padding = UDim.new(0, mob and 5 or 8) end
		for nm, ww in pairs({ CoinsPill = { 80, 86 }, RepPill = { 50, 54 }, ProfileChip = { 142, 148 } }) do
			local el = rc:FindFirstChild(nm)
			if el and el:IsA("GuiObject") then el.Size = UO(mob and ww[1] or ww[2], nm == "ProfileChip" and 44 or 34) end
		end
	end
	if hDiv then hDiv.Position = UO(pad, sy + 58) end

	nav.Position = UO(pad, sy + (mob and 58 or 64)); nav.Size = U2(1, -pad * 2, 0, mob and 34 or 38)
	local nll = nav:FindFirstChildOfClass("UIListLayout")
	if nll then nll.Padding = UDim.new(0, mob and 5 or 8) end
	for nm, ww in pairs(TAB_W) do
		local b = nav:FindFirstChild(nm)
		if b and b:IsA("TextButton") then b.Size = UO(mob and ww[1] or ww[2], mob and 30 or 34); b.TextSize = mob and 10 or 11 end
	end

	local bot = root:FindFirstChild("BottomBar")
	if bot and bot:IsA("Frame") then
		bot.Position = U2(0, pad, 1, mob and -12 or -16); bot.Size = U2(1, -pad * 2, 0, mob and 36 or 40)
		local bCfg = { UpdateLogsBtn = { 116, 0, 126, 0 }, DailyRewardsBtn = { 118, 122, 132, 136 }, CodesBtn = { 86, 246, 98, 278 } }
		for nm, cf in pairs(bCfg) do
			local b = bot:FindFirstChild(nm)
			if b and b:IsA("TextButton") then
				b.Size = UO(mob and cf[1] or cf[3], mob and 34 or 36)
				b.Position = U2(0, mob and cf[2] or cf[4], 0.5, 0); b.TextSize = mob and 11 or 12
			end
		end
		local bk = bot:FindFirstChild("BackBtn")
		if bk and bk:IsA("TextButton") then bk.Size = UO(mob and 96 or 100, mob and 34 or 36) end
	end

	views.Position = UO(pad, sy + (mob and 100 or 118)); views.Size = U2(1, -pad * 2, 1, -(sy + (mob and 156 or 178))); views.ClipsDescendants = false
	grid.Position = mob and U2(0, 0, 0.40, 0) or UO(0, 0)
	grid.Size = mob and U2(1, 0, 0.49, 0) or U2(0.54, 0, 1, 0)
	grid:SetAttribute("ResponsiveApplied", true)
	local gl = grid:FindFirstChildOfClass("UIGridLayout")
	local vw, vh = vp.X / s - pad * 2, vp.Y / s - (sy + (mob and 156 or 178))
	local gw = vw * (mob and 1 or 0.54) - 8
	local gh = vh * (mob and 0.49 or 1) - 8
	local oneCol = mob and gw < 340
	local gp = oneCol and 8 or (mob and 12 or 18)
	if gl then
		gl.FillDirection = Enum.FillDirection.Horizontal
		gl.FillDirectionMaxCells = oneCol and 1 or 2
		gl.CellPadding = UO(oneCol and 0 or gp, gp)
		gl.CellSize = oneCol and U2(1, 0, 0.25, -6) or U2(0.5, -gp * 0.5, 0.5, -gp * 0.5)
	end
	local cellH = oneCol and (gh * 0.25 - 6) or (gh * 0.5 - gp * 0.5)
	local tight = oneCol or cellH < 96
	local ctaW = mob and 52 or 64
	local topH = tight and 18 or 22
	for _, c in ipairs(grid:GetChildren()) do
		if c:IsA("TextButton") then
			local t, sb, cta, pill = c:FindFirstChild("Title"), c:FindFirstChild("Sub"), c:FindFirstChild("ActionBtn"), c:FindFirstChild("StatusPill")
			local hasCta = cta ~= nil and cta:IsA("TextButton")
			if hasCta then
				(cta :: TextButton).Size = UO(ctaW, topH)
				(cta :: TextButton).Position = U2(1, -8, 0, tight and 5 or 8)
			end
			if pill and pill:IsA("Frame") then
				pill.Position = UO(8, tight and 5 or 8)
				pill.Size = U2(1, hasCta and -(ctaW + 22) or -16, 0, topH)
				local ps = pill:FindFirstChildOfClass("UISizeConstraint")
				if ps then ps.MinSize = Vector2.new(0, topH); ps.MaxSize = Vector2.new(116, topH) end
			end
			if t and t:IsA("TextLabel") then
				t.TextSize = tight and 15 or (mob and 18 or 22)
				t.Position = U2(0, 8, 1, tight and -44 or -66)
				t.Size = U2(1, -16, 0, tight and 18 or 26)
			end
			if sb and sb:IsA("TextLabel") then
				sb.TextSize = tight and 9 or (mob and 10 or 11)
				sb.Position = U2(0, 8, 1, tight and -25 or -39)
				sb.Size = U2(1, -16, 0, tight and 22 or 34)
			end
		end
	end
	ac.AnchorPoint = Vector2.new(mob and 0 or 1, 1)
	ac.Position = U2(mob and 0 or 1, 0, 1, 0)
	ac.Size = mob and U2(1, 0, 0, 82) or U2(0.41, 0, 0, 90)
end

local hoverBound: { [Instance]: boolean } = {}
function M.bindCardHovers(grid: Frame)
	local ti = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	for _, c in ipairs(grid:GetChildren()) do
		if c:IsA("TextButton") and not hoverBound[c] and c:GetAttribute("HoverBound") ~= true then
			hoverBound[c] = true
			c:SetAttribute("HoverBound", true)
			c.Destroying:Connect(function() hoverBound[c] = nil end)
			local st = c:FindFirstChildOfClass("UIStroke")
			local hs = c:FindFirstChild("HoverScale")
			if st then
				local bc, bt, btr = st.Color, st.Thickness, st.Transparency
				local acc = c:GetAttribute("AccentHex")
				local hc = (c:GetAttribute("IsPrimary") == true or type(acc) ~= "string") and Color3.fromHex("#FFFFFF") or Color3.fromHex(acc)
				c.MouseEnter:Connect(function()
					TS:Create(st, ti, { Color = hc, Thickness = 2.2, Transparency = 0 }):Play()
					if hs and hs:IsA("UIScale") then TS:Create(hs, ti, { Scale = 1.018 }):Play() end
				end)
				c.MouseLeave:Connect(function()
					TS:Create(st, ti, { Color = bc, Thickness = bt, Transparency = btr }):Play()
					if hs and hs:IsA("UIScale") then TS:Create(hs, ti, { Scale = 1 }):Play() end
				end)
			end
		end
	end
end

function M.groundRig(stage: Instance, rig: Model)
	local tf = stage:FindFirstChild("TurfField", true) or stage:FindFirstChild("Turf", true)
	if not tf then return end
	local top = tf:IsA("BasePart") and (tf.Position.Y + tf.Size.Y * 0.5) or -math.huge
	if not tf:IsA("BasePart") then
		for _, p in ipairs(tf:GetDescendants()) do if p:IsA("BasePart") then top = math.max(top, p.Position.Y + p.Size.Y * 0.5) end end
	end
	if top <= -1e9 then return end
	local fy = math.huge
	for _, fn in ipairs({ "LeftFoot", "RightFoot" }) do
		local f = rig:FindFirstChild(fn, true)
		if f and f:IsA("BasePart") then fy = math.min(fy, f.Position.Y - f.Size.Y * 0.5) end
	end
	if fy == math.huge then local c, z = rig:GetBoundingBox(); fy = c.Position.Y - z.Y * 0.5 end
	local p = rig:GetPivot()
	local ty = top + (p.Position.Y - fy)
	if math.abs(p.Position.Y - ty) > 0.02 then
		rig:PivotTo(CFrame.new(p.Position.X, ty, p.Position.Z) * (p - p.Position))
		rig:SetAttribute("BasePivotY", ty)
	end
end

return M
]=]

local m = Instance.new("ModuleScript"); m.Name = "ResponsiveAndHover"; m.Source = src; m.Parent = mods
print("[f17_hub 07b] OK")

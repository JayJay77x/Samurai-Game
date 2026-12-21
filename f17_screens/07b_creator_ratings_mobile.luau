-- 07b_creator_ratings_mobile.luau
-- Idempotent chunk: installs GridironUIModules.CreatorStep5Mobile (Portrait/Phone pinned Points+OVR+tappable Badges, category switcher, thumb-size rows).

local mods = game:GetService("StarterGui"):WaitForChild("GridironUI"):WaitForChild("GridironUIModules")
local old = mods:FindFirstChild("CreatorStep5Mobile"); if old then old:Destroy() end

local src = [=[
local D = require(script.Parent:WaitForChild("CreatorData"))
local H, U, UO, V2 = Color3.fromHex, UDim2.new, UDim2.fromOffset, Vector2.new
local FB, FBL, FR, XL = Enum.Font.GothamBold, Enum.Font.GothamBlack, Enum.Font.Gotham, Enum.TextXAlignment.Left
local M = {}

local function commas(n: number): string
	local s = tostring(math.floor(n)):reverse():gsub("(%d%d%d)", "%1,"):reverse()
	return (s:sub(1, 1) == ",") and s:sub(2) or s
end
local function lb(p: Instance, pr: { [string]: any }) pr.BackgroundTransparency = pr.BackgroundTransparency or 1; pr.TextColor3 = pr.TextColor3 or Color3.new(1, 1, 1); return D.mk("TextLabel", p, pr) end

function M.renderMobile(host: ScrollingFrame, st: any, caps: { [string]: number }, pts: any, counts: { [string]: number }, stepAttr: any, emit: () -> (), rerender: () -> ())
	D.mk("UIListLayout", host, { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder })
	local ovrVal, badgeTot = pts.potentialOVR, counts.Total or 0
	local top = D.mk("Frame", host, { Size = U(1, -4, 0, 56), BackgroundColor3 = H("#0A101D"), LayoutOrder = 1 }); D.corner(top, 12); D.stroke(top, "#2A354D", 1.1)
	lb(top, { Size = UO(104, 14), Position = UO(12, 6), Font = FB, TextSize = 9, TextColor3 = H("#94A3B8"), Text = "POINTS LEFT", TextXAlignment = XL })
	lb(top, { Size = UO(104, 26), Position = UO(12, 20), Font = FBL, TextSize = 20, Text = commas(pts.remaining), TextXAlignment = XL })
	local bt = D.mk("TextButton", top, { Size = UO(104, 32), Position = U(1, -10, 0.5, 0), AnchorPoint = V2(1, 0.5), BackgroundColor3 = H("#11192B"), Font = FBL, TextSize = 11, TextColor3 = H("#FACC15"), Text = "BADGES · " .. badgeTot, AutoButtonColor = false })
	D.corner(bt, 16); D.stroke(bt, "#FACC15", 1, 0.4); bt.MouseButton1Click:Connect(function() st.showBadges = not st.showBadges; rerender() end)
	local ot = D.mk("Frame", top, { Size = U(1, -242, 0, 8), Position = U(0, 122, 0.5, 6), BackgroundColor3 = H("#1E293B"), BorderSizePixel = 0 }); D.corner(ot, 4)
	D.corner(D.mk("Frame", ot, { Size = U(math.clamp((ovrVal - 25) / 74, 0.05, 1), 0, 1, 0), BackgroundColor3 = H(ovrVal >= 99 and "#22C55E" or "#FACC15"), BorderSizePixel = 0 }), 4)
	lb(top, { Size = U(1, -242, 0, 16), Position = U(0, 122, 0, 8), Font = FBL, TextSize = 11, TextColor3 = H(ovrVal >= 99 and "#22C55E" or "#FACC15"), Text = ovrVal .. " / 99 POT OVR" })

	if st.showBadges then
		local bd = D.mk("Frame", host, { Size = U(1, -4, 0, 38), BackgroundColor3 = H("#11192B"), LayoutOrder = 2 }); D.corner(bd, 10); D.stroke(bd, "#2A354D", 1)
		D.mk("UIGridLayout", bd, { CellSize = U(0.195, 0, 1, 0), CellPadding = U(0.006, 0, 0, 0) })
		for _, bm in ipairs({ { "PASS", "Passing" }, { "REC", "Receiving" }, { "BALL", "Ball Carrier" }, { "DEF", "Defense" }, { "PHYS", "Physicals" } }) do
			lb(bd, { Font = FB, TextSize = 9, TextColor3 = H("#E2E8F0"), Text = bm[1] .. ": " .. tostring(counts[bm[2]] or 0) })
		end
	end

	local tabs = D.mk("Frame", host, { Size = U(1, -4, 0, 36), BackgroundTransparency = 1, LayoutOrder = 3 })
	D.mk("UIGridLayout", tabs, { CellSize = U(0.192, 0, 1, 0), CellPadding = U(0.01, 0, 0, 0) })
	st.mCat = st.mCat or "PASSING"
	for _, c in ipairs({ { "PASSING", "PASS", "#38BDF8" }, { "RECEIVING", "REC", "#22C55E" }, { "BALL CARRIER", "BALL", "#F59E0B" }, { "DEFENSE", "DEF", "#EF4444" }, { "PHYSICALS", "PHYS", "#A855F7" } }) do
		local on = (st.mCat == c[1])
		local b = D.mk("TextButton", tabs, { BackgroundColor3 = on and H(c[3]) or H("#111722"), Font = FBL, TextSize = 10, TextColor3 = on and H("#090D16") or H("#CBD5E1"), Text = c[2], AutoButtonColor = false })
		D.corner(b, 10); b.MouseButton1Click:Connect(function() st.mCat = c[1]; rerender() end)
	end

	local items, colHex = D.PHYSICALS, "#A855F7"
	for _, c in ipairs(D.SKILL_CATS) do if c.id == st.mCat then items = c.items; colHex = c.col break end end
	for i, it in ipairs(items) do
		local cap = caps[it.k] or 85; local val = math.min(st.stats[it.k] or 25, cap); st.stats[it.k] = val
		local r = D.mk("Frame", host, { Size = U(1, -4, 0, 52), BackgroundColor3 = H("#0D121C"), LayoutOrder = 3 + i }); D.corner(r, 12); D.stroke(r, "#253147", 1)
		lb(r, { Size = U(0.46, 0, 0, 18), Position = UO(12, 8), Font = FB, TextSize = 12, Text = it.lbl, TextXAlignment = XL })
		lb(r, { Size = U(0.46, 0, 0, 14), Position = UO(12, 28), Font = FR, TextSize = 10, TextColor3 = H("#94A3B8"), Text = "MAX " .. cap, TextXAlignment = XL })
		local bm = D.mk("TextButton", r, { Size = UO(42, 40), Position = U(1, -138, 0.5, 0), AnchorPoint = V2(0, 0.5), BackgroundColor3 = H("#1E293B"), Font = FBL, TextSize = 16, TextColor3 = Color3.new(1, 1, 1), Text = "-" }); D.corner(bm, 10)
		lb(r, { Size = UO(46, 40), Position = U(1, -94, 0.5, 0), AnchorPoint = V2(0, 0.5), Font = FBL, TextSize = 18, TextColor3 = H(colHex), Text = tostring(val) })
		local bp = D.mk("TextButton", r, { Size = UO(42, 40), Position = U(1, -48, 0.5, 0), AnchorPoint = V2(0, 0.5), BackgroundColor3 = H(colHex), Font = FBL, TextSize = 16, TextColor3 = H("#090D16"), Text = "+" }); D.corner(bp, 10)
		bm.MouseButton1Click:Connect(function() stepAttr(st, caps, it.k, -5, emit, rerender) end); bp.MouseButton1Click:Connect(function() stepAttr(st, caps, it.k, 5, emit, rerender) end)
	end
end

return M
]=]

local m = Instance.new("ModuleScript"); m.Name = "CreatorStep5Mobile"; m.Source = src; m.Parent = mods
print("[f17_screens 07b] OK")

-- 07a_creator_ratings_desktop.luau
-- Idempotent chunk: installs GridironUIModules.CreatorStep5 (Desktop 4-col + Physicals + unobstructed athlete + right Badges/Points/99 OVR).

local mods = game:GetService("StarterGui"):WaitForChild("GridironUI"):WaitForChild("GridironUIModules")
local old = mods:FindFirstChild("CreatorStep5"); if old then old:Destroy() end

local src = [=[
local P = script.Parent
local D, R, Mob = require(P:WaitForChild("CreatorData")), require(P:WaitForChild("CreatorRules")), require(P:WaitForChild("CreatorStep5Mobile"))
local H, U, UO, US, V2 = Color3.fromHex, UDim2.new, UDim2.fromOffset, UDim2.fromScale, Vector2.new
local FB, FBL, FR, XL = Enum.Font.GothamBold, Enum.Font.GothamBlack, Enum.Font.Gotham, Enum.TextXAlignment.Left
local M = {}

local function commas(n: number): string
	local s = tostring(math.floor(n)):reverse():gsub("(%d%d%d)", "%1,"):reverse()
	return (s:sub(1, 1) == ",") and s:sub(2) or s
end
local function lb(p: Instance, pr: { [string]: any }) pr.BackgroundTransparency = pr.BackgroundTransparency or 1; pr.TextColor3 = pr.TextColor3 or Color3.new(1, 1, 1); return D.mk("TextLabel", p, pr) end
local function ab(p: Instance, pr: { [string]: any }, cb: () -> ()) pr.BackgroundTransparency = 1; pr.Font = FBL; local b = D.mk("TextButton", p, pr); b.MouseButton1Click:Connect(cb); return b end

function M.stepAttr(st: any, caps: { [string]: number }, k: string, delta: number, emit: () -> (), rerender: () -> ())
	local cap = caps[k] or 85; local cur = math.min(st.stats[k] or 25, cap); local target = math.clamp(cur + delta, 25, cap)
	if target == cur then return end
	if delta > 0 then
		local best = cur
		for v = cur + 1, target do st.stats[k] = v; if R.calcPoints(st, caps).remaining >= 0 then best = v else break end end
		st.stats[k] = best
	else st.stats[k] = target end
	emit(); rerender()
end

function M.renderStep5(host: ScrollingFrame, st: any, caps: { [string]: number }, pts: any, counts: { [string]: number }, isMobile: boolean, emit: () -> (), rerender: () -> ())
	if isMobile then Mob.renderMobile(host, st, caps, pts, counts, M.stepAttr, emit, rerender); return end
	local ovrVal, badgeTot = pts.potentialOVR, counts.Total or 0
	local wrap = D.mk("Frame", host, { Size = US(1, 1), BackgroundTransparency = 1 })
	local left = D.mk("Frame", wrap, { Size = U(0.58, 0, 1, 0), BackgroundTransparency = 1 })
	local cols = D.mk("Frame", left, { Size = U(1, 0, 0.75, -4), BackgroundTransparency = 1 })
	D.mk("UIGridLayout", cols, { CellSize = U(0.49, 0, 0.488, 0), CellPadding = U(0.02, 0, 0.024, 0), SortOrder = Enum.SortOrder.LayoutOrder })
	for ci, cat in ipairs(D.SKILL_CATS) do
		local p = D.mk("Frame", cols, { BackgroundColor3 = H(cat.bg), BackgroundTransparency = 0.14, ClipsDescendants = true, LayoutOrder = ci }); D.corner(p, 11); D.stroke(p, cat.col, 1, 0.5)
		D.mk("UIPadding",p,{PaddingTop=UDim.new(0,5),PaddingBottom=UDim.new(0,4),PaddingLeft=UDim.new(0,8),PaddingRight=UDim.new(0,8)})
		lb(p, { Size = U(1, 0, 0, 14), Font = FBL, TextSize = 10, TextColor3 = H(cat.col), Text = cat.id, TextXAlignment = XL })
		local list = D.mk("Frame", p, { Size = U(1, 0, 1, -16), Position = UO(0, 16), BackgroundTransparency = 1 })
		D.mk("UIListLayout", list, { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder })
		for idx, it in ipairs(cat.items) do
			local cap, val = caps[it.k] or 85, math.min(st.stats[it.k] or 25, caps[it.k] or 85); st.stats[it.k] = val
			local r = D.mk("Frame", list, { Size = U(1, 0, 0, 18), BackgroundColor3 = H("#0B101A"), BackgroundTransparency = 0.25, LayoutOrder = idx }); D.corner(r, 5)
			D.corner(D.mk("Frame",r,{Size=U(math.clamp((val-25)/math.max(1,cap-25),0.04,1),0,1,0),BackgroundColor3=H(cat.col),BackgroundTransparency=0.65,BorderSizePixel=0}),5)
			lb(r,{Size=U(0.52,0,1,0),Position=UO(6,0),Font=FB,TextSize=9,TextColor3=H("#E2E8F0"),Text=it.lbl,TextXAlignment=XL,TextTruncate=Enum.TextTruncate.AtEnd})
			ab(r,{Size=UO(18,18),Position=U(1,-72,0.5,0),AnchorPoint=V2(0,0.5),TextSize=10,TextColor3=H("#CBD5E1"),Text="◀"},function() M.stepAttr(st,caps,it.k,-5,emit,rerender) end)
			lb(r,{Size=UO(34,18),Position=U(1,-54,0.5,0),AnchorPoint=V2(0,0.5),Font=FBL,TextSize=10,Text=val.."/"..cap})
			ab(r,{Size=UO(18,18),Position=U(1,-18,0.5,0),AnchorPoint=V2(0,0.5),TextSize=10,TextColor3=Color3.new(1,1,1),Text="▶"},function() M.stepAttr(st,caps,it.k,5,emit,rerender) end)
		end
	end

	local phys = D.mk("Frame", left, { Size = U(1, 0, 0.25, 0), Position = U(0, 0, 0.75, 0), BackgroundColor3 = H("#1A0F24"), BackgroundTransparency = 0.14 }); D.corner(phys, 11); D.stroke(phys, "#A855F7", 1, 0.5)
	D.mk("UIPadding",phys,{PaddingTop=UDim.new(0,5),PaddingBottom=UDim.new(0,5),PaddingLeft=UDim.new(0,6),PaddingRight=UDim.new(0,6)})
	D.mk("UIGridLayout", phys, { CellSize = U(0.136, 0, 1, 0), CellPadding = U(0.008, 0, 0, 0), SortOrder = Enum.SortOrder.LayoutOrder })
	for i, it in ipairs(D.PHYSICALS) do
		local cap = caps[it.k] or 85; local val = math.min(st.stats[it.k] or 25, cap); st.stats[it.k] = val
		local cell = D.mk("Frame", phys, { BackgroundTransparency = 1, LayoutOrder = i })
		lb(cell, { Size = U(1, 0, 0, 12), Font = FB, TextSize = 9, TextColor3 = H("#C084FC"), Text = tostring(cap) })
		local mid = D.mk("Frame", cell, { Size = U(1, 0, 0, 24), Position = UO(0, 13), BackgroundTransparency = 1 })
		ab(mid,{Size=UO(16,22),Position=UO(1,1),TextSize=10,TextColor3=H("#CBD5E1"),Text="◀"},function() M.stepAttr(st,caps,it.k,-5,emit,rerender) end)
		lb(mid, { Size = U(1, -32, 1, 0), Position = UO(16, 0), Font = FBL, TextSize = 14, Text = tostring(val) })
		ab(mid,{Size=UO(16,22),Position=U(1,-1,0,1),AnchorPoint=V2(1,0),TextSize=10,TextColor3=Color3.new(1,1,1),Text="▶"},function() M.stepAttr(st,caps,it.k,5,emit,rerender) end)
		lb(cell, { Size = U(1, 0, 0, 13), Position = UO(0, 39), Font = FR, TextSize = 9, TextColor3 = H("#CBD5E1"), Text = it.lbl })
	end

	local rp = D.mk("Frame",wrap,{Size=U(0.20,0,1,0),Position=U(0.80,0,0,0),BackgroundColor3=H("#0A101D"),BackgroundTransparency=0.1}); D.corner(rp,14); D.stroke(rp,"#2A354D",1.2)
	D.mk("UIPadding",rp,{PaddingTop=UDim.new(0,10),PaddingBottom=UDim.new(0,10),PaddingLeft=UDim.new(0,10),PaddingRight=UDim.new(0,10)})
	lb(rp,{Size=U(1,0,0,18),Font=FBL,TextSize=15,Text="BADGES ("..badgeTot..")",TextXAlignment=XL})
	for i,bm in ipairs({{"PASSING","Passing","#38BDF8"},{"RECEIVING","Receiving","#22C55E"},{"BALL CARRIER","Ball Carrier","#F59E0B"},{"DEFENSE","Defense","#EF4444"},{"PHYSICALS","Physicals","#A855F7"}}) do
		local row = D.mk("Frame",rp,{Size=U(1,0,0,26),Position=UO(0,24+(i-1)*30),BackgroundColor3=H("#11192B")}); D.corner(row,8); D.stroke(row,"#253147",1)
		lb(row,{Size=U(0.72,0,1,0),Position=UO(8,0),Font=FB,TextSize=9,TextColor3=H("#E2E8F0"),Text=bm[1],TextXAlignment=XL})
		D.corner(lb(row,{Size=UO(26,18),Position=U(1,-5,0.5,0),AnchorPoint=V2(1,0.5),BackgroundTransparency=0,BackgroundColor3=H("#090E18"),Font=FBL,TextSize=10,TextColor3=H(bm[3]),Text=tostring(counts[bm[2]] or 0)}),5)
	end
	lb(rp,{Size=U(1,0,0,13),Position=U(0,0,1,-94),Font=FB,TextSize=9,TextColor3=H("#94A3B8"),Text="POINTS AVAILABLE",TextXAlignment=XL})
	lb(rp,{Size=U(1,0,0,28),Position=U(0,0,1,-80),Font=FBL,TextSize=24,Text=commas(pts.remaining),TextXAlignment=XL})
	lb(rp,{Size=U(1,0,0,13),Position=U(0,0,1,-50),Font=FR,TextSize=9,TextColor3=H("#94A3B8"),Text="OF "..commas(pts.total).." TOTAL",TextXAlignment=XL})
	local ot = D.mk("Frame",rp,{Size=U(1,0,0,8),Position=U(0,0,1,-26),BackgroundColor3=H("#1E293B"),BorderSizePixel=0}); D.corner(ot,4)
	D.corner(D.mk("Frame",ot,{Size=U(math.clamp((ovrVal-25)/74,0.04,1),0,1,0),BackgroundColor3=H(ovrVal>=99 and "#22C55E" or "#FACC15"),BorderSizePixel=0}),4)
	lb(rp,{Size=U(1,0,0,15),Position=U(0,0,1,-15),Font=FBL,TextSize=10,TextColor3=H(ovrVal>=99 and "#22C55E" or "#FACC15"),Text=ovrVal.." / 99 POT OVR"})
end

return M
]=]

local m = Instance.new("ModuleScript"); m.Name = "CreatorStep5"; m.Source = src; m.Parent = mods
print("[f17_screens 07a] OK")

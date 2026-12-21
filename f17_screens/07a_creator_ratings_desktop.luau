-- Edit mode: install GridironUIModules.CreatorStep5.
local mods = game:GetService("StarterGui"):WaitForChild("GridironUI"):WaitForChild("GridironUIModules")
local src = [=[
local P = script.Parent
local UI = require(P:WaitForChild("CreatorUI"))
local Spend = require(P:WaitForChild("CreatorSpend"))
local Detail = require(P:WaitForChild("CreatorRatingDetail"))
local U, V, C = UDim2.new, UDim2.fromOffset, UI.C
local M = {}

local function budget(host, pts, h, target)
	local panel = UI.box(host, "Budget", V(3,3), U(1,-8,0,h), C.goldWash, 14)
	UI.gradient(panel, Color3.fromHex("#564309"), C.bgCharcoal, 85)
	UI.T.stroke(panel, C.gold, 1, 0.65)
	UI.text(panel, "POINTS LEFT", V(16,6), V(140,15), 12, C.gold)
	UI.text(panel, pts.remaining, V(15,19), V(82,h-21), 27, C.gold, "Display")
	UI.text(panel, "/ "..pts.total, V(100,21), V(66,h-22), 15, C.textSecondary)
	UI.bar(panel, U(0,175,0.5,3), U(1,-194,0,8), pts.remaining/math.max(pts.total,1), C.gold)
	UI.text(panel, pts.potentialOVR.." / "..target.." POT", V(175,4), U(1,-194,0,h/2-4), 12,
		C.textSecondary, "Label", Enum.TextXAlignment.Right)
end

function M.renderStep5(host, st, det, caps, pts, badges, emit, render)
	local mobile = st.mobile
	local bh, th = mobile and 64 or 56, mobile and 48 or 36
	local tabY, listY = bh+14, bh+th+25
	local cat = UI.categories[st.category or 1]
	local current = cat.items[st.item or 1]
	if Detail.show(host,det,st,current,cat,caps,pts,badges,render) then return end
	budget(host, pts, bh, st.target)
	local tabs = UI.box(host, "Categories", V(3,tabY), U(1,-8,0,th))
	local x = 0
	for i, c in ipairs(UI.categories) do
		local w = ({0.20,0.175,0.21,0.24,0.175})[i]
		UI.pill(tabs, c.id, U(x,2,0,0), U(w,-4,1,0), c == cat, function()
			st.category, st.item, st.badgePage = i, 1, 1
			render()
		end, mobile and 13 or 11, c.accent)
		x += w
	end
	local n = #cat.items
	local available = st.listHeight-listY
	local minPitch = mobile and 70 or 54
	local count = n
	if available < n*minPitch then
		count = math.max(1,math.floor((available-th-9)/minPitch))
	end
	local pages = math.ceil(n/count)
	local page = math.ceil((st.item or 1)/count)
	local startIndex = (page-1)*count
	if pages>1 then
		-- Let the host scroll rather than placing the pager over the minimum-height row.
		available = math.max(minPitch,available-th-9)
		UI.pager(host,listY+available+5,th,page,pages,function(value)
			st.item,st.badgePage = (value-1)*count+1,1
			render()
		end)
	end
	local pitch = math.clamp(math.floor(available/count),minPitch,94)
	local rows = UI.box(host,"Rows",V(0,listY),U(1,0,0,count*pitch))
	local function choose(i, key, delta)
		st.item, st.badgePage = i, 1
		if delta and Spend.step(st,caps,key,delta) then
			st.err = nil
			emit()
		end
		render()
	end
	for i=startIndex+1, math.min(n,startIndex+count) do
		local it = cat.items[i]
		local cap, val = caps[it.k], st.stats[it.k]
		local active = current == it
		local tint = cat.accent:Lerp(C.bgCanvas,0.67)
		local row = UI.card(rows,it.k,V(3,(i-1-startIndex)*pitch+3),U(1,-10,0,pitch-7),active,nil,tint)
		local side = mobile and math.min(pitch-12,60) or math.min(pitch-14,46)
		local offset = 2*side + 22
		local pick = UI.box(row,"Select",V(0,0),U(1,-offset,1,0),nil,nil,function() choose(i,it.k) end)
		UI.text(pick,string.upper(it.lbl),V(14,3),U(1,-136,0.60,0),mobile and 17 or 14)
		UI.bar(pick,U(0,14,0.72,-2),U(1,-140,0,7),val/UI.maximum,cat.accent,cap)
		UI.text(pick,val,U(1,-108,0,0),U(0,50,1,0),mobile and 30 or 25,nil,"Display")
		UI.text(pick,"MAX",U(1,-48,0.1,0),U(0,42,0.34,0),12,C.gold)
		UI.text(pick,cap,U(1,-48,0.41,0),U(0,42,0.52,0),19,C.gold,"Display")
		for j, delta in ipairs({-1,1}) do
			local enabled = delta == -1 and val > st.minimum or delta == 1 and Spend.canAdd(st,caps,it.k)
			local b = UI.pill(row,delta == 1 and "+" or "−",U(1,-offset+6+(j-1)*(side+8),0.5,-side/2),
				V(side,side),active and delta == 1 and enabled,function() choose(i,it.k,delta) end,26)
			if not enabled then
				b.Interactable = false
				b:FindFirstChildOfClass("TextLabel").TextTransparency = 0.62
			end
		end
	end
end

return M
]=]

local m = mods:FindFirstChild("CreatorStep5") or Instance.new("ModuleScript")
m.Name = "CreatorStep5"
m.Source = src
m.Parent = mods
print("[Gridiron] Installed CreatorStep5")

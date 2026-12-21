-- Edit mode: install GridironUIModules.CreatorStep6.
local mods = game:GetService("StarterGui"):WaitForChild("GridironUI"):WaitForChild("GridironUIModules")
local src = [=[
local UI = require(script.Parent:WaitForChild("CreatorUI"))
local D = require(script.Parent:WaitForChild("CreatorData"))
local U,V,C = UDim2.new, UDim2.fromOffset, UI.C
local M = {}

function M.renderStep6(host, st, det, pts, hairName, badges, render)
	local card = UI.card(host,"Build",V(3,3),U(1,-10,0,116),true)
	UI.text(card,"POT OVR",V(18,16),V(84,18),13,C.gold)
	UI.text(card,pts.potentialOVR,V(14,28),V(84,70),52,C.gold,"Display")
	UI.text(card,string.upper(st.pos.name),V(110,18),U(1,-127,0,24),16,C.greenBright)
	UI.text(card,st.style.name,V(108,42),U(1,-125,0,46),30,nil,"Display")
	local rows = {
		{"POSITION",st.pos.name},
		{"PLAY STYLE",st.style.name},
		{"BODY",UI.ft(st.h).."   /   "..st.w.." LB   /   "..UI.ft(st.ws).." REACH   /   "..st.bodyType},
		{"LOOK",D.SKINS[st.skinIdx].n.."   /   "..hairName:gsub("(%l)(%u)","%1 %2")},
		{"RATINGS",pts.spent.." POINTS"..(badges.counts.Total and "   /   "..badges.counts.Total.." POTENTIAL BADGES" or "")},
	}
	local pitch = math.clamp(math.floor((st.listHeight-132)/5),st.mobile and 61 or 58,85)
	for i,r in ipairs(rows) do
		local b = UI.card(host,r[1],V(3,132+(i-1)*pitch),U(1,-10,0,pitch-9),false,function()
			if st.saving then return end
			st.step, st.err = i, nil
			render()
		end)
		UI.text(b,r[1],V(16,0),U(0.27,-18,1,0),13,C.textMuted)
		UI.text(b,string.upper(r[2]),U(0.27,0,0,0),U(0.73,-66,1,0),16)
		UI.text(b,"EDIT",U(1,-52,0,0),U(0,46,1,0),12,C.greenBright)
	end
	local p = UI.detail(det,"BUILD SUMMARY","YOUR RATINGS",
		st.err or "Average potential by category. Select a row to revise your build before saving.",C.greenBright)
	if st.err then det.desc.TextColor3 = C.redBorder end
	UI.bars(p,UI.averages(st.stats),math.clamp(math.floor(st.detailHeight/5),31,52))
end
return M
]=]

local m = mods:FindFirstChild("CreatorStep6") or Instance.new("ModuleScript")
m.Name = "CreatorStep6"
m.Source = src
m.Parent = mods
print("[Gridiron] Installed CreatorStep6")

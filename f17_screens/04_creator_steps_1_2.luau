-- Edit mode: install GridironUIModules.CreatorSteps12.
local mods = game:GetService("StarterGui"):WaitForChild("GridironUI"):WaitForChild("GridironUIModules")
local src = [=[
local P = script.Parent
local D = require(P:WaitForChild("CreatorData"))
local UI = require(P:WaitForChild("CreatorUI"))
local R = require(P:WaitForChild("CreatorRules"))
local U,V,C = UDim2.new, UDim2.fromOffset, UI.C
local M = {}

local function caps(p,st,heading)
	local pitch = math.clamp(math.floor((st.detailHeight-29)/5),31,51)
	UI.text(p,heading,V(1,0),U(1,-8,0,22),12,C.textMuted)
	local group = UI.box(p,"Caps",V(1,29),U(1,-8,0,5*pitch))
	UI.bars(group,UI.averages(R.getCaps(st)),pitch)
end

function M.renderStep1(host,st,det,emit,render)
	local pitch = math.clamp(math.floor(st.listHeight/3),115,169)
	for i,pos in ipairs(D.POS) do
		local on = pos==st.pos
		local b = UI.card(host,pos.id,U((i-1)%2/2,4,0,math.floor((i-1)/2)*pitch+3),U(0.5,-13,0,pitch-12),on,function()
			if st.pos~=pos then
				st.pos = pos
				if st.secondary==pos.id then st.secondary = nil end
				st.err = nil
				emit()
				render()
			end
		end,Color3.fromHex(pos.top))
		if not on then UI.gradient(b,Color3.fromHex(pos.bot),C.bgCharcoal,135) end
		UI.text(b,pos.id,V(14,5),U(1,-30,0.43,0),39,nil,"Display")
		UI.text(b,string.upper(pos.name),U(0,15,0.48,0),U(1,-30,0.23,0),16)
		UI.text(b,pos.role,U(0,15,0.71,0),U(1,-30,0.2,0),14,C.textSecondary)
		if on then UI.box(b,"Selected",U(1,-28,0,14),V(13,13),C.greenBright,7) end
	end
	local p = UI.detail(det,"YOUR POSITION",string.upper(st.pos.name),st.pos.desc)
	caps(p,st,"AVERAGE CAPS   /   CURRENT FRAME")
end

function M.renderStep2(host,st,det,emit,render)
	local pitch = math.clamp(math.floor((st.listHeight-90)/#st.styles),84,136)
	for i,opt in ipairs(st.styles) do
		local on = st.style==opt
		local b = UI.card(host,opt.key,V(3,3+(i-1)*pitch),U(1,-10,0,pitch-11),on,function()
			st.styleKeys[st.pos.id] = opt.key
			emit()
			render()
		end)
		UI.text(b,string.format("%02d",i),V(18,0),U(0,58,1,0),32,on and C.greenBright or C.textSubtle,"Display")
		UI.text(b,opt.name,U(0,86,0.17,0),U(1,-103,0.36,0),23,nil,"Display")
		UI.text(b,opt.desc,U(0,87,0.55,0),U(1,-104,0.27,0),15,C.textSecondary)
	end
	local y = #st.styles*pitch+4
	UI.text(host,"SECOND POSITION   /   AUTO SPEND",V(6,y),U(1,-18,0,22),13,C.textSecondary)
	local index = 0
	for _,pos in ipairs(D.POS) do
		if pos==st.pos then continue end
		UI.pill(host,pos.id,U(index/5,4,0,y+27),U(0.2,-11,0,st.mobile and 53 or 40),st.secondary==pos.id,function()
			if st.secondary==pos.id then st.secondary=nil else st.secondary=pos.id end
			render()
		end,15)
		index += 1
	end
	local p = UI.detail(det,st.pos.id.."   /   PLAY STYLE",st.style.name,st.style.desc)
	caps(p,st,"YOUR FRAME   /   AVERAGE CAPS")
end
return M
]=]

local m = mods:FindFirstChild("CreatorSteps12") or Instance.new("ModuleScript")
m.Name = "CreatorSteps12"
m.Source = src
m.Parent = mods
print("[Gridiron] Installed CreatorSteps12")

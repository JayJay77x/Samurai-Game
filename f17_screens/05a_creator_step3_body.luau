-- Edit mode: install GridironUIModules.CreatorStep3.
local mods = game:GetService("StarterGui"):WaitForChild("GridironUI"):WaitForChild("GridironUIModules")
local src = [=[
local P = script.Parent
local UI = require(P:WaitForChild("CreatorUI"))
local D = require(P:WaitForChild("CreatorData"))
local R = require(P:WaitForChild("CreatorRules"))
local U, V, C = UDim2.new, UDim2.fromOffset, UI.C
local M = {}

function M.normalize(st)
	local data = R.positions().GetPhysical(st.pos.id)
	local height,weight = data.height,data.weight
	local h = height[3] or math.round((height[1]+height[2])/2)
	local w = weight[3] or math.round((weight[1]+weight[2])/2)
	st.h = math.clamp(st.requested.h or h,height[1],height[2])
	st.w = math.clamp(st.requested.w or w,weight[1],weight[2])
	local ws = R.wingspanRange(st.pos.id,st.h)
	st.ws = math.clamp(st.requested.ws or ws.default,ws.min,ws.max)
	st.baseline = {
		pos=st.pos, h=h, w=w,
		ws=R.wingspanRange(st.pos.id,h).default, bodyType="Athletic",
	}
	return height, weight, ws
end

function M.renderStep3(host, st, det, emit, render)
	local height, weight, ws = M.normalize(st)
	local pitch = math.clamp(math.floor(st.listHeight/5),st.mobile and 87 or 82,116)
	local function row(i, label, value)
		local p = UI.card(host,label,V(3,3+(i-1)*pitch),U(1,-10,0,pitch-9))
		UI.text(p,label,V(16,6),V(126,20),13,C.textSecondary)
		UI.text(p,string.upper(value),V(15,26),V(140,29),23,nil,"Display")
		return p
	end
	local function slider(i, key, label, lo, hi, delta, format, hint)
		local val = st[key]
		local p = row(i,label,format(val))
		UI.text(p,hint,U(0,16,1,-20),U(0.35,-20,0,18),12,C.textMuted)
		local side = st.mobile and 60 or 42
		local function adjust(step)
			st.requested[key] = math.clamp(val+step,lo,hi)
			emit()
			render()
		end
		UI.pill(p,"−",U(0.36,0,0.45,-side/2),V(side,side),false,function() adjust(-delta) end,24)
		UI.pill(p,"+",U(1,-side-12,0.45,-side/2),V(side,side),false,function() adjust(delta) end,24)
		local frac = (val-lo)/math.max(1,hi-lo)
		local track = UI.bar(p,U(0.36,side+12,0.4,-3),U(0.64,-2*side-36,0,7),frac,C.gold)
		UI.box(track,"Knob",U(frac,-7,0,-4),V(15,15),C.textPrimary,8)
		UI.text(track,format(lo),V(0,11),U(0.5,0,0,15),11)
		UI.text(track,format(hi),U(0.5,0,0,11),U(0.5,0,0,15),11,nil,"Label",Enum.TextXAlignment.Right)
	end
	local function choices(i,key,label,opts)
		local p = row(i,label,st[key])
		local group = UI.box(p,"Choices",V(158,0),U(1,-166,1,0))
		local h = st.mobile and 58 or 40
		for j,opt in ipairs(opts) do
			UI.pill(group,string.upper(opt),U((j-1)/#opts,2,0.5,-h/2),U(1/#opts,-5,0,h),st[key]==opt,function()
				st[key]=opt
				emit()
				render()
			end,12)
		end
	end
	slider(1,"h","HEIGHT",height[1],height[2],1,UI.ft,"Reach vs. speed")
	slider(2,"w","WEIGHT",weight[1],weight[2],5,function(n) return n.." LB" end,"Power vs. burst")
	slider(3,"ws","WINGSPAN",ws.min,ws.max,1,UI.ft,"Catch radius")
	choices(4,"bodyType","BODY TYPE",D.BODY_TYPES)
	choices(5,"hand","THROWING HAND",{"LEFT","RIGHT"})

	local caps, base = R.getCaps(st), R.getCaps(st.baseline)
	local p = UI.detail(det, string.upper(st.pos.name), "YOUR FRAME",
		UI.ft(st.h).."   /   "..st.w.." LB   /   "..UI.ft(st.ws).." REACH\n"..st.bodyType.."   /   "..st.hand.."-handed")
	UI.text(p,"VS. STANDARD",V(4,0),U(0.5,0,0,20),12,C.textMuted)
	UI.text(p,"CHANGE",U(0.51,0,0,0),U(0.26,0,0,20),11,C.textMuted)
	UI.text(p,"MAX",U(0.80,0,0,0),U(0.2,0,0,20),11,C.gold)
	local rowH = math.clamp(math.floor((st.detailHeight-26)/6),25,48)
	for i,key in ipairs({"Speed","Agility","Strength","Jumping","Catching","Tackling"}) do
		local value = caps[key]
		local diff = value - (base[key])
		local line = UI.box(p,key,V(0,26+(i-1)*rowH),U(1,-6,0,rowH-4),C.bgGraphite,10)
		UI.text(line,key,V(13,0),U(0.5,-14,1,0),15)
		UI.text(line,diff == 0 and "—" or string.format("%+d",diff),U(0.54,0,0,0),U(0.25,0,1,0),17,
			diff>0 and C.greenBright or diff<0 and C.redBorder or C.textMuted,"Display")
		UI.text(line,value,U(0.82,0,0,0),U(0.18,0,1,0),21,nil,"Display")
	end
end
return M
]=]

local m = mods:FindFirstChild("CreatorStep3") or Instance.new("ModuleScript")
m.Name = "CreatorStep3"
m.Source = src
m.Parent = mods
print("[Gridiron] Installed CreatorStep3")

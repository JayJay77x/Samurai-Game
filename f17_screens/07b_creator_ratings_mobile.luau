-- Edit mode: install GridironUIModules.CreatorRatingDetail.
local mods = game:GetService("StarterGui"):WaitForChild("GridironUI"):WaitForChild("GridironUIModules")
local src = [=[
local UI = require(script.Parent:WaitForChild("CreatorUI"))
local R = require(script.Parent:WaitForChild("CreatorRules"))
local U, V, C = UDim2.new, UDim2.fromOffset, UI.C
local M = {}

local function sortedBadges(badges,cfg,it,cat)
	local list = table.clone(badges.eligible)
	local function priority(b)
		local gate = cfg.Get(b.id).gate
		if gate and gate[it.k] then return 1 end
		return b.category==cat.bKey and 2 or 3
	end
	table.sort(list,function(a,b)
		if priority(a)==priority(b) then return a.label<b.label end
		return priority(a)<priority(b)
	end)
	return list
end

local function requirements(req,mult)
	local labels = {}
	for stat,base in pairs(req) do
		local name = stat:gsub("(%l)(%u)","%1 %2")
		table.insert(labels,math.ceil(base*mult).." "..name)
	end
	table.sort(labels)
	return table.concat(labels," + ")
end

local function badgePanel(p,y,st,list,cfg,caps,render)
	local page = math.clamp(st.badgePage or 1,1,#list)
	local badge = list[page]
	local def = cfg.Get(badge.id)
	local gates = {}
	for key,minimum in pairs(def.gate or {}) do
		local label = R.positions().AttributeMeta[key].name.." "..minimum
		if minimum>caps[key] then label ..= " (above cap)" end
		table.insert(gates,label)
	end
	local gate = #gates>0 and table.concat(gates," + ") or "No rating gate"
	local mobile = st.mobile
	local h = mobile and math.clamp(math.floor((st.listHeight-145)/#cfg.TierNames),28,42) or 30
	local line = UI.box(p,"Badge",V(2,y),U(1,-8,0,85+h*#cfg.TierNames),C.bgGraphite,10)
	UI.text(line,string.upper(badge.label),V(12,4),U(0.7,-14,0,25),19,C.textPrimary,"Display")
	UI.text(line,badge.eligible and "POTENTIAL" or "LOCKED",U(0.7,0,0,5),U(0.3,-12,0,22),12,
		badge.eligible and C.greenBright or C.textMuted,"Label",Enum.TextXAlignment.Right)
	UI.text(line,def.description,V(12,28),U(1,-24,0,19),14,C.textSecondary)
	UI.text(line,gate.."   /   CAREER REQUIREMENTS",V(12,50),U(1,-24,0,22),12,C.gold)
	for i,tier in ipairs(cfg.TierNames) do
		local row = UI.box(line,tier,V(8,76+(i-1)*h),U(1,-16,0,h-3),C.bgCharcoal,5)
		UI.text(row,tier,V(7,0),U(0.30,-9,1,0),13)
		UI.text(row,requirements(def.req,cfg.TierMult[i]),U(0.30,2,0,0),U(0.51,-4,1,0),13,C.textSecondary)
		UI.text(row,string.format("%.2f×",cfg.PerkValues[i]),U(0.81,0,0,0),U(0.19,-7,1,0),14,C.gold,"Label",Enum.TextXAlignment.Right)
	end
	local bottom = y+90+h*#cfg.TierNames
	UI.pager(p,bottom,mobile and 48 or 34,page,#list,function(value)
		st.badgePage = value
		render()
	end)
end

function M.show(host,det,st,it,cat,caps,pts,badges,render)
	local p = UI.detail(det,cat.id,string.upper(it.lbl),it.desc,cat.accent)
	local limit,val = caps[it.k],st.stats[it.k]
	local diff = limit - R.getCaps(st.baseline)[it.k]
	local reason = diff==0 and "Standard frame" or string.format("%+d vs. standard frame",diff)
	UI.text(p,st.pos.id.."   /   MAX "..limit.."   /   "..reason,V(2,0),U(1,-8,0,19),13,C.textSecondary)
	local cost = "At maximum"
	if val < limit then
		local trial = table.clone(st)
		trial.stats = table.clone(st.stats)
		trial.stats[it.k] += 1
		local ok,nextPts = pcall(R.calcPoints,trial,caps)
		if ok then
			local amount = nextPts.spent - pts.spent
			cost = "Next upgrade: "..amount..(amount == 1 and " point" or " points")
			if amount > pts.remaining then cost = "Need "..(amount-pts.remaining).." more points" end
		else
			cost = "Upgrade unavailable"
		end
	end
	UI.text(p,cost,V(2,19),U(1,-6,0,21),14,C.gold)
	local cfg = R.badges()
	if not cfg or not badges.eligible or #badges.eligible==0 then
		UI.text(p,badges.eligible and "No badges for position" or "Badge data unavailable",V(2,42),U(1,-6,0,22),13,C.textMuted)
		return
	end
	local list = sortedBadges(badges,cfg,it,cat)
	local summary = badges.counts.Total.." / "..#list.." POTENTIAL BADGES"
	if st.mobile then
		local title = st.allBadges and "BACK TO RATINGS" or summary.."   ›"
		UI.pill(p,title,V(2,42),U(1,-8,0,44),true,function()
			st.allBadges = not st.allBadges
			host.CanvasPosition = Vector2.zero
			render()
		end,14)
		if st.allBadges then
			badgePanel(host,3,st,list,cfg,caps,render)
			return true
		end
		if st.detailHeight>=115 then
			UI.text(p,list[1].label,V(2,91),U(1,-8,0,24),17,C.textPrimary,"Display")
		end
	else
		UI.text(p,summary.."    /    TIER PERKS",V(2,44),U(1,-6,0,21),13,C.textSecondary)
		badgePanel(p,70,st,list,cfg,caps,render)
	end
end
return M
]=]

local m = mods:FindFirstChild("CreatorRatingDetail") or Instance.new("ModuleScript")
m.Name = "CreatorRatingDetail"
m.Source = src
m.Parent = mods
print("[Gridiron] Installed CreatorRatingDetail")

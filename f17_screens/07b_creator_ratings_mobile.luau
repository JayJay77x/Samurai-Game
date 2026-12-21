-- Edit mode: install GridironUIModules.CreatorRatingDetail.
local mods = game:GetService("StarterGui"):WaitForChild("GridironUI"):WaitForChild("GridironUIModules")
local src = [=[
local UI = require(script.Parent:WaitForChild("CreatorUI"))
local R = require(script.Parent:WaitForChild("CreatorRules"))
local U, V, C = UDim2.new, UDim2.fromOffset, UI.C
local M = {}

local help = {
	Speed = "Pull away in open space or chase down a runner.",
	Acceleration = "Reach top speed sooner after the snap or a cut.",
	Agility = "Plant and turn quickly when a route breaks.",
	Strength = "Hold your ground through blocks and contact.",
	Jumping = "Get above a defender for a high pass.",
	Stamina = "Keep your burst late in a long drive.",
	Awareness = "Read the play and react to developing threats.",
	ShortAccuracy = "Hit quick slants and checkdowns in stride.",
	MediumAccuracy = "Place the ball between coverage on intermediate routes.",
	DeepAccuracy = "Lead receivers downfield on long throws.",
	ThrowPower = "Drive the ball farther and into tighter windows.",
	ThrowOnRun = "Keep passes on target when rolling out of the pocket.",
	Catching = "Secure the pass before turning upfield.",
	CatchInTraffic = "Hang on to the ball with a defender closing in.",
	RouteRunning = "Create separation with sharper route breaks.",
	Release = "Beat press coverage at the line of scrimmage.",
	Carrying = "Protect the ball when a tackler makes contact.",
	ChangeOfDirection = "Cut back into a lane without losing momentum.",
	BreakTackle = "Stay on your feet through the first hit.",
	ManCoverage = "Stay on a receiver through changes of direction.",
	ZoneCoverage = "Close on throws into your area of the field.",
	Press = "Disrupt a receiver's release at the line.",
	Tackling = "Wrap up the ball carrier in the open field.",
	HitPower = "Deliver stronger contact when you meet the runner.",
}

function M.show(det, st, it, cat, caps, pts, badges, render)
	local p = UI.detail(det,cat.id,string.upper(it.lbl),help[it.k],cat.accent)
	local limit, val = caps[it.k], st.stats[it.k]
	local note = UI.box(p,"Ceiling",V(0,0),U(1,-6,0,80),C.goldWash,10)
	UI.text(note,"WHY IS "..limit.." THE MAX?",V(12,6),U(1,-24,0,18),13,C.gold)
	local diff = limit - (R.getCaps(st.baseline)[it.k])
	local reason = diff == 0 and "at the standard frame cap" or string.format("%+d from the standard frame",diff)
	UI.text(note,string.format("%s  /  %s  /  %d lb\n%s is %s.",st.pos.id,UI.ft(st.h),st.w,it.lbl,reason),
		V(12,24),U(1,-24,0,51),13,C.textSecondary,"Body")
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
	UI.text(p,cost,V(2,84),U(1,-6,0,26),14,C.gold)
	local counts = badges.counts
	if badges.unavailable then
		UI.text(p,"Badge data unavailable",V(2,116),U(1,-6,0,22),13,C.textMuted)
		return
	end
	local total = counts.Total or "—"
	UI.text(p,"POTENTIAL BADGES  /  "..total,V(2,116),U(1,-6,0,22),13,C.textSecondary)
	local y = 146
	for _, c in ipairs(UI.categories) do
		if st.allBadges or c == cat then
			local line = UI.box(p,c.id,V(0,y),U(1,-6,0,42),C.bgGraphite,9)
			UI.box(line,"Accent",V(12,15),V(12,12),c.accent,6)
			UI.text(line,c.id,V(34,0),U(1,-100,1,0),13)
			UI.text(line,counts[c.bKey] or "—",U(1,-62,0,0),U(0,48,1,0),21,C.gold,"Display",Enum.TextXAlignment.Right)
			y += 48
		end
	end
	UI.pill(p,st.allBadges and "Selected group" or "All groups",V(1,y+3),U(1,-8,0,st.mobile and 54 or 38),false,function()
		st.allBadges = not st.allBadges
		render()
	end,14)
end

return M
]=]

local m = mods:FindFirstChild("CreatorRatingDetail") or Instance.new("ModuleScript")
m.Name = "CreatorRatingDetail"
m.Source = src
m.Parent = mods
print("[Gridiron] Installed CreatorRatingDetail")

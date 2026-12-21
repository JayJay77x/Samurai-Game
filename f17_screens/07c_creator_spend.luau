-- Edit mode: install GridironUIModules.CreatorSpend.
local mods = game:GetService("StarterGui"):WaitForChild("GridironUI"):WaitForChild("GridironUIModules")
local src = [=[
local R = require(script.Parent:WaitForChild("CreatorRules"))
local UI = require(script.Parent:WaitForChild("CreatorUI"))
local M = {}

function M.valid(pts)
	return pts.remaining >= 0 and pts.spent <= pts.total
end

function M.canAdd(st,caps,key)
	local trial = table.clone(st)
	trial.stats = table.clone(st.stats)
	trial.stats[key] += 1
	local ok,pts = pcall(R.calcPoints,trial,caps)
	return ok and M.valid(pts)
end

function M.step(st, caps, key, delta)
	if delta ~= 1 and delta ~= -1 then return false end
	local old = st.stats[key]
	local new = math.clamp(old + delta, 25, caps[key])
	if new == old then return false end
	if delta > 0 and not M.canAdd(st,caps,key) then return false end
	st.stats[key] = new
	return true
end

-- Water-fill the position's core skills first each round, preserving manual investments.
local focus = {QB = 2, WR = 3, RB = 4, CB = 5, S = 5, DL = 5}
local defensiveSkills = {
	CB = {ManCoverage=true, Press=true},
	S = {ZoneCoverage=true, HitPower=true},
	DL = {Tackling=true, Strength=true},
}
function M.auto(st, caps)
	local priority = focus[st.pos.id] or 1
	local secondary = defensiveSkills[st.secondary]
	local eligible = {}
	for i, cat in ipairs(UI.categories) do
		for _, it in ipairs(cat.items) do
			local weight = i==priority and 3 or (i==1 or i==focus[st.secondary]) and 2 or 1
			if secondary and secondary[it.k] then weight += 1 end
			table.insert(eligible, {key = it.k, weight = weight})
		end
	end
	local pts = R.calcPoints(st, caps)
	if not M.valid(pts) then return end
	while #eligible > 0 and pts.remaining > 0 do
		local best, score = 1, -1
		for i, it in ipairs(eligible) do
			local cap = caps[it.key]
			local rank = (cap - st.stats[it.key]) * it.weight
			if rank > score then best, score = i, rank end
		end
		local key = eligible[best].key
		if not M.step(st, caps, key, 1) then
			table.remove(eligible, best)
		else
			pts = R.calcPoints(st, caps)
		end
	end
end

return M
]=]

local m = mods:FindFirstChild("CreatorSpend") or Instance.new("ModuleScript")
m.Name = "CreatorSpend"
m.Source = src
m.Parent = mods
print("[Gridiron] Installed CreatorSpend")
